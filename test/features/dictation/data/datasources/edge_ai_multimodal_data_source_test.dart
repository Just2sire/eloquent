import "package:eloquent/features/dictation/data/datasources/edge_ai_multimodal_data_source.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("buildTranscribeInstruction", () {
    test("cible le français", () {
      // Act
      final instruction = buildTranscribeInstruction("fr");

      // Assert
      expect(instruction, contains("French"));
      expect(instruction.toLowerCase(), contains("transcribe"));
    });

    test("cible l'anglais", () {
      // Act
      final instruction = buildTranscribeInstruction("en");

      // Assert
      expect(instruction, contains("English"));
    });

    test("retombe sur une cible générique si la langue est inconnue", () {
      // Act
      final instruction = buildTranscribeInstruction(null);

      // Assert
      expect(instruction, contains("the spoken language"));
    });

    test("interdit la traduction et le commentaire", () {
      // Act
      final instruction = buildTranscribeInstruction("fr");

      // Assert
      expect(instruction.toLowerCase(), contains("no comment"));
      expect(instruction.toLowerCase(), contains("no "));
    });
  });
}
