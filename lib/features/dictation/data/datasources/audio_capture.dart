import "dart:async";
import "dart:typed_data";

import "package:permission_handler/permission_handler.dart";
import "package:record/record.dart";

/// Capture microphone en PCM 16 bits mono 16 kHz.
///
/// C'est exactement le format attendu par sherpa-onnx : aucune conversion
/// n'est nécessaire en aval.
class AudioCapture {
  AudioCapture() : _recorder = AudioRecorder();

  final AudioRecorder _recorder;

  /// Demande la permission micro et renvoie `false` si elle est refusée.
  ///
  /// Une permission définitivement refusée ouvre les réglages de l'app : sans
  /// cet écran, l'utilisateur ne peut plus jamais autoriser le micro depuis
  /// l'application.
  Future<bool> ensurePermission() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }

  /// Démarre le flux audio PCM 16 bits little-endian mono 16 kHz.
  Future<Stream<Uint8List>> start() {
    const config = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: 16000,
      numChannels: 1,
    );
    return _recorder.startStream(config);
  }

  Future<void> stop() async {
    try {
      await _recorder.stop();
    } on Exception {
      // Le micro peut déjà être libéré si l'enregistrement a échoué.
    }
  }

  Future<void> dispose() => _recorder.dispose();
}
