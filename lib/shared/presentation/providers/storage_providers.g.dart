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

@ProviderFor(storageService)
final storageServiceProvider = StorageServiceProvider._();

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

final class StorageServiceProvider
    extends
        $FunctionalProvider<
          StorageRepositoryImpl,
          StorageRepositoryImpl,
          StorageRepositoryImpl
        >
    with $Provider<StorageRepositoryImpl> {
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

String _$storageServiceHash() => r'777891039f3b731bbbb73eb13b431a14ff15a9cf';
