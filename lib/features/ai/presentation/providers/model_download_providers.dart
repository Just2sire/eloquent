import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/datasources/index.dart";
import "model_storage_providers.dart";

part "model_download_providers.g.dart";

/// Téléchargement des modèles depuis le réseau.
@Riverpod(keepAlive: true)
ModelDownloader modelDownloader(Ref ref) {
  return DioModelDownloader(ref.watch(modelsRootProvider));
}
