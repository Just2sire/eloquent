import "package:eloquent/core/constants/model_catalog.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/dictation/presentation/providers/dictation_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("asrModel", () {
    test("retient le modèle de la langue demandée", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final model = container.read(
        asrModelProvider(DeviceTier.tier1, DictationLanguage.fr),
      );

      // Assert
      expect(model?.id, kZipformerFr.id);
    });

    test("retombe sur le modèle Tier 1 quand le palier n'en a pas", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final model = container.read(
        asrModelProvider(DeviceTier.tier2, DictationLanguage.fr),
      );

      // Assert
      expect(model?.id, kZipformerFr.id);
    });

    test("retourne null quand le catalogue ignore la langue", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final model = container.read(
        asrModelProvider(DeviceTier.tier1, DictationLanguage.en),
      );

      // Assert
      expect(model, isNull);
    });
  });

  group("llmModel", () {
    test("retient le modèle de nettoyage du palier", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final model = container.read(llmModelProvider(DeviceTier.tier1));

      // Assert
      expect(model?.id, kQwen3Int4.id);
    });

    test("retombe sur le LLM Tier 1 quand le palier n'en a pas", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final model = container.read(llmModelProvider(DeviceTier.tier3));

      // Assert
      expect(model?.id, kQwen3Int4.id);
    });
  });
}
