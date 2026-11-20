// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Préférences partagées de l'application.
///
/// Injectées depuis `main()` via `ProviderScope.overrides` : le provider ne
/// peut pas être asynchrone, la lecture doit être immédiate.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Préférences partagées de l'application.
///
/// Injectées depuis `main()` via `ProviderScope.overrides` : le provider ne
/// peut pas être asynchrone, la lecture doit être immédiate.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Préférences partagées de l'application.
  ///
  /// Injectées depuis `main()` via `ProviderScope.overrides` : le provider ne
  /// peut pas être asynchrone, la lecture doit être immédiate.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'69c47cf089be644ff945eb90b618154c37d0ea5e';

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

@ProviderFor(storageService)
final storageServiceProvider = StorageServiceProvider._();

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

final class StorageServiceProvider
    extends
        $FunctionalProvider<
          StorageRepositoryImpl,
          StorageRepositoryImpl,
          StorageRepositoryImpl
        >
    with $Provider<StorageRepositoryImpl> {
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
  StorageServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storageServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storageServiceHash();

  @$internal
  @override
  $ProviderElement<StorageRepositoryImpl> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StorageRepositoryImpl create(Ref ref) {
    return storageService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StorageRepositoryImpl value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StorageRepositoryImpl>(value),
    );
  }
}

String _$storageServiceHash() => r'3d619e8a0765d25a9d725db98bf15773980ab658';
