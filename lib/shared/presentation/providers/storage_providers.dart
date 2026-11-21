import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../data/repositories/storage_repository_impl.dart";
import "../../data/sources/prefs_storage.dart";

part "storage_providers.g.dart";

/// Préférences partagées de l'application.
///
/// Injectées depuis `main()` via `ProviderScope.overrides` : le provider ne
/// peut pas être asynchrone, la lecture doit être immédiate.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError("Override in main via ProviderScope");
}

/// Façade unique d'accès aux préférences locales.
///
/// Les clés de `StorageKey` sont préfixées par environnement
/// (`Env.storagePrefix`) : les builds de développement, de préversion et de
/// production ne partagent aucune donnée sur le même appareil.
///
/// ```dart
/// // Lire une préférence
/// final mode = await ref
///     .read(storageServiceProvider)
///     .read(StorageKey.themeMode);
///
/// // Enregistrer un booléen
/// await ref
///     .read(storageServiceProvider)
///     .writeBool(StorageKey.notificationsEnabled, true);
/// ```
@Riverpod(keepAlive: true)
StorageRepositoryImpl storageService(Ref ref) {
  return StorageRepositoryImpl(
    PrefsStorage(ref.watch(sharedPreferencesProvider)),
  );
}
