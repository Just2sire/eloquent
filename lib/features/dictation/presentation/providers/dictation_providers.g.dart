// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dictation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Source de transcription streaming (mode `dual`, Sherpa), partagée.

@ProviderFor(asrDataSource)
final asrDataSourceProvider = AsrDataSourceProvider._();

/// Source de transcription streaming (mode `dual`, Sherpa), partagée.

final class AsrDataSourceProvider
    extends $FunctionalProvider<AsrDataSource, AsrDataSource, AsrDataSource>
    with $Provider<AsrDataSource> {
  /// Source de transcription streaming (mode `dual`, Sherpa), partagée.
  AsrDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'asrDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$asrDataSourceHash();

  @$internal
  @override
  $ProviderElement<AsrDataSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsrDataSource create(Ref ref) {
    return asrDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsrDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsrDataSource>(value),
    );
  }
}

String _$asrDataSourceHash() => r'ba8312447b7f20f8063260be78952df635ac039e';

/// Source de nettoyage LLM (mode `dual`, Qwen), partagée.

@ProviderFor(llmDataSource)
final llmDataSourceProvider = LlmDataSourceProvider._();

/// Source de nettoyage LLM (mode `dual`, Qwen), partagée.

final class LlmDataSourceProvider
    extends $FunctionalProvider<LlmDataSource, LlmDataSource, LlmDataSource>
    with $Provider<LlmDataSource> {
  /// Source de nettoyage LLM (mode `dual`, Qwen), partagée.
  LlmDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'llmDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$llmDataSourceHash();

  @$internal
  @override
  $ProviderElement<LlmDataSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LlmDataSource create(Ref ref) {
    return llmDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LlmDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LlmDataSource>(value),
    );
  }
}

String _$llmDataSourceHash() => r'dcbcdfe3034d0480fe280d1837015c433ce908db';

/// Modèle multimodal unique (mode `single`, Gemma 4) : ASR + nettoyage.

@ProviderFor(multimodalDataSource)
final multimodalDataSourceProvider = MultimodalDataSourceProvider._();

/// Modèle multimodal unique (mode `single`, Gemma 4) : ASR + nettoyage.

final class MultimodalDataSourceProvider
    extends
        $FunctionalProvider<
          MultimodalDataSource,
          MultimodalDataSource,
          MultimodalDataSource
        >
    with $Provider<MultimodalDataSource> {
  /// Modèle multimodal unique (mode `single`, Gemma 4) : ASR + nettoyage.
  MultimodalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'multimodalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$multimodalDataSourceHash();

  @$internal
  @override
  $ProviderElement<MultimodalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MultimodalDataSource create(Ref ref) {
    return multimodalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MultimodalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MultimodalDataSource>(value),
    );
  }
}

String _$multimodalDataSourceHash() =>
    r'048125fefd0ca3649f6928a354fd632dfc980345';

/// ASR « semblant de streaming » (mode `single`) adossé au modèle multimodal.

@ProviderFor(multimodalAsrDataSource)
final multimodalAsrDataSourceProvider = MultimodalAsrDataSourceProvider._();

/// ASR « semblant de streaming » (mode `single`) adossé au modèle multimodal.

final class MultimodalAsrDataSourceProvider
    extends $FunctionalProvider<AsrDataSource, AsrDataSource, AsrDataSource>
    with $Provider<AsrDataSource> {
  /// ASR « semblant de streaming » (mode `single`) adossé au modèle multimodal.
  MultimodalAsrDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'multimodalAsrDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$multimodalAsrDataSourceHash();

  @$internal
  @override
  $ProviderElement<AsrDataSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsrDataSource create(Ref ref) {
    return multimodalAsrDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsrDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsrDataSource>(value),
    );
  }
}

String _$multimodalAsrDataSourceHash() =>
    r'5667183e5ccc2c62c0f2a214d12a1b9f6ce30b0f';

/// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
///
/// `null` quand le catalogue ne propose aucun modèle ASR pour cette
/// combinaison : l'appelant doit alors retomber sur le modèle par défaut.

@ProviderFor(asrModel)
final asrModelProvider = AsrModelFamily._();

/// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
///
/// `null` quand le catalogue ne propose aucun modèle ASR pour cette
/// combinaison : l'appelant doit alors retomber sur le modèle par défaut.

final class AsrModelProvider
    extends $FunctionalProvider<AiModelConfig?, AiModelConfig?, AiModelConfig?>
    with $Provider<AiModelConfig?> {
  /// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
  ///
  /// `null` quand le catalogue ne propose aucun modèle ASR pour cette
  /// combinaison : l'appelant doit alors retomber sur le modèle par défaut.
  AsrModelProvider._({
    required AsrModelFamily super.from,
    required (DeviceTier, DictationLanguage) super.argument,
  }) : super(
         retry: null,
         name: r'asrModelProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$asrModelHash();

  @override
  String toString() {
    return r'asrModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AiModelConfig?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiModelConfig? create(Ref ref) {
    final argument = this.argument as (DeviceTier, DictationLanguage);
    return asrModel(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiModelConfig? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiModelConfig?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AsrModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$asrModelHash() => r'b7a47e4dae0a886fd8ed77d14e10e17855135027';

/// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
///
/// `null` quand le catalogue ne propose aucun modèle ASR pour cette
/// combinaison : l'appelant doit alors retomber sur le modèle par défaut.

final class AsrModelFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AiModelConfig?,
          (DeviceTier, DictationLanguage)
        > {
  AsrModelFamily._()
    : super(
        retry: null,
        name: r'asrModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
  ///
  /// `null` quand le catalogue ne propose aucun modèle ASR pour cette
  /// combinaison : l'appelant doit alors retomber sur le modèle par défaut.

  AsrModelProvider call(DeviceTier tier, DictationLanguage language) =>
      AsrModelProvider._(argument: (tier, language), from: this);

  @override
  String toString() => r'asrModelProvider';
}

/// Modèle de nettoyage LLM d'un palier donné.

@ProviderFor(llmModel)
final llmModelProvider = LlmModelFamily._();

/// Modèle de nettoyage LLM d'un palier donné.

final class LlmModelProvider
    extends $FunctionalProvider<AiModelConfig?, AiModelConfig?, AiModelConfig?>
    with $Provider<AiModelConfig?> {
  /// Modèle de nettoyage LLM d'un palier donné.
  LlmModelProvider._({
    required LlmModelFamily super.from,
    required DeviceTier super.argument,
  }) : super(
         retry: null,
         name: r'llmModelProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$llmModelHash();

  @override
  String toString() {
    return r'llmModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AiModelConfig?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiModelConfig? create(Ref ref) {
    final argument = this.argument as DeviceTier;
    return llmModel(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiModelConfig? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiModelConfig?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LlmModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$llmModelHash() => r'b731170b1cddae3f049df7b8039d6b466690cc27';

/// Modèle de nettoyage LLM d'un palier donné.

final class LlmModelFamily extends $Family
    with $FunctionalFamilyOverride<AiModelConfig?, DeviceTier> {
  LlmModelFamily._()
    : super(
        retry: null,
        name: r'llmModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Modèle de nettoyage LLM d'un palier donné.

  LlmModelProvider call(DeviceTier tier) =>
      LlmModelProvider._(argument: tier, from: this);

  @override
  String toString() => r'llmModelProvider';
}
