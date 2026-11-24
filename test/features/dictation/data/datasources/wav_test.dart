import "dart:typed_data";

import "package:eloquent/features/dictation/data/datasources/wav.dart";
import "package:flutter_test/flutter_test.dart";

String _ascii(Uint8List bytes, int offset, int length) {
  return String.fromCharCodes(bytes.sublist(offset, offset + length));
}

void main() {
  group("pcm16ToWav", () {
    final pcm = Uint8List.fromList(List<int>.generate(100, (i) => i % 256));

    test("préfixe un en-tête de 44 octets au PCM", () {
      // Act
      final wav = pcm16ToWav(pcm);

      // Assert
      expect(wav.length, kWavHeaderBytes + pcm.length);
      expect(wav.sublist(kWavHeaderBytes), pcm);
    });

    test("écrit les marqueurs RIFF / WAVE / data", () {
      // Act
      final wav = pcm16ToWav(pcm);

      // Assert
      expect(_ascii(wav, 0, 4), "RIFF");
      expect(_ascii(wav, 8, 4), "WAVE");
      expect(_ascii(wav, 36, 4), "data");
    });

    test("déclare le format mono 16 kHz 16 bits en little-endian", () {
      // Act
      final wav = pcm16ToWav(pcm);
      final header = ByteData.sublistView(wav, 0, kWavHeaderBytes);

      // Assert
      expect(header.getUint16(20, Endian.little), 1); // PCM
      expect(header.getUint16(22, Endian.little), 1); // mono
      expect(header.getUint32(24, Endian.little), 16000); // sampleRate
      expect(header.getUint16(34, Endian.little), 16); // bits
      expect(header.getUint32(40, Endian.little), pcm.length); // data size
      expect(header.getUint32(4, Endian.little), 36 + pcm.length); // RIFF size
    });

    test("respecte un sampleRate et un nombre de canaux personnalisés", () {
      // Act
      final wav = pcm16ToWav(pcm, sampleRate: 44100, numChannels: 2);
      final header = ByteData.sublistView(wav, 0, kWavHeaderBytes);

      // Assert
      expect(header.getUint32(24, Endian.little), 44100);
      expect(header.getUint16(22, Endian.little), 2);
      // byteRate = sampleRate * channels * 2
      expect(header.getUint32(28, Endian.little), 44100 * 2 * 2);
    });
  });
}
