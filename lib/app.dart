import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "core/configs/env.dart";
import "core/configs/logger.dart";
import "core/routing/app_navigator_key.dart";
import "core/routing/deep_link_router.dart";
import "l10n/app_localizations.dart";
import "shared/data/services/notification_service.dart";
import "shared/presentation/providers/index.dart"
    show
        appLocaleProvider,
        lightThemeProvider,
        darkThemeProvider,
        appThemeModeProvider,
        appRouterProvider,
        deepLinkServiceProvider,
        flutterLocalNotificationsPluginProvider;

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => AppState();
}

class AppState extends ConsumerState<App> {
  StreamSubscription<Uri>? _deepLinkSubscription;

  @override
  void initState() {
    super.initState();
    _handleLaunchFromNotification();
    _listenToDeepLinks();
  }

  @override
  void dispose() {
    _deepLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(appLocaleProvider);
    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final appRouter = ref.watch(appRouterProvider);

    return MaterialApp.router(
      locale: locale,
      title: Env.appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }

  /// Écoute le lien qui a lancé l'app puis les liens reçus à chaud.
  Future<void> _listenToDeepLinks() async {
    final service = ref.read(deepLinkServiceProvider);

    try {
      final initialLink = await service.getInitialLink();
      if (initialLink != null) unawaited(_openDeepLink(initialLink));
    } catch (error, stackTrace) {
      Log.e(
        "Failed to read the initial deep link",
        tag: "DeepLink",
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      _deepLinkSubscription = service.linkStream.listen(
        _openDeepLink,
        onError: (Object error, StackTrace stackTrace) {
          Log.e(
            "Deep link stream failed",
            tag: "DeepLink",
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
    } catch (error, stackTrace) {
      Log.e(
        "Failed to subscribe to deep links",
        tag: "DeepLink",
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Traduit un lien entrant en route interne puis navigue.
  ///
  /// Un lien de réinitialisation ouvre d'abord sa session Supabase éphémère :
  /// la page de reset lit ensuite cet état pour afficher le formulaire.
  Future<void> _openDeepLink(Uri uri) async {
    final route = resolveDeepLinkRoute(uri);
    if (route == null) {
      Log.w("Ignored unknown deep link: $uri", tag: "DeepLink");
      return;
    }

    // if (route == AppRoutes.authResetPassword) {
    //   final failure = await ref
    //       .read(passwordRecoveryControllerProvider.notifier)
    //       .recover(uri);
    //   if (failure != null) {
    //     Log.w(
    //       "Password recovery link rejected (${failure.label})",
    //       tag: "DeepLink",
    //     );
    //   }
    // }

    Log.i("Deep link opened, route: $route", tag: "DeepLink");

    // addPostFrameCallback : GoRouter doit être monté avant de naviguer.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final router = AppNavigatorKey.instance.currentState;
      if (router == null) {
        Log.w("Router not ready for deep link: $route", tag: "DeepLink");
        return;
      }

      router.context.go(route);
    });
  }

  // Gère le tap sur notification quand l'app était terminée.
  // Les cas foreground/background sont gérés par _onNotificationTap dans main.dart.
  Future<void> _handleLaunchFromNotification() async {
    try {
      final plugin = ref.read(flutterLocalNotificationsPluginProvider);
      final details = await plugin.getNotificationAppLaunchDetails();

      if (details == null || !details.didNotificationLaunchApp) return;

      final rawPayload = details.notificationResponse?.payload;
      if (rawPayload == null || rawPayload.isEmpty) return;

      final payload = NotificationPayload.fromJsonString(rawPayload);
      Log.i(
        "App lancée depuis notification, route: ${payload.route}",
        tag: "App",
      );
      // addPostFrameCallback : GoRouter doit être monté avant de naviguer
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          AppNavigatorKey.instance.currentState?.context.go(payload.route);
        }
      });
    } catch (e, st) {
      // Le plugin de notifications peut être indisponible (plateforme non
      // supportée, permissions refusées, environnement de test) : un échec
      // ici ne doit jamais empêcher l'app de démarrer.
      Log.e(
        "Échec de la gestion du lancement depuis notification (cold launch)",
        error: e,
        stackTrace: st,
      );
    }
  }
}
