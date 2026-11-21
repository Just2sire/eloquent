// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_download_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Téléchargement des modèles depuis le réseau.

@ProviderFor(modelDownloader)
final modelDownloaderProvider = ModelDownloaderProvider._();

/// Téléchargement des modèles depuis le réseau.

final class ModelDownloaderProvider
    extends
        $FunctionalProvider<ModelDownloader, ModelDownloader, ModelDownloader>
    with $Provider<ModelDownloader> {
  /// Téléchargement des modèles depuis le réseau.
  ModelDownloaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'modelDownloaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$modelDownloaderHash();

  @$internal
  @override
  $ProviderElement<ModelDownloader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ModelDownloader create(Ref ref) {
    return modelDownloader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModelDownloader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ModelDownloader>(value),
    );
  }
}

String _$modelDownloaderHash() => r'2c2a783080d2f797d9354c4e77c4d1cbc9151131';
