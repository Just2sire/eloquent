import "package:eloquent/core/constants/model_catalog.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/ai_model_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("tierModels", () {
    test("retourne la liste de téléchargement du palier demandé", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final models = container.read(tierModelsProvider(DeviceTier.tier2));

      // Assert
      expect(
        models.map((model) => model.id),
        kTierModels[DeviceTier.tier2]!.map((model) => model.id),
      );
    });

    test("expose au moins un modèle pour chaque palier", () {
      // Arrange
      final container = ProviderContainer.test();

      // Act
      final emptyTiers = DeviceTier.values.where(
        (tier) => container.read(tierModelsProvider(tier)).isEmpty,
      );

      // Assert
      expect(emptyTiers, isEmpty);
    });
  });
}
