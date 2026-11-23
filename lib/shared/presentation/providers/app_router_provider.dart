import "package:go_router/go_router.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/configs/logger.dart";
import "../../../core/errors/app_error.dart";
import "../../../core/routing/app_router.dart";
import "../../../features/settings/presentation/providers/settings_providers.dart";

part "app_router_provider.g.dart";

/// Routeur de l'application.
///
/// Chaque `ProviderScope` dispose de sa propre instance, ce qui isole l'état
/// de navigation entre les tests. Le routeur reste en place pour toute la vie
/// de l'application : la garde d'onboarding relit les réglages à chaque
/// navigation plutôt que de reconstruire le routeur.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return router(
    onboardingRequired: () async {
      try {
        final settings = await ref.read(settingsProvider.future);
        return settings.isFirstLaunch;
      } on AppError catch (error, stackTrace) {
        // Des réglages illisibles ne doivent pas bloquer l'application sur un
        // parcours dont la fin ne pourrait pas être enregistrée.
        Log.e("Réglages illisibles", error: error, stackTrace: stackTrace);
        return false;
      }
    },
  );
}
