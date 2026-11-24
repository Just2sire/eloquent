// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_strategy_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Mémoire vive disponible de l'appareil, en mégaoctets.

@ProviderFor(availableRamMb)
final availableRamMbProvider = AvailableRamMbProvider._();

/// Mémoire vive disponible de l'appareil, en mégaoctets.

final class AvailableRamMbProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Mémoire vive disponible de l'appareil, en mégaoctets.
  AvailableRamMbProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableRamMbProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableRamMbHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return availableRamMb(ref);
  }
}

String _$availableRamMbHash() => r'44d212e70eb8cdf21778b4c4aece24686ccd4258';

/// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
/// si le palier est trop faible pour le proposer.

@ProviderFor(singleStrategyModel)
final singleStrategyModelProvider = SingleStrategyModelFamily._();

/// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
/// si le palier est trop faible pour le proposer.

final class SingleStrategyModelProvider
    extends $FunctionalProvider<AiModelConfig?, AiModelConfig?, AiModelConfig?>
    with $Provider<AiModelConfig?> {
  /// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
  /// si le palier est trop faible pour le proposer.
  SingleStrategyModelProvider._({
    required SingleStrategyModelFamily super.from,
    required DeviceTier super.argument,
  }) : super(
         retry: null,
         name: r'singleStrategyModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$singleStrategyModelHash();

  @override
  String toString() {
    return r'singleStrategyModelProvider'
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
    return singleStrategyModel(ref, argument);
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
    return other is SingleStrategyModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$singleStrategyModelHash() =>
    r'cbd64263896e2e7170fbd463153c0e7968b1312a';

/// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
/// si le palier est trop faible pour le proposer.

final class SingleStrategyModelFamily extends $Family
    with $FunctionalFamilyOverride<AiModelConfig?, DeviceTier> {
  SingleStrategyModelFamily._()
    : super(
        retry: null,
        name: r'singleStrategyModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
  /// si le palier est trop faible pour le proposer.

  SingleStrategyModelProvider call(DeviceTier tier) =>
      SingleStrategyModelProvider._(argument: tier, from: this);

  @override
  String toString() => r'singleStrategyModelProvider';
}

/// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
///
/// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.

@ProviderFor(singleStrategyMemoryFit)
final singleStrategyMemoryFitProvider = SingleStrategyMemoryFitFamily._();

/// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
///
/// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.

final class SingleStrategyMemoryFitProvider
    extends
        $FunctionalProvider<
          AsyncValue<MemoryFit?>,
          MemoryFit?,
          FutureOr<MemoryFit?>
        >
    with $FutureModifier<MemoryFit?>, $FutureProvider<MemoryFit?> {
  /// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
  ///
  /// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.
  SingleStrategyMemoryFitProvider._({
    required SingleStrategyMemoryFitFamily super.from,
    required DeviceTier super.argument,
  }) : super(
         retry: null,
         name: r'singleStrategyMemoryFitProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$singleStrategyMemoryFitHash();

  @override
  String toString() {
    return r'singleStrategyMemoryFitProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MemoryFit?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MemoryFit?> create(Ref ref) {
    final argument = this.argument as DeviceTier;
    return singleStrategyMemoryFit(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SingleStrategyMemoryFitProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$singleStrategyMemoryFitHash() =>
    r'8c63b50ba9f6ed6a0f231f9fdf0d33ee13af1c2f';

/// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
///
/// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.

final class SingleStrategyMemoryFitFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MemoryFit?>, DeviceTier> {
  SingleStrategyMemoryFitFamily._()
    : super(
        retry: null,
        name: r'singleStrategyMemoryFitProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
  ///
  /// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.

  SingleStrategyMemoryFitProvider call(DeviceTier tier) =>
      SingleStrategyMemoryFitProvider._(argument: tier, from: this);

  @override
  String toString() => r'singleStrategyMemoryFitProvider';
}
