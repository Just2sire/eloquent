import "dart:typed_data";

/// Fréquence d'échantillonnage attendue par les modèles sherpa-onnx.
const int kSampleRate = 16000;

/// Silence ajouté en fin de flux pour « vider » le décodeur.
///
/// Avec 0,5 s, les un à trois derniers mots d'une phrase sont perdus ; 0,8 s
/// les restitue (mesuré dans le POC 0.1). Les exemples officiels utilisent
/// 0,66 s, on garde une marge.
const double kTailPadSeconds = 0.8;

/// Convertit du PCM 16 bits little-endian en flottants normalisés [-1, 1].
Float32List pcm16ToFloat32(Uint8List bytes) {
  final count = bytes.lengthInBytes ~/ 2;
  final samples = Float32List(count);
  final view = ByteData.sublistView(bytes);

  for (var i = 0; i < count; i++) {
    samples[i] = view.getInt16(i * 2, Endian.little) / 32768.0;
  }

  return samples;
}
