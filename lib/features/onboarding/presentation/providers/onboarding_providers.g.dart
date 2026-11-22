// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Prépare les modèles du palier détecté au premier lancement.
///
/// Le palier est relu à chaque démarrage : un appareil ne change pas de RAM,
/// mais la détection reste la source de vérité plutôt qu'une valeur figée en
/// base au moment de l'installation.

@ProviderFor(Onboarding)
final onboardingProvider = OnboardingProvider._();

/// Prépare les modèles du palier détecté au premier lancement.
///
/// Le palier est relu à chaque démarrage : un appareil ne change pas de RAM,
/// mais la détection reste la source de vérité plutôt qu'une valeur figée en
/// base au moment de l'installation.
final class OnboardingProvider
    extends $NotifierProvider<Onboarding, OnboardingStatus> {
  /// Prépare les modèles du palier détecté au premier lancement.
  ///
  /// Le palier est relu à chaque démarrage : un appareil ne change pas de RAM,
  /// mais la détection reste la source de vérité plutôt qu'une valeur figée en
  /// base au moment de l'installation.
  OnboardingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingHash();

  @$internal
  @override
  Onboarding create() => Onboarding();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingStatus>(value),
    );
  }
}

String _$onboardingHash() => r'bf75294ae9201d6ed80ce18c7e77315949312699';

/// Prépare les modèles du palier détecté au premier lancement.
///
/// Le palier est relu à chaque démarrage : un appareil ne change pas de RAM,
/// mais la détection reste la source de vérité plutôt qu'une valeur figée en
/// base au moment de l'installation.

abstract class _$Onboarding extends $Notifier<OnboardingStatus> {
  OnboardingStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OnboardingStatus, OnboardingStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OnboardingStatus, OnboardingStatus>,
              OnboardingStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
