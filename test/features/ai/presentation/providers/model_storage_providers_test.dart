import "dart:io";

import "package:eloquent/core/constants/model_catalog.dart";
import "package:eloquent/features/ai/presentation/providers/model_storage_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("modelManagerDataSource", () {
    test("installe les modèles sous la racine injectée", () {
      // Arrange
      final root = Directory.systemTemp.createTempSync("eloquent_models_");
      addTearDown(() => root.deleteSync(recursive: true));
      final container = ProviderContainer.test(
        overrides: [modelsRootProvider.overrideWithValue(root)],
      );

      // Act
      final dataSource = container.read(modelManagerDataSourceProvider);
      final path = dataSource.getModelPath(kZipformerFr);

      // Assert
      expect(path, "${root.path}/${kZipformerFr.id}");
    });
  });
}
