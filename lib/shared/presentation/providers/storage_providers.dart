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

// /// Coffre chiffré de l'appareil, pour les clés sensibles.
// @Riverpod(keepAlive: true)
// FlutterSecureStorage flutterSecureStorage(Ref ref) {
//   return const FlutterSecureStorage(
//     iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
//   );
// }

/// Façade unique d'accès au stockage local.
///
/// Chaque clé de l'énumération `StorageKey` est routée automatiquement vers le
/// coffre chiffré ou vers les préférences partagées, selon son indicateur
/// `secure`.
///
/// ```dart
/// // Lire un token
/// final token = await ref
///     .read(storageServiceProvider)
///     .read(StorageKey.accessToken);
///
/// // Enregistrer une préférence
/// await ref
///     .read(storageServiceProvider)
///     .writeBool(StorageKey.onboardingCompleted, true);
///
/// // Déconnexion — ne nettoyer que les clés sensibles
/// await ref.read(storageServiceProvider).delete(StorageKey.accessToken);
/// await ref.read(storageServiceProvider).delete(StorageKey.refreshToken);
/// ```
@Riverpod(keepAlive: true)
StorageRepositoryImpl storageService(Ref ref) {
  return StorageRepositoryImpl(
    // secure: SecureStorage(ref.watch(flutterSecureStorageProvider)),
    regular: PrefsStorage(ref.watch(sharedPreferencesProvider)),
  );
}
