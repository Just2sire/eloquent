import "package:eloquent/features/dictation/data/services/prompts.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("buildCleanPrompt", () {
    test("termine par la transcription brute", () {
      // Arrange
      const rawText = "euh je pense qu'on devrait y aller";

      // Act
      final prompt = buildCleanPrompt(
        rawText: rawText,
        language: DictationLanguage.fr,
      );

      // Assert
      expect(prompt.endsWith("Transcription :\n$rawText"), isTrue);
    });

    test("n'injecte aucun vocabulaire quand la liste est vide", () {
      // Arrange
      const rawText = "bonjour";

      // Act
      final prompt = buildCleanPrompt(
        rawText: rawText,
        language: DictationLanguage.fr,
      );

      // Assert
      expect(prompt.contains("Vocabulaire personnalisé"), isFalse);
    });

    test("injecte le vocabulaire personnalisé dans l'ordre fourni", () {
      // Arrange
      const words = ["Kossi", "Eloquent"];

      // Act
      final prompt = buildCleanPrompt(
        rawText: "kossi utilise eloquent",
        language: DictationLanguage.fr,
        customWords: words,
      );

      // Assert
      expect(prompt.contains("Kossi, Eloquent"), isTrue);
    });

    test("utilise les consignes anglaises pour la langue anglaise", () {
      // Arrange
      const rawText = "hello";

      // Act
      final prompt = buildCleanPrompt(
        rawText: rawText,
        language: DictationLanguage.en,
      );

      // Assert
      expect(prompt.contains("voice transcription cleaning assistant"), isTrue);
    });
  });

  group("buildTransformPrompt", () {
    test("place le texte après les consignes", () {
      // Arrange
      const text = "Le rendez-vous est confirmé.";

      // Act
      final prompt = buildTransformPrompt(
        text: text,
        type: TransformType.formal,
        language: DictationLanguage.fr,
      );

      // Assert
      expect(prompt.endsWith(text), isTrue);
    });

    test("écrit les consignes dans la langue demandée", () {
      // Arrange
      const text = "Bonjour";

      // Act
      final prompt = buildTransformPrompt(
        text: text,
        type: TransformType.short,
        language: DictationLanguage.en,
      );

      // Assert
      expect(prompt.contains("keeping only the essentials"), isTrue);
    });

    test("couvre chaque outil dans les deux langues", () {
      // Arrange
      final missing = <String>[];

      // Act
      for (final type in TransformType.values) {
        final byLanguage = kTransformPrompts[type];
        for (final language in DictationLanguage.values) {
          final prompt = byLanguage?[language];
          if (prompt == null || prompt.trim().isEmpty) {
            missing.add("${type.name}/${language.name}");
          }
        }
      }

      // Assert
      expect(missing, isEmpty);
    });
  });
}
