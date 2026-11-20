import "package:isar_community/isar.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

part "isar_provider.g.dart";

/// Base de données locale Isar.
///
/// Ouverte dans `main()` et injectée via `ProviderScope.overrides` : les
/// repositories doivent y accéder de façon synchrone.
@Riverpod(keepAlive: true)
Isar isar(Ref ref) {
  throw UnimplementedError("Override in main via ProviderScope");
}
