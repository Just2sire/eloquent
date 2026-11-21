/// Clés persistées dans les préférences partagées.
///
/// Chaque clé est préfixée par l'environnement (`Env.storagePrefix`), donc les
/// builds de développement, de préversion et de production ne partagent aucune
/// donnée sur le même appareil.
enum StorageKey {
  /// Mode de thème choisi (clair, sombre, système).
  themeMode,

  /// Langue de l'interface (`fr` ou `en`).
  locale,

  /// Vrai une fois l'accueil terminé — ne plus le proposer.
  onboardingCompleted,

  /// Réglages de l'application, sérialisés en JSON.
  appSettingsJson,

  /// Octets déjà téléchargés du modèle IA local.
  aiModelDownloadedBytes,

  /// Vrai si l'utilisateur a activé les notifications.
  notificationsEnabled,

  /// Vrai si la permission de notification a déjà été demandée.
  notificationsPermissionAsked,
}
