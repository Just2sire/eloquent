import "package:flutter/foundation.dart";
import "package:go_router/go_router.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/routing/app_router.dart";

part "app_router_provider.g.dart";

/// Routeur de l'application.
///
/// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
/// de navigation entre les tests. Le routeur n'est pas reconstruit à chaque
/// changement de session : un [ValueNotifier] force seulement une nouvelle
/// évaluation du `redirect`, donc la pile de navigation est préservée.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => router();
