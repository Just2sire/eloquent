import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/settings/data/datasources/index.dart";
import "package:eloquent/features/settings/data/repositories/settings_repository_impl.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("SettingsRepositoryImpl", () {
    test("renvoie les réglages par défaut quand rien n'est stocké", () async {
      // Arrange
      final local = _FakeSettingsLocalDataSource();
      final repository = SettingsRepositoryImpl(local);

      // Act
      final settings = await repository.load();

      // Assert
      expect(settings.asrLanguage, DictationLanguage.fr);
      expect(settings.autoClean, isTrue);
      expect(settings.isFirstLaunch, isTrue);
    });

    test("relit les réglages persistés", () async {
      // Arrange
      final local = _FakeSettingsLocalDataSource(
        payload: const {
          "tier": "tier3",
          "asrLanguage": "en",
          "autoClean": false,
          "inactivityUnloadMinutes": 20,
          "cloudModeEnabled": true,
          "isFirstLaunch": false,
        },
      );
      final repository = SettingsRepositoryImpl(local);

      // Act
      final settings = await repository.load();

      // Assert
      expect(settings.tier, DeviceTier.tier3);
      expect(settings.asrLanguage, DictationLanguage.en);
      expect(settings.autoClean, isFalse);
      expect(settings.inactivityUnloadMinutes, 20);
      expect(settings.cloudModeEnabled, isTrue);
      expect(settings.isFirstLaunch, isFalse);
    });

    test("écrit les réglages sous forme de JSON", () async {
      // Arrange
      final local = _FakeSettingsLocalDataSource();
      final repository = SettingsRepositoryImpl(local);
      const settings = AppSettings(
        tier: DeviceTier.tier2,
        asrLanguage: DictationLanguage.en,
      );

      // Act
      await repository.save(settings);

      // Assert
      expect(local.payload?["tier"], "tier2");
      expect(local.payload?["asrLanguage"], "en");
      expect(local.writeCalls, 1);
    });

    test("efface les réglages persistés lors d'un reset", () async {
      // Arrange
      final local = _FakeSettingsLocalDataSource(
        payload: const {"asrLanguage": "en"},
      );
      final repository = SettingsRepositoryImpl(local);

      // Act
      await repository.reset();

      // Assert
      expect(local.payload, isNull);
      expect(local.clearCalls, 1);
    });
  });
}

class _FakeSettingsLocalDataSource implements SettingsLocalDataSource {
  _FakeSettingsLocalDataSource({this.payload});

  Map<String, dynamic>? payload;
  int writeCalls = 0;
  int clearCalls = 0;

  @override
  Future<Map<String, dynamic>?> read() async => payload;

  @override
  Future<void> write(Map<String, dynamic> values) async {
    payload = values;
    writeCalls++;
  }

  @override
  Future<void> clear() async {
    payload = null;
    clearCalls++;
  }
}
