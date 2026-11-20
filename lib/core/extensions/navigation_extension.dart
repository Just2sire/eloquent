import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../routing/app_routes.dart";

/// Extensions de navigation pour EloquentDroid —
/// enveloppent GoRouter avec les destinations métier de l'application.
extension NavigationExtensions on BuildContext {
  // ─── Racine ───────────────────────────────────────────

  void goRoot() => go(AppRoutes.root);

  // ─── Onboarding (1er lancement) ──────────────────────

  void goOnboarding() => go(AppRoutes.onboarding);
  void goOnboardingLanguage() => go(AppRoutes.onboardingLanguage);
  void goOnboardingTier() => go(AppRoutes.onboardingTier);
  void goOnboardingDownload() => go(AppRoutes.onboardingDownload);

  // ─── AppShell (4 onglets principaux) ─────────────────
  // Dictée · Historique · Dictionnaire · Paramètres

  void goDictation() => go(AppRoutes.dictation);

  void goHistory() => go(AppRoutes.history);

  void goDictionary() => go(AppRoutes.dictionary);

  void goSettings() => go(AppRoutes.settings);

  // ─── Historique — détail session ─────────────────────

  void goHistoryDetail(String id) => go(AppRoutes.historyDetailPath(id));
  void pushHistoryDetail(String id) => push(AppRoutes.historyDetailPath(id));

  // ─── Paramètres — sous-pages ─────────────────────────

  void pushSettingsModels() => push(AppRoutes.settingsModels);
  void pushSettingsLanguage() => push(AppRoutes.settingsLanguage);
  void pushSettingsDictionary() => push(AppRoutes.settingsDictionary);
  void pushSettingsCloud() => push(AppRoutes.settingsCloud);
  void pushSettingsAbout() => push(AppRoutes.settingsAbout);

  // ─── Navigation retour ───────────────────────────────

  void popScreen<T extends Object?>([T? result]) {
    if (canPop()) pop<T>(result);
  }
}
