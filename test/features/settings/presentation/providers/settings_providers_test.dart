import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/domain/repositories/index.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("settingsProvider", () {
    test("expose les réglages chargés depuis le repository", () async {
      // Arrange
      final repository = _FakeSettingsRepository(
        stored: const AppSettings(asrLanguage: DictationLanguage.en),
      );
      final container = ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      // Act
      final settings = await container.read(settingsProvider.future);

      // Assert
      expect(settings.asrLanguage, DictationLanguage.en);
    });

    test("changer la langue persiste et met à jour l'état", () async {
      // Arrange
      final repository = _FakeSettingsRepository();
      final container = ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      await container.read(settingsProvider.future);

      // Act
      await container
          .read(settingsProvider.notifier)
          .setAsrLanguage(DictationLanguage.en);

      // Assert
      expect(repository.stored.asrLanguage, DictationLanguage.en);
      expect(
        container.read(currentSettingsProvider).asrLanguage,
        DictationLanguage.en,
      );
    });

    test("un échec d'écriture place le provider en erreur", () async {
      // Arrange
      final repository = _FakeSettingsRepository(failOnSave: true);
      final container = ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      await container.read(settingsProvider.future);

      // Act
      await container.read(settingsProvider.notifier).setAutoClean(false);

      // Assert
      expect(container.read(settingsProvider), isA<AsyncError<AppSettings>>());
    });
  });
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository({
    this.stored = const AppSettings(),
    this.failOnSave = false,
  });

  AppSettings stored;
  final bool failOnSave;

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async {
    if (failOnSave) {
      throw const SettingsPersistenceError("write failed");
    }

    stored = settings;
  }

  @override
  Future<void> reset() async {
    stored = const AppSettings();
  }
}
