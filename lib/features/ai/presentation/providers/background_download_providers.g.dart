// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'background_download_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Service qui maintient le téléchargement des modèles actif en arrière-plan.

@ProviderFor(backgroundDownloadService)
final backgroundDownloadServiceProvider = BackgroundDownloadServiceProvider._();

/// Service qui maintient le téléchargement des modèles actif en arrière-plan.

final class BackgroundDownloadServiceProvider
    extends
        $FunctionalProvider<
          BackgroundDownloadService,
          BackgroundDownloadService,
          BackgroundDownloadService
        >
    with $Provider<BackgroundDownloadService> {
  /// Service qui maintient le téléchargement des modèles actif en arrière-plan.
  BackgroundDownloadServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundDownloadServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundDownloadServiceHash();

  @$internal
  @override
  $ProviderElement<BackgroundDownloadService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BackgroundDownloadService create(Ref ref) {
    return backgroundDownloadService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackgroundDownloadService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackgroundDownloadService>(value),
    );
  }
}

String _$backgroundDownloadServiceHash() =>
    r'd3b00eab116b13c7627f96f65fefd02c27d293c1';
