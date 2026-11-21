// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_storage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Racine des modèles installés.
///
/// Résolue dans `main()` puis injectée via `ProviderScope.overrides` :
/// `getModelPath` est synchrone et ne peut pas attendre `path_provider`.

@ProviderFor(modelsRoot)
final modelsRootProvider = ModelsRootProvider._();

/// Racine des modèles installés.
///
/// Résolue dans `main()` puis injectée via `ProviderScope.overrides` :
/// `getModelPath` est synchrone et ne peut pas attendre `path_provider`.

final class ModelsRootProvider
    extends $FunctionalProvider<Directory, Directory, Directory>
    with $Provider<Directory> {
  /// Racine des modèles installés.
  ///
  /// Résolue dans `main()` puis injectée via `ProviderScope.overrides` :
  /// `getModelPath` est synchrone et ne peut pas attendre `path_provider`.
  ModelsRootProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'modelsRootProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$modelsRootHash();

  @$internal
  @override
  $ProviderElement<Directory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Directory create(Ref ref) {
    return modelsRoot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Directory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Directory>(value),
    );
  }
}

String _$modelsRootHash() => r'c52b356231f3b1a3cbb87f90445b0c1b18a6b158';

/// Gestion locale du stockage des modèles.

@ProviderFor(modelManagerDataSource)
final modelManagerDataSourceProvider = ModelManagerDataSourceProvider._();

/// Gestion locale du stockage des modèles.

final class ModelManagerDataSourceProvider
    extends
        $FunctionalProvider<
          ModelManagerDataSource,
          ModelManagerDataSource,
          ModelManagerDataSource
        >
    with $Provider<ModelManagerDataSource> {
  /// Gestion locale du stockage des modèles.
  ModelManagerDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'modelManagerDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$modelManagerDataSourceHash();

  @$internal
  @override
  $ProviderElement<ModelManagerDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ModelManagerDataSource create(Ref ref) {
    return modelManagerDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModelManagerDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ModelManagerDataSource>(value),
    );
  }
}

String _$modelManagerDataSourceHash() =>
    r'd1af94b1803e1530e740817bb840a67c9f192564';
