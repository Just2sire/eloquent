// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_model_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Modèles téléchargés au premier lancement pour un palier donné.

@ProviderFor(tierModels)
final tierModelsProvider = TierModelsFamily._();

/// Modèles téléchargés au premier lancement pour un palier donné.

final class TierModelsProvider
    extends
        $FunctionalProvider<
          List<AiModelConfig>,
          List<AiModelConfig>,
          List<AiModelConfig>
        >
    with $Provider<List<AiModelConfig>> {
  /// Modèles téléchargés au premier lancement pour un palier donné.
  TierModelsProvider._({
    required TierModelsFamily super.from,
    required DeviceTier super.argument,
  }) : super(
         retry: null,
         name: r'tierModelsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tierModelsHash();

  @override
  String toString() {
    return r'tierModelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<AiModelConfig>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<AiModelConfig> create(Ref ref) {
    final argument = this.argument as DeviceTier;
    return tierModels(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AiModelConfig> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AiModelConfig>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TierModelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tierModelsHash() => r'e3e1d47b15561f36ed06b050fbffe4fe4dfe96e1';

/// Modèles téléchargés au premier lancement pour un palier donné.

final class TierModelsFamily extends $Family
    with $FunctionalFamilyOverride<List<AiModelConfig>, DeviceTier> {
  TierModelsFamily._()
    : super(
        retry: null,
        name: r'tierModelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Modèles téléchargés au premier lancement pour un palier donné.

  TierModelsProvider call(DeviceTier tier) =>
      TierModelsProvider._(argument: tier, from: this);

  @override
  String toString() => r'tierModelsProvider';
}
