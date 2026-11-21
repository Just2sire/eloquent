import "../../domain/entities/index.dart";
import "model_manager_data_source.dart";

/// Téléchargement des modèles depuis le réseau.
abstract class ModelDownloader {
  Future<void> download(
    AiModelConfig config, {
    ProgressCallback? onProgress,
  });

  Future<void> cancelDownload(String modelId);
}
