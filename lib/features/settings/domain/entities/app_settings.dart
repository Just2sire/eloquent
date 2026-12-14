import "../../../ai/domain/enums/index.dart";
import "../../../dictation/domain/enums/index.dart";

/// Réglages persistants de l'application.
class AppSettings {
  const AppSettings({
    this.tier = DeviceTier.tier1,
    this.asrLanguage = DictationLanguage.fr,
    this.modelStrategy = ModelStrategy.dual,
    this.autoClean = true,
    this.inactivityUnloadMinutes = 5,
    this.cloudModeEnabled = false,
    this.geminiApiKey,
    this.isFirstLaunch = true,
    this.dictationProfile = DictationProfile.quickNote,
  });

  final DeviceTier tier;
  final DictationLanguage asrLanguage;

  /// Stratégie de modèles : un modèle polyvalent (`single`) ou deux dédiés
  /// (`dual`, défaut).
  final ModelStrategy modelStrategy;

  final bool autoClean;
  final int inactivityUnloadMinutes;
  final bool cloudModeEnabled;

  /// Clé API du mode cloud (Phase 2), jamais écrite en clair sur le disque.
  final String? geminiApiKey;

  final bool isFirstLaunch;

  /// Profil de dictée : adapte le prompt de nettoyage au contexte.
  final DictationProfile dictationProfile;

  AppSettings copyWith({
    DeviceTier? tier,
    DictationLanguage? asrLanguage,
    ModelStrategy? modelStrategy,
    bool? autoClean,
    int? inactivityUnloadMinutes,
    bool? cloudModeEnabled,
    String? geminiApiKey,
    bool? isFirstLaunch,
    DictationProfile? dictationProfile,
  }) {
    return AppSettings(
      tier: tier ?? this.tier,
      asrLanguage: asrLanguage ?? this.asrLanguage,
      modelStrategy: modelStrategy ?? this.modelStrategy,
      autoClean: autoClean ?? this.autoClean,
      inactivityUnloadMinutes:
          inactivityUnloadMinutes ?? this.inactivityUnloadMinutes,
      cloudModeEnabled: cloudModeEnabled ?? this.cloudModeEnabled,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      dictationProfile: dictationProfile ?? this.dictationProfile,
    );
  }
}
