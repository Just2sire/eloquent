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
/// de navigation entre les tests. Le routeur n'est pas reconstruit à chaque
/// changement de session : un [ValueNotifier] force seulement une nouvelle
/// évaluation du `redirect`, donc la pile de navigation est préservée.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Routeur de l'application.
///
/// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
/// de navigation entre les tests. Le routeur n'est pas reconstruit à chaque
/// changement de session : un [ValueNotifier] force seulement une nouvelle
/// évaluation du `redirect`, donc la pile de navigation est préservée.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Routeur de l'application.
  ///
  /// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
  /// de navigation entre les tests. Le routeur n'est pas reconstruit à chaque
  /// changement de session : un [ValueNotifier] force seulement une nouvelle
  /// évaluation du `redirect`, donc la pile de navigation est préservée.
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

String _$appRouterHash() => r'a0887dafe3abd63a1f2f8a909b630f458a3d68f2';
