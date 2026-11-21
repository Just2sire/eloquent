import "../../domain/entities/index.dart";

/// Avancement d'un téléchargement, en fraction (0–1) et en octets.
typedef ProgressCallback =
    void Function(double progress, int downloaded, int total);

/// Gestion locale du cycle de vie des modèles : stockage et vérification.
abstract class ModelManagerDataSource {
  String getModelPath(AiModelConfig config);

  Future<bool> isDownloaded(AiModelConfig config);

  Future<bool> verifyChecksum(AiModelConfig config);

  Future<void> deleteModel(AiModelConfig config);

  Future<int> getAvailableStorageMb();
}
