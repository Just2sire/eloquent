/// Clés persistées dans le stockage local.
///
/// Chaque clé déclare si elle est sensible : une clé sensible est chiffrée
/// par `flutter_secure_storage`, les autres sont stockées en clair dans les
/// préférences partagées. Les deux stockages sont isolés par environnement
/// (`Env.storagePrefix`).
enum StorageKey {
  // ── Sensible → flutter_secure_storage ───────────
  /// Jeton d'accès à l'API (Supabase Auth).
  accessToken(secure: true),

  /// Jeton de renouvellement de la session.
  refreshToken(secure: true),

  // ── Non sensible → shared_preferences ───────────
  /// Mode de thème choisi (clair, sombre, système).
  themeMode(secure: false),

  /// Langue de l'interface (`fr` ou `en`).
  locale(secure: false),

  /// Vrai une fois l'accueil terminé — ne plus le proposer.
  onboardingCompleted(secure: false),

  /// Réglages de l'application, sérialisés en JSON.
  appSettingsJson(secure: false),

  /// Profil de l'élève, sérialisé en JSON.
  userProfileJson(secure: false),

  /// Préférences de l'élève, sérialisées en JSON.
  userPreferencesJson(secure: false),

  /// Progression par matière du dernier élève connecté, sérialisée en JSON.
  progressJson(secure: false),

  /// Date de la dernière synchronisation cloud.
  lastSyncDate(secure: false),

  /// File des éléments à synchroniser, sérialisée en JSON.
  syncManifestJson(secure: false),

  /// Octets déjà téléchargés du modèle IA local.
  aiModelDownloadedBytes(secure: false),

  // ── Notifications ────────────────────────────────
  /// Vrai si l'élève a activé les notifications.
  notificationsEnabled(secure: false),

  /// Vrai si la permission de notification a déjà été demandée.
  notificationsPermissionAsked(secure: false);

  const StorageKey({required this.secure});

  /// Vrai si la clé doit être stockée dans le coffre chiffré.
  final bool secure;
}
