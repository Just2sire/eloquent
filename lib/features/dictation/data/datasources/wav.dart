import "dart:typed_data";

/// Taille de l'en-tête WAV PCM canonique (RIFF + fmt + data).
const int kWavHeaderBytes = 44;

/// Enveloppe du PCM 16 bits little-endian dans un conteneur WAV.
///
/// Gemma 4 attend un WAV 16 kHz mono 16 bits : on préfixe les échantillons par
/// l'en-tête RIFF canonique de 44 octets, sans copier le PCM deux fois.
Uint8List pcm16ToWav(
  Uint8List pcm, {
  int sampleRate = 16000,
  int numChannels = 1,
}) {
  const bitsPerSample = 16;
  final byteRate = sampleRate * numChannels * bitsPerSample ~/ 8;
  final blockAlign = numChannels * bitsPerSample ~/ 8;
  final dataLength = pcm.length;

  final bytes = Uint8List(kWavHeaderBytes + dataLength);
  final header = ByteData.sublistView(bytes, 0, kWavHeaderBytes);

  // Marqueurs ASCII : RIFF / WAVE / fmt / data.
  _writeAscii(bytes, 0, "RIFF");
  _writeAscii(bytes, 8, "WAVE");
  _writeAscii(bytes, 12, "fmt ");
  _writeAscii(bytes, 36, "data");

  // Champs numériques little-endian.
  header
    ..setUint32(4, 36 + dataLength, Endian.little) // taille RIFF
    ..setUint32(16, 16, Endian.little) // taille du sous-chunk fmt
    ..setUint16(20, 1, Endian.little) // format PCM
    ..setUint16(22, numChannels, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, byteRate, Endian.little)
    ..setUint16(32, blockAlign, Endian.little)
    ..setUint16(34, bitsPerSample, Endian.little)
    ..setUint32(40, dataLength, Endian.little); // taille des données

  bytes.setRange(kWavHeaderBytes, bytes.length, pcm);
  return bytes;
}

void _writeAscii(Uint8List bytes, int offset, String ascii) {
  for (var i = 0; i < ascii.length; i++) {
    bytes[offset + i] = ascii.codeUnitAt(i);
  }
}
