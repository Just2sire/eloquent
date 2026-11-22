import "dart:async";
import "dart:isolate";
import "dart:typed_data";

import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "asr_data_source.dart";
import "asr_messages.dart";
import "asr_worker.dart";
import "audio_capture.dart";

/// Nombre de threads de décodage, aligné sur le paramètre du catalogue.
const int kAsrNumThreads = 2;

/// Transcription temps réel via sherpa-onnx, dans un isolate dédié.
///
/// Le modèle, la capture micro et le moteur vivent hors du thread UI : les
/// appels FFI de sherpa-onnx sont bloquants et gèleraient l'interface.
class SherpaAsrDataSource implements AsrDataSource {
  SherpaAsrDataSource({AudioCapture? capture, this.numThreads = kAsrNumThreads})
    : _capture = capture ?? AudioCapture();

  final AudioCapture _capture;
  final int numThreads;

  _AsrIsolate? _isolate;
  StreamController<AsrChunk>? _chunks;
  StreamSubscription<Uint8List>? _audio;
  Completer<void>? _finished;
  bool _ready = false;

  @override
  bool get isReady => _ready;

  /// Charge le modèle. `language` est informatif : le dossier reçu contient
  /// déjà le modèle de la langue choisie par l'appelant.
  @override
  Future<void> initialize({
    required String language,
    required String modelPath,
  }) async {
    await _releaseEngine();

    final isolate = _AsrIsolate();
    try {
      await isolate.load(modelDir: modelPath, numThreads: numThreads);
    } on Object catch (error) {
      // Les bindings natifs lèvent aussi des `Error` : tout échec de
      // chargement doit ressortir en `AsrInitError`.
      await isolate.dispose();
      throw AsrInitError(error.toString());
    }

    _isolate = isolate;
    _ready = true;
  }

  @override
  Stream<AsrChunk> startStreaming() {
    if (!_ready) {
      throw const AsrInitError("ASR model not loaded");
    }
    if (_chunks != null) {
      throw const AsrInitError("A dictation is already running");
    }

    final chunks = StreamController<AsrChunk>();
    final finished = Completer<void>();
    _chunks = chunks;
    _finished = finished;

    unawaited(_stream(chunks, finished));
    return chunks.stream;
  }

  @override
  Future<void> stopStreaming() async {
    final isolate = _isolate;
    final chunks = _chunks;
    final finished = _finished;
    if (isolate == null || chunks == null || finished == null) return;

    await _audio?.cancel();
    _audio = null;
    await _capture.stop();

    isolate.flush();
    await finished.future;

    if (!chunks.isClosed) unawaited(chunks.close());
    _endSession(chunks);
  }

  @override
  Future<void> dispose() async {
    await stopStreaming();
    await _capture.dispose();
    await _releaseEngine();
  }

  /// Capture micro puis alimente l'isolate jusqu'au fragment final.
  Future<void> _stream(
    StreamController<AsrChunk> chunks,
    Completer<void> finished,
  ) async {
    final isolate = _isolate;
    if (isolate == null) {
      await _fail(chunks, finished, const AsrInitError("ASR model not loaded"));
      return;
    }

    isolate
      ..onText = (text, isFinal) {
        if (chunks.isClosed) return;
        chunks.add(AsrChunk(text: text, isFinal: isFinal));
        if (isFinal) _complete(finished);
      }
      ..onFailure = (message) {
        unawaited(_fail(chunks, finished, AsrInitError(message)));
      };

    try {
      final granted = await _capture.ensurePermission();
      if (!granted) throw const MicrophonePermissionError();

      final audio = await _capture.start();
      if (!identical(_chunks, chunks)) {
        // `stopStreaming` a été appelé pendant la demande de permission :
        // la session est déjà terminée, il ne faut pas rallumer le micro.
        await _capture.stop();
        return;
      }

      isolate.startSession();
      _audio = audio.listen(isolate.addAudio);
    } on AppError catch (error) {
      await _fail(chunks, finished, error);
    } catch (error) {
      await _fail(chunks, finished, AsrInitError(error.toString()));
    }
  }

  Future<void> _fail(
    StreamController<AsrChunk> chunks,
    Completer<void> finished,
    AppError error,
  ) async {
    if (!chunks.isClosed) {
      chunks.addError(error);
      unawaited(chunks.close());
    }

    _complete(finished);
    await _audio?.cancel();
    _audio = null;
    await _capture.stop();
    _endSession(chunks);
  }

  void _complete(Completer<void> finished) {
    if (!finished.isCompleted) finished.complete();
  }

  void _endSession(StreamController<AsrChunk> chunks) {
    if (identical(_chunks, chunks)) {
      _chunks = null;
      _finished = null;
    }
  }

  Future<void> _releaseEngine() async {
    _ready = false;
    await _isolate?.dispose();
    _isolate = null;
  }
}

/// Poignée de main avec l'isolate ASR : démarrage, envoi des commandes,
/// diffusion des événements.
class _AsrIsolate {
  Isolate? _isolate;
  SendPort? _commands;
  ReceivePort? _events;
  Completer<void>? _ready;
  bool _disposed = false;

  void Function(String text, bool isFinal)? onText;
  void Function(String message)? onFailure;

  Future<void> load({required String modelDir, required int numThreads}) async {
    await _ensureStarted();

    final ready = Completer<void>();
    _ready = ready;
    _send(AsrInitCommand(modelDir: modelDir, numThreads: numThreads));
    await ready.future;
  }

  void startSession() => _send(const AsrResetCommand());

  void addAudio(Uint8List pcm16) => _send(AsrAudioCommand(pcm16));

  void flush() => _send(const AsrFlushCommand());

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;

    _send(const AsrShutdownCommand());
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _commands = null;
    _events?.close();
    _events = null;
  }

  void _send(AsrCommand command) {
    _commands?.send(command);
  }

  Future<void> _ensureStarted() async {
    if (_commands != null) return;

    final events = ReceivePort();
    _events = events;
    final handshake = Completer<SendPort>();

    events.listen((message) {
      if (message is SendPort) {
        if (!handshake.isCompleted) handshake.complete(message);
        return;
      }
      if (message is AsrEvent) _onEvent(message);
    });

    _isolate = await Isolate.spawn(asrWorkerEntry, <dynamic>[
      events.sendPort,
    ], debugName: "eloquent-asr-worker");
    _commands = await handshake.future;
  }

  void _onEvent(AsrEvent event) {
    switch (event) {
      case AsrReadyEvent():
        final ready = _ready;
        if (ready != null && !ready.isCompleted) ready.complete();
      case AsrPartialEvent(:final text, :final isFinal):
        onText?.call(text, isFinal);
      case AsrFailureEvent(:final message):
        final ready = _ready;
        if (ready != null && !ready.isCompleted) {
          ready.completeError(StateError(message));
        }
        onFailure?.call(message);
    }
  }
}
