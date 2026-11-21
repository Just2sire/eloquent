// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_model_repository_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Accès aux modèles embarqués : état local, préparation, suppression.

@ProviderFor(aiModelRepository)
final aiModelRepositoryProvider = AiModelRepositoryProvider._();

/// Accès aux modèles embarqués : état local, préparation, suppression.

final class AiModelRepositoryProvider
    extends
        $FunctionalProvider<
          AiModelRepository,
          AiModelRepository,
          AiModelRepository
        >
    with $Provider<AiModelRepository> {
  /// Accès aux modèles embarqués : état local, préparation, suppression.
  AiModelRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiModelRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiModelRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiModelRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AiModelRepository create(Ref ref) {
    return aiModelRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiModelRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiModelRepository>(value),
    );
  }
}

String _$aiModelRepositoryHash() => r'ac67879b093f833d60a80d095fbff49c8dc42f89';
