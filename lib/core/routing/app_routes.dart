/// Identifiants de routes de l'application EloquentDroid.
/// Structure calquée sur le Cahier des Charges MVP 
/// (section 9 — Pages principales).
class AppRoutes {
  AppRoutes._();

  // ── 1. Racine ──────────────────────────────────────────────────────────────
  static const String root = "/";

  // ── 2. Onboarding (1er lancement) ─────────────────────────────────────────
  // Explication offline-first → choix de langue → détection 
  //tier → téléchargement
  static const String onboarding = "/onboarding";
  static const String onboardingLanguage = "/onboarding/language";
  static const String onboardingTier = "/onboarding/tier";
  static const String onboardingDownload = "/onboarding/download";

  // ── 3. Accueil / Dictée (page principale) ─────────────────────────────────
  static const String dictation = "/dictation";

  // ── 4. Historique ─────────────────────────────────────────────────────────
  static const String history = "/history";
  static const String historyDetail = "/history/:id";
  static String historyDetailPath(String id) => "/history/$id";

  // ── 5. Dictionnaire personnalisé ───────────────────────────────────────────
  static const String dictionary = "/dictionary";

  // ── 6. Paramètres ─────────────────────────────────────────────────────────
  static const String settings = "/settings";

  // Sous-pages Paramètres
  static const String settingsModels = "/settings/models";
  static const String settingsLanguage = "/settings/language";
  static const String settingsDictionary = "/settings/dictionary";
  static const String settingsCloud = "/settings/cloud";
  static const String settingsAbout = "/settings/about";
}
