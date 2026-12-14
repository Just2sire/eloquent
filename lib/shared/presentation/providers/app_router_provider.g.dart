// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Routeur de l'application.
///
/// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
/// de navigation entre les tests. Le routeur reste en place pour toute la vie
/// de l'application : la garde d'onboarding relit les réglages à chaque
/// navigation plutôt que de reconstruire le routeur.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Routeur de l'application.
///
/// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
/// de navigation entre les tests. Le routeur reste en place pour toute la vie
/// de l'application : la garde d'onboarding relit les réglages à chaque
/// navigation plutôt que de reconstruire le routeur.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Routeur de l'application.
  ///
  /// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
  /// de navigation entre les tests. Le routeur reste en place pour toute la vie
  /// de l'application : la garde d'onboarding relit les réglages à chaque
  /// navigation plutôt que de reconstruire le routeur.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'75bbf26a622ff6495befacf6155f8801e6b2940d';
