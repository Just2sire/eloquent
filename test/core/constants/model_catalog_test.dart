import "package:eloquent/core/constants/model_catalog.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

/// Tous les modèles connus du catalogue, paliers et hors paliers.
const _catalog = [
  kZipformerFr,
  kWhisperBaseFr,
  kWhisperSmallFr,
  kQwen3Int4,
  kQwen25Int8,
  kGemma4E2B,
  kMiniLMEmbedding,
];

/// Tous les modèles proposés par au moins un palier.
List<AiModelConfig> _tierModels() {
  return kTierModels.values.expand((models) => models).toList();
}

void main() {
  group("catalogue de modèles", () {
    test("chaque identifiant désigne une seule instance de modèle", () {
      // Arrange
      final instancesById = <String, Set<AiModelConfig>>{};

      // Act
      for (final model in _catalog) {
        instancesById.putIfAbsent(model.id, () => {}).add(model);
      }

      // Assert
      final duplicated = instancesById.entries.where(
        (entry) => entry.value.length > 1,
      );
      expect(duplicated, isEmpty);
    });

    test("chaque palier propose un modèle ASR et un modèle LLM", () {
      for (final entry in kTierModels.entries) {
        // Arrange
        final types = entry.value.map((model) => model.type).toSet();

        // Act
        final coversBothTypes =
            types.contains(AiModelType.asr) && types.contains(AiModelType.llm);

        // Assert
        expect(
          coversBothTypes,
          isTrue,
          reason: "le palier ${entry.key.name} est incomplet",
        );
      }
    });

    test("aucun modèle n'est proposé sous son palier minimal", () {
      for (final entry in kTierModels.entries) {
        for (final model in entry.value) {
          // Arrange
          final tierIndex = entry.key.index;
          final minTierIndex = model.minTier.index;

          // Act
          final isSupported = minTierIndex <= tierIndex;

          // Assert
          expect(
            isSupported,
            isTrue,
            reason: "${model.id} exige ${model.minTier.name}",
          );
        }
      }
    });

    test("chaque modèle téléchargé déclare ses empreintes", () {
      // Arrange
      final tierModels = _tierModels();

      // Act
      final unverified = tierModels.where((model) => !model.isVerified);

      // Assert
      expect(unverified, isEmpty);
    });

    test("chaque fichier téléchargé a une adresse", () {
      // Arrange
      final files = _tierModels().expand((model) => model.files);

      // Act
      final withoutUrl = files.where((file) => file.url.isEmpty);

      // Assert
      expect(withoutUrl, isEmpty);
    });

    test("le modèle d'embedding n'est téléchargé avec aucun palier", () {
      // Arrange
      final tierModels = _tierModels();

      // Act
      final isTierModel = tierModels.contains(kMiniLMEmbedding);

      // Assert
      expect(isTierModel, isFalse);
    });

    test("le modèle polyvalent est multimodal mais pas encore téléchargé", () {
      // Act / Assert : Gemma 4 sait transcrire l'audio…
      expect(kGemma4E2B.supportsAudioAsr, isTrue);
      expect(kGemma4E2B.minTier, DeviceTier.tier2);
      // …mais, non vérifié, il reste hors des paliers téléchargés.
      expect(kGemma4E2B.isVerified, isFalse);
      expect(_tierModels().contains(kGemma4E2B), isFalse);
    });

    test("chaque modèle ASR déclare sa langue", () {
      // Arrange
      final asrModels = _tierModels().where(
        (model) => model.type == AiModelType.asr,
      );

      // Act
      final missingLanguage = asrModels.where(
        (model) => model.language == null,
      );

      // Assert
      expect(missingLanguage, isEmpty);
    });
  });
}
