import "package:flutter/foundation.dart";

/// Environnement d'exécution de l'application.
enum Environment {
  /// Développement local : logs verbeux, stockage isolé.
  development,

  /// Préversion distribuée : stockage isolé, clés de production.
  staging,

  /// Production : logs réduits au minimum.
  production,
}

/// Configuration transverse dépendant de l'environnement d'exécution.
class Env {
  Env._();

  /// Environnement courant, fixé au démarrage par `AppConfig.initialize`.
  static Environment current = Environment.development;

  /// Environnement déduit du mode de compilation.
  ///
  /// Un build `debug` travaille sur les données de développement, un build
  /// `profile` sur celles de préversion, un build `release` sur celles de
  /// production. Aucun réglage manuel n'est nécessaire.
  static Environment get fromBuildMode {
    if (kReleaseMode) return Environment.production;
    if (kProfileMode) return Environment.staging;

    return Environment.development;
  }

  /// Vrai en développement local.
  static bool get isDevelopment => current == Environment.development;

  /// Vrai en préversion.
  static bool get isStaging => current == Environment.staging;

  /// Vrai en production.
  static bool get isProduction => current == Environment.production;

  /// Vrai si les logs détaillés doivent être émis.
  static bool get enableLogging => !isProduction;

  /// Nom affiché de l'application, suffixé hors production.
  static String get appName {
    switch (current) {
      case Environment.development:
        return "Eloquent (Dev)";
      case Environment.staging:
        return "Eloquent (Beta)";
      case Environment.production:
        return "Eloquent";
    }
  }

  /// Délai maximum d'un appel API standard.
  static Duration get apiTimeout => const Duration(seconds: 15);

  /// Délai maximum d'une génération IA : le modèle peut réfléchir longtemps.
  static Duration get aiReceiveTimeout => const Duration(seconds: 120);

  /// Préfixe commun isolant les données locales de chaque environnement.
  ///
  /// Les valeurs de développement et de préversion ne doivent jamais se
  /// retrouver dans les données de production sur le même appareil.
  static String get _dataPrefix {
    switch (current) {
      case Environment.development:
        return "dev_";
      case Environment.staging:
        return "staging_";
      case Environment.production:
        return "";
    }
  }

  /// Préfixe isolant le stockage local de chaque environnement.
  ///
  /// Les builds de développement et de préversion ne partagent ainsi aucune
  /// donnée avec le build de production installé sur le même appareil.
  static String get storagePrefix => _dataPrefix;

  /// Clé de stockage local isolée pour l'environnement courant.
  static String scopedKey(String key) => "$_dataPrefix$key";
}
