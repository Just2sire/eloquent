import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/datasources/background_download_service.dart";

part "background_download_providers.g.dart";

/// Service qui maintient le téléchargement des modèles actif en arrière-plan.
@Riverpod(keepAlive: true)
BackgroundDownloadService backgroundDownloadService(Ref ref) {
  return MethodChannelBackgroundDownloadService();
}
