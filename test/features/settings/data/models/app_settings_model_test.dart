import "dart:convert";

import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/settings/data/models/index.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("AppSettingsModel", () {
    test("un aller-retour JSON conserve tous les réglages persistés", () {
      // Arrange
      const settings = AppSettings(
        tier: DeviceTier.tier2,
        asrLanguage: DictationLanguage.en,
        modelStrategy: ModelStrategy.single,
        autoClean: false,
        inactivityUnloadMinutes: 12,
        cloudModeEnabled: true,
        isFirstLaunch: false,
      );

      // Act
      final encoded = jsonEncode(settings.toModel().toJson());
      final restored = AppSettingsModel.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      ).toEntity();

      // Assert
      expect(restored.tier, DeviceTier.tier2);
      expect(restored.asrLanguage, DictationLanguage.en);
      expect(restored.modelStrategy, ModelStrategy.single);
      expect(restored.autoClean, isFalse);
      expect(restored.inactivityUnloadMinutes, 12);
      expect(restored.cloudModeEnabled, isTrue);
      expect(restored.isFirstLaunch, isFalse);
    });

    test("un JSON vide retombe sur les valeurs par défaut", () {
      // Act
      final settings = AppSettingsModel.fromJson(const {}).toEntity();

      // Assert
      expect(settings.tier, DeviceTier.tier1);
      expect(settings.asrLanguage, DictationLanguage.fr);
      expect(settings.modelStrategy, ModelStrategy.dual);
      expect(settings.autoClean, isTrue);
      expect(settings.inactivityUnloadMinutes, 5);
      expect(settings.cloudModeEnabled, isFalse);
      expect(settings.isFirstLaunch, isTrue);
    });

    test("des valeurs inconnues retombent sur les valeurs par défaut", () {
      // Arrange
      final json = <String, dynamic>{
        "tier": "tier9",
        "asrLanguage": "de",
        "autoClean": "yes",
        "inactivityUnloadMinutes": 3.5,
        "cloudModeEnabled": 1,
        "isFirstLaunch": null,
      };

      // Act
      final settings = AppSettingsModel.fromJson(json).toEntity();

      // Assert
      expect(settings.tier, DeviceTier.tier1);
      expect(settings.asrLanguage, DictationLanguage.fr);
      expect(settings.autoClean, isTrue);
      expect(settings.inactivityUnloadMinutes, 5);
      expect(settings.cloudModeEnabled, isFalse);
      expect(settings.isFirstLaunch, isTrue);
    });

    test("la clé API Gemini n'est jamais sérialisée", () {
      // Arrange
      const settings = AppSettings(geminiApiKey: "secret");

      // Act
      final json = settings.toModel().toJson();

      // Assert
      expect(json.containsKey("geminiApiKey"), isFalse);
    });
  });
}
