import "dart:io";

import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/datasources/index.dart";

part "model_storage_providers.g.dart";

/// Racine des modèles installés.
///
/// Résolue dans `main()` puis injectée via `ProviderScope.overrides` :
/// `getModelPath` est synchrone et ne peut pas attendre `path_provider`.
@Riverpod(keepAlive: true)
Directory modelsRoot(Ref ref) {
  throw UnimplementedError("Override in main via ProviderScope");
}

/// Gestion locale du stockage des modèles.
@Riverpod(keepAlive: true)
ModelManagerDataSource modelManagerDataSource(Ref ref) {
  return LocalModelManagerDataSource(ref.watch(modelsRootProvider));
}
