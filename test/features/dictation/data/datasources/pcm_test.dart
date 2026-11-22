import "dart:typed_data";

import "package:eloquent/features/dictation/data/datasources/pcm.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("pcm16ToFloat32", () {
    test("convertit le petit-boutiste en flottants normalisés", () {
      // Arrange
      final bytes = Uint8List.fromList([
        0x00, 0x00, // 0
        0xFF, 0x7F, // 32767
        0x00, 0x80, // -32768
      ]);

      // Act
      final samples = pcm16ToFloat32(bytes);

      // Assert
      expect(samples, [0.0, 32767 / 32768, -1.0]);
    });

    test("ignore l'octet orphelin d'un tampon impair", () {
      // Arrange
      final bytes = Uint8List.fromList([0x00, 0x00, 0x7F]);

      // Act
      final samples = pcm16ToFloat32(bytes);

      // Assert
      expect(samples, hasLength(1));
    });

    test("renvoie une liste vide pour un tampon vide", () {
      // Arrange
      final bytes = Uint8List(0);

      // Act
      final samples = pcm16ToFloat32(bytes);

      // Assert
      expect(samples, isEmpty);
    });
  });
}
