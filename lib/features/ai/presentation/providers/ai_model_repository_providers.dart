import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/repositories/index.dart";
import "../../domain/repositories/index.dart";
import "model_download_providers.dart";
import "model_storage_providers.dart";

part "ai_model_repository_providers.g.dart";

/// Accès aux modèles embarqués : état local, préparation, suppression.
@Riverpod(keepAlive: true)
AiModelRepository aiModelRepository(Ref ref) {
  return AiModelRepositoryImpl(
    ref.watch(modelManagerDataSourceProvider),
    ref.watch(modelDownloaderProvider),
  );
}
