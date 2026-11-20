// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'isar_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Base de données locale Isar.
///
/// Ouverte dans `main()` et injectée via `ProviderScope.overrides` : les
/// repositories doivent y accéder de façon synchrone.

@ProviderFor(isar)
final isarProvider = IsarProvider._();

/// Base de données locale Isar.
///
/// Ouverte dans `main()` et injectée via `ProviderScope.overrides` : les
/// repositories doivent y accéder de façon synchrone.

final class IsarProvider extends $FunctionalProvider<Isar, Isar, Isar>
    with $Provider<Isar> {
  /// Base de données locale Isar.
  ///
  /// Ouverte dans `main()` et injectée via `ProviderScope.overrides` : les
  /// repositories doivent y accéder de façon synchrone.
  IsarProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isarProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isarHash();

  @$internal
  @override
  $ProviderElement<Isar> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Isar create(Ref ref) {
    return isar(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Isar value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Isar>(value),
    );
  }
}

String _$isarHash() => r'993519f2b5ad12e045d24bc793791d1ac3e49cae';
