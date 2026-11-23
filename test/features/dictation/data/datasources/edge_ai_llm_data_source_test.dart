import "package:eloquent/features/dictation/data/datasources/edge_ai_llm_data_source.dart";
import "package:flutter_edge_ai/flutter_edge_ai.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("LlmInferenceParams.fromMap", () {
    test("applique les valeurs par défaut sur une map vide", () {
      // Arrange
      const params = <String, dynamic>{};

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(inference.maxTokens, kDefaultLlmMaxTokens);
    });

    test("lit les paramètres du catalogue", () {
      // Arrange
      const params = <String, dynamic>{
        kLlmMaxTokens: 1024,
        kLlmTemperature: 0.2,
        kLlmTopK: 40,
        kLlmRandomSeed: 42,
      };

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(
        [
          inference.maxTokens,
          inference.temperature,
          inference.topK,
          inference.randomSeed,
        ],
        [1024, 0.2, 40, 42],
      );
    });

    test("ignore une valeur mal typée", () {
      // Arrange
      const params = <String, dynamic>{kLlmMaxTokens: "beaucoup"};

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(inference.maxTokens, kDefaultLlmMaxTokens);
    });

    test("accepte un entier là où un décimal est attendu", () {
      // Arrange
      const params = <String, dynamic>{kLlmTemperature: 1};

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(inference.temperature, 1.0);
    });

    test("retient le backend demandé", () {
      // Arrange
      const params = <String, dynamic>{kLlmBackend: "cpu"};

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(inference.backend, PreferredBackend.cpu);
    });

    test("retombe sur le GPU pour un backend inconnu", () {
      // Arrange
      const params = <String, dynamic>{kLlmBackend: "quantique"};

      // Act
      final inference = LlmInferenceParams.fromMap(params);

      // Assert
      expect(inference.backend, PreferredBackend.gpu);
    });
  });

  group("litertlmModelType", () {
    test("reconnaît Qwen3", () {
      // Arrange
      const path = "/models/qwen3-1-7b-int4/Qwen3-1.7B_dynamic_wi4b32.litertlm";

      // Act
      final type = litertlmModelType(path);

      // Assert
      expect(type, ModelType.qwen3);
    });

    test("reconnaît Qwen 2.5 comme un modèle ChatML", () {
      // Arrange
      const path = "/models/qwen2.5_1.5b_it_q8.litertlm";

      // Act
      final type = litertlmModelType(path);

      // Assert
      expect(type, ModelType.qwen);
    });

    test("retombe sur le gabarit générique pour un bundle inconnu", () {
      // Arrange
      const path = "/models/mystere.litertlm";

      // Act
      final type = litertlmModelType(path);

      // Assert
      expect(type, ModelType.general);
    });
  });
}
