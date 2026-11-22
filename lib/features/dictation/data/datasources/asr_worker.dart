import "dart:io";
import "dart:isolate";
import "dart:typed_data";

import "package:sherpa_onnx/sherpa_onnx.dart" as sherpa;

import "asr_messages.dart";
import "pcm.dart";

/// Point d'entrée de l'isolate ASR.
///
/// L'isolate tourne hors du thread UI : les appels FFI de sherpa-onnx sont
/// bloquants et ne doivent jamais figer l'interface. Chaque isolate a son
/// propre état FFI, les bindings sont donc initialisés ici.
Future<void> asrWorkerEntry(List<dynamic> args) async {
  final port = args[0] as SendPort;
  final commands = ReceivePort();
  port.send(commands.sendPort);

  await sherpa.initBindingsAsync();

  _StreamingEngine? engine;

  commands.listen((raw) {
    final command = raw as AsrCommand;

    try {
      switch (command) {
        case AsrInitCommand():
          engine?.dispose();
          engine = _StreamingEngine(command);
          port.send(const AsrReadyEvent());
        case AsrResetCommand():
          engine?.reset();
        case AsrAudioCommand():
          final text = engine?.accept(command.pcm16);
          if (text != null) port.send(AsrPartialEvent(text: text));
        case AsrFlushCommand():
          final current = engine;
          if (current != null) {
            port.send(AsrPartialEvent(text: current.flush(), isFinal: true));
          }
        case AsrShutdownCommand():
          engine?.dispose();
          engine = null;
          commands.close();
          Isolate.exit();
      }
    } catch (error) {
      port.send(AsrFailureEvent(error.toString()));
    }
  });
}

/// Moteur streaming : transducteur Zipformer.
///
/// L'endpointing intégré de sherpa-onnx n'est pas exploitable pour les
/// transducteurs (bug amont documenté dans le POC 0.1 : `NumTrailingSamples()`
/// renvoie 0 pour les extracteurs fbank). On garde donc un flux continu sans
/// réinitialisation, et on ajoute 0,8 s de silence au flush.
class _StreamingEngine {
  _StreamingEngine(AsrInitCommand command) {
    final directory = command.modelDir;
    final config = sherpa.OnlineRecognizerConfig(
      model: sherpa.OnlineModelConfig(
        transducer: sherpa.OnlineTransducerModelConfig(
          encoder: _findFile(directory, "encoder"),
          decoder: _findFile(directory, "decoder"),
          joiner: _findFile(directory, "joiner"),
        ),
        tokens: _findFile(directory, "tokens"),
        numThreads: command.numThreads,
        modelType: "zipformer2",
        debug: false,
      ),
      enableEndpoint: false,
      rule3MinUtteranceLength: 40,
    );

    _recognizer = sherpa.OnlineRecognizer(config);
    _stream = _recognizer.createStream();
  }

  late final sherpa.OnlineRecognizer _recognizer;
  late sherpa.OnlineStream _stream;

  String _lastText = "";

  /// Décode un morceau et renvoie le texte courant, `null` s'il est inchangé.
  String? accept(Uint8List pcm16) {
    _stream.acceptWaveform(
      samples: pcm16ToFloat32(pcm16),
      sampleRate: kSampleRate,
    );

    while (_recognizer.isReady(_stream)) {
      _recognizer.decode(_stream);
    }

    final text = _recognizer.getResult(_stream).text;
    if (text == _lastText) return null;

    _lastText = text;
    return text;
  }

  /// Ajoute un tampon de silence pour forcer l'émission des derniers tokens.
  String flush() {
    final silence = Float32List((kSampleRate * kTailPadSeconds).round());
    _stream.acceptWaveform(samples: silence, sampleRate: kSampleRate);

    while (_recognizer.isReady(_stream)) {
      _recognizer.decode(_stream);
    }

    final result = _recognizer.getResult(_stream).text.trim();
    final finalText = result.isNotEmpty ? result : _lastText.trim();
    _lastText = "";
    return finalText;
  }

  void reset() {
    _recognizer.reset(_stream);
    _lastText = "";
  }

  void dispose() {
    _stream.free();
    _recognizer.free();
  }
}

/// Retrouve un fichier du modèle à partir d'un marqueur (`encoder`, `decoder`,
/// `joiner`, `tokens`).
String _findFile(String directory, String marker) {
  final folder = Directory(directory);
  if (!folder.existsSync()) {
    throw StateError("Model directory not found: $directory");
  }

  final matches =
      folder
          .listSync()
          .whereType<File>()
          .where((file) => _basename(file.path).toLowerCase().contains(marker))
          .map((file) => file.path)
          .toList()
        ..sort();

  if (matches.isEmpty) {
    throw StateError("No '$marker' file in $directory");
  }

  return matches.first;
}

String _basename(String path) => path.split(Platform.pathSeparator).last;
