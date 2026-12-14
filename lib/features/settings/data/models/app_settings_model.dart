import "../../../ai/domain/enums/index.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../domain/entities/index.dart";

/// Représentation persistée des réglages, sérialisée en JSON.
class AppSettingsModel {
  const AppSettingsModel({
    required this.tier,
    required this.asrLanguage,
    required this.modelStrategy,
    required this.autoClean,
    required this.inactivityUnloadMinutes,
    required this.cloudModeEnabled,
    required this.isFirstLaunch,
    required this.dictationProfile,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = AppSettings();

    return AppSettingsModel(
      tier: _enumByName(DeviceTier.values, json["tier"]) ?? defaults.tier,
      asrLanguage:
          _enumByName(DictationLanguage.values, json["asrLanguage"]) ??
          defaults.asrLanguage,
      modelStrategy:
          _enumByName(ModelStrategy.values, json["modelStrategy"]) ??
          defaults.modelStrategy,
      autoClean: _boolOr(json["autoClean"], fallback: defaults.autoClean),
      inactivityUnloadMinutes: _intOr(
        json["inactivityUnloadMinutes"],
        fallback: defaults.inactivityUnloadMinutes,
      ),
      cloudModeEnabled: _boolOr(
        json["cloudModeEnabled"],
        fallback: defaults.cloudModeEnabled,
      ),
      isFirstLaunch: _boolOr(
        json["isFirstLaunch"],
        fallback: defaults.isFirstLaunch,
      ),
      dictationProfile:
          _enumByName(DictationProfile.values, json["dictationProfile"]) ??
          defaults.dictationProfile,
    );
  }

  final DeviceTier tier;
  final DictationLanguage asrLanguage;
  final ModelStrategy modelStrategy;
  final bool autoClean;
  final int inactivityUnloadMinutes;
  final bool cloudModeEnabled;
  final bool isFirstLaunch;
  final DictationProfile dictationProfile;

  /// La clé API Gemini est volontairement absente : elle relèvera du coffre
  /// chiffré quand le mode cloud sera implémenté (Phase 2).
  Map<String, dynamic> toJson() {
    return {
      "tier": tier.name,
      "asrLanguage": asrLanguage.name,
      "modelStrategy": modelStrategy.name,
      "autoClean": autoClean,
      "inactivityUnloadMinutes": inactivityUnloadMinutes,
      "cloudModeEnabled": cloudModeEnabled,
      "isFirstLaunch": isFirstLaunch,
      "dictationProfile": dictationProfile.name,
    };
  }
}

/// Conversion du modèle persisté vers l'entité domaine.
extension AppSettingsModelMapper on AppSettingsModel {
  AppSettings toEntity() {
    return AppSettings(
      tier: tier,
      asrLanguage: asrLanguage,
      modelStrategy: modelStrategy,
      autoClean: autoClean,
      inactivityUnloadMinutes: inactivityUnloadMinutes,
      cloudModeEnabled: cloudModeEnabled,
      isFirstLaunch: isFirstLaunch,
      dictationProfile: dictationProfile,
    );
  }
}

/// Conversion de l'entité domaine vers le modèle persisté.
extension AppSettingsEntityMapper on AppSettings {
  AppSettingsModel toModel() {
    return AppSettingsModel(
      tier: tier,
      asrLanguage: asrLanguage,
      modelStrategy: modelStrategy,
      autoClean: autoClean,
      inactivityUnloadMinutes: inactivityUnloadMinutes,
      cloudModeEnabled: cloudModeEnabled,
      isFirstLaunch: isFirstLaunch,
      dictationProfile: dictationProfile,
    );
  }
}

T? _enumByName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }

  return null;
}

bool _boolOr(Object? value, {required bool fallback}) {
  return value is bool ? value : fallback;
}

int _intOr(Object? value, {required int fallback}) {
  return value is int ? value : fallback;
}
