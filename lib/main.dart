import "dart:io";

import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_timezone/flutter_timezone.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:timezone/data/latest_all.dart" as tz;
import "package:timezone/timezone.dart" as tz;

import "app.dart";
import "core/configs/index.dart";
import "core/routing/app_navigator_key.dart";
import "features/ai/presentation/providers/index.dart";
import "shared/data/services/notification_service.dart";
import "shared/data/sources/isar_database.dart";
import "shared/presentation/providers/isar_provider.dart";
import "shared/presentation/providers/notification_provider.dart";
import "shared/presentation/providers/storage_providers.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de la configuration globale. L'environnement est déduit du
  // mode de compilation pour que chaque build travaille sur ses propres
  // données, locales et distantes.
  AppConfig.initialize(environment: Env.fromBuildMode);

  // Configure Logger
  AppLogger.configure(
    enabled: Env.enableLogging,
    showTimestamp: true,
    showEmoji: true,
    minLevel: Env.isDevelopment ? LogLevel.debug : LogLevel.warning,
    appName: Env.appName,
  );

  Log.i("Starting application in ${AppConfig.instance.appName} mode...");

  // SharedPreferences doit être initialisé avant runApp
  final prefs = await SharedPreferences.getInstance();
  Log.i("SharedPreferences initialisé");

  // Isar doit être ouvert avant runApp : les repositories y accèdent de façon
  // synchrone via le provider surchargé ci-dessous.
  final isar = await openIsarDatabase();
  Log.i("Isar initialisé");

  // Les modèles vivent dans le dossier de support privé : ils survivent aux
  // mises à jour et disparaissent à la désinstallation. Le POC utilisait le
  // stockage externe pour pousser les fichiers par ADB, ce qui n'a pas sa
  // place dans l'app distribuée.
  final modelsRoot = Directory(
    "${(await getApplicationSupportDirectory()).path}/models",
  );
  await modelsRoot.create(recursive: true);
  Log.i("Racine des modèles : ${modelsRoot.path}");

  // Timezone — requis pour zonedSchedule (notifications planifiées)
  tz.initializeTimeZones();
  final timezoneInfo = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
  Log.d("Timezone local: ${timezoneInfo.identifier}");

  // Notifications
  final notificationPlugin = await NotificationService.createAndInit(
    onTap: _onNotificationTap,
  );
  Log.i("NotificationService initialisé");

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        isarProvider.overrideWithValue(isar),
        modelsRootProvider.overrideWithValue(modelsRoot),
        flutterLocalNotificationsPluginProvider.overrideWithValue(
          notificationPlugin,
        ),
      ],
      child: const App(),
    ),
  );
}

// Tap depuis premier plan ou arrière-plan (app vivante)
void _onNotificationTap(NotificationResponse response) {
  final rawPayload = response.payload;
  if (rawPayload == null || rawPayload.isEmpty) return;

  try {
    final payload = NotificationPayload.fromJsonString(rawPayload);
    Log.i("Notification tappée, route: ${payload.route}");
    AppNavigatorKey.instance.currentState?.context.go(payload.route);
  } catch (e, st) {
    Log.e("Échec parsing payload notification", error: e, stackTrace: st);
  }
}
