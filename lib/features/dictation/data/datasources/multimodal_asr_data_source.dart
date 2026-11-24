import "dart:async";
import "dart:typed_data";

import "../../../../core/configs/logger.dart";
import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "asr_data_source.dart";
import "audio_capture.dart";
import "multimodal_data_source.dart";
import "wav.dart";

/// Intervalle par défaut entre deux transcriptions partielles.
const Duration kPartialTranscribeInterval = Duration(seconds: 3);

/// ASR en « semblant de streaming » pour le mode `single` (Gemma 4).
///
/// Le modèle multimodal ne transcrit qu'un fichier complet : on enregistre en
/// continu, puis on re-transcrit périodiquement l'audio accumulé pour émettre
/// des hypothèses partielles, et une dernière fois au stop. Le modèle est
/// chargé en amont (partagé avec le nettoyage) : cette source ne fait que
/// l'utiliser.
class MultimodalAsrDataSource implements AsrDataSource {
  MultimodalAsrDataSource(
    this._multimodal, {
    AudioCapture? capture,
    this.interval = kPartialTranscribeInterval,
  }) : _capture = capture ?? AudioCapture();

  final MultimodalDataSource _multimodal;
  final AudioCapture _capture;
  final Duration interval;

  String _language = "";
  bool _ready = false;

  final BytesBuilder _pcm = BytesBuilder(copy: false);
  StreamController<AsrChunk>? _chunks;
  StreamSubscription<Uint8List>? _audio;
  Timer? _timer;
  bool _transcribing = false;
  String _latest = "";

  @override
  bool get isReady => _ready;

  /// `modelPath` est informatif : le modèle multimodal est chargé en amont par
  /// l'appelant (il sert aussi au nettoyage). On vérifie seulement qu'il l'est.
  @override
  Future<void> initialize({
    required String language,
    required String modelPath,
  }) async {
    if (!_multimodal.isLoaded) {
      throw const AsrInitError("Modèle multimodal non chargé");
    }
    _language = language;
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
    _chunks = chunks;
    _pcm.clear();
    _latest = "";

    unawaited(_startCapture(chunks));
    return chunks.stream;
  }

  @override
  Future<void> stopStreaming() async {
    final chunks = _chunks;
    if (chunks == null) return;

    _timer?.cancel();
    _timer = null;
    await _audio?.cancel();
    _audio = null;
    await _capture.stop();

    // Laisser une passe périodique en cours se terminer avant la passe finale.
    while (_transcribing) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    final pcm = _pcm.toBytes();
    try {
      final text = pcm.isEmpty
          ? _latest
          : await _collect(
              _multimodal.transcribe(pcm16ToWav(pcm), language: _language),
            );
      if (!chunks.isClosed) chunks.add(AsrChunk(text: text, isFinal: true));
    } on Object catch (error) {
      if (!chunks.isClosed) chunks.addError(AsrInitError(error.toString()));
    }

    if (!chunks.isClosed) await chunks.close();
    if (identical(_chunks, chunks)) _chunks = null;
  }

  @override
  Future<void> dispose() async {
    await stopStreaming();
    await _capture.dispose();
    _ready = false;
  }

  Future<void> _startCapture(StreamController<AsrChunk> chunks) async {
    try {
      final granted = await _capture.ensurePermission();
      if (!granted) throw const MicrophonePermissionError();

      final audio = await _capture.start();
      if (!identical(_chunks, chunks)) {
        // `stopStreaming` est arrivé pendant la demande de permission.
        await _capture.stop();
        return;
      }

      _audio = audio.listen(_pcm.add);
      _timer = Timer.periodic(
        interval,
        (_) => unawaited(_transcribePartial(chunks)),
      );
    } on AppError catch (error) {
      _emitError(chunks, error);
    } catch (error) {
      _emitError(chunks, AsrInitError(error.toString()));
    }
  }

  Future<void> _transcribePartial(StreamController<AsrChunk> chunks) async {
    if (_transcribing || chunks.isClosed) return;

    final pcm = _pcm.toBytes();
    if (pcm.isEmpty) return;

    _transcribing = true;
    try {
      final text = await _collect(
        _multimodal.transcribe(pcm16ToWav(pcm), language: _language),
      );
      if (!chunks.isClosed && text.isNotEmpty) {
        _latest = text;
        chunks.add(AsrChunk(text: text));
      }
    } on Object catch (error) {
      // Une passe périodique qui échoue ne tue pas la session : on log.
      Log.w("Transcription partielle échouée : $error", tag: "asr");
    } finally {
      _transcribing = false;
    }
  }

  Future<String> _collect(Stream<String> tokens) async {
    final buffer = StringBuffer();
    await for (final token in tokens) {
      buffer.write(token);
    }
    return buffer.toString().trim();
  }

  void _emitError(StreamController<AsrChunk> chunks, AppError error) {
    if (!chunks.isClosed) {
      chunks.addError(error);
      unawaited(chunks.close());
    }
    _timer?.cancel();
    _timer = null;
    if (identical(_chunks, chunks)) _chunks = null;
  }
}
