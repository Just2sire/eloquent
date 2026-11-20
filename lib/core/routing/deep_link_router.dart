import "app_routes.dart";

/// Schéma de deep-link de l'application EloquentDroid.
/// Format : `eloquent://<path>` → route GoRouter correspondante.
const String appLinkScheme = "eloquent";

// Chemins acceptés tels quels (correspondance exacte).
const Set<String> _exactAllowedPaths = {
  AppRoutes.dictation,
  AppRoutes.history,
  AppRoutes.dictionary,
  AppRoutes.settings,
  AppRoutes.settingsModels,
  AppRoutes.settingsLanguage,
  AppRoutes.settingsDictionary,
  AppRoutes.settingsCloud,
  AppRoutes.settingsAbout,
  AppRoutes.onboarding,
  AppRoutes.onboardingLanguage,
  AppRoutes.onboardingTier,
  AppRoutes.onboardingDownload,
};

// Préfixes de chemins acceptés (routes paramétrées).
const Set<String> _allowedPathPrefixes = {
  "/history/", // /history/:id
  "/settings/", // sous-pages paramètres
  "/onboarding/", // étapes onboarding
};

/// Convertit un lien `eloquent://…` en route interne, ou `null` s'il est inconnu.
///
/// Seules les routes connues sont transmises à GoRouter.
String? resolveDeepLinkRoute(Uri uri) {
  if (uri.scheme != appLinkScheme) return null;

  final path = _pathFor(uri);
  if (path == null) return null;

  if (!_isAllowedPath(path)) return null;

  return path;
}

/// Reconstruit le chemin interne depuis l'URI du deep-link.
String? _pathFor(Uri uri) {
  final segments = <String>[
    if (uri.host.isNotEmpty) uri.host,
    ...uri.pathSegments,
  ];
  if (segments.isEmpty) return null;

  return '/${segments.join("/")}';
}

/// Vrai si le chemin correspond à une route applicative connue.
bool _isAllowedPath(String path) {
  if (_exactAllowedPaths.contains(path)) return true;
  return _allowedPathPrefixes.any(path.startsWith);
}
