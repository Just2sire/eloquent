import "dart:async";

import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/ai/data/datasources/background_download_service.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/domain/repositories/index.dart";
import "package:eloquent/features/ai/presentation/providers/index.dart";
import "package:eloquent/features/onboarding/domain/entities/onboarding_status.dart";
import "package:eloquent/features/onboarding/presentation/providers/onboarding_providers.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/domain/repositories/index.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:eloquent/l10n/app_localizations_fr.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

final _l10n = AppLocalizationsFr();

/// Service de premier plan factice qui enregistre ce que le notifier demande.
class _FakeDownloadService implements BackgroundDownloadService {
  final List<int> percents = [];
  final List<String> events = [];
  bool started = false;
  bool stopped = false;
  String? channelName;

  @override
  Future<void> start({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    started = true;
    this.channelName = channelName;
    events.add("start");
  }

  @override
  Future<void> updateProgress({
    required String title,
    required String body,
    required int percent,
  }) async {
    percents.add(percent);
    events.add("progress");
  }

  @override
  Future<void> stop() async {
    stopped = true;
    events.add("stop");
  }
}

/// Repository de modèles qui rejoue une suite de statuts sans disque.
class _FakeModelRepository implements AiModelRepository {
  _FakeModelRepository({
    this.statuses = const [ModelDownloading(progress: 1), ModelReady()],
    this.error,
  });

  final List<AiModelStatus> statuses;
  final AppError? error;
  final List<String> prepared = [];

  @override
  Future<AiModelStatus> statusOf(AiModelConfig config) async {
    return const ModelNotDownloaded();
  }

  @override
  Stream<AiModelStatus> prepare(AiModelConfig config) async* {
    prepared.add(config.id);
    for (final status in statuses) {
      yield status;
    }

    final failure = error;
    if (failure != null) throw failure;
  }

  @override
  Future<void> deleteModel(AiModelConfig config) async {}
}

/// Repository de modèles dont la préparation ne se termine qu'à l'ouverture
/// de `gate`.
class _GatedModelRepository implements AiModelRepository {
  final Completer<void> gate = Completer<void>();
  int prepareCalls = 0;

  @override
  Future<AiModelStatus> statusOf(AiModelConfig config) async {
    return const ModelNotDownloaded();
  }

  @override
  Stream<AiModelStatus> prepare(AiModelConfig config) async* {
    prepareCalls++;
    yield const ModelDownloading(progress: 0);
    await gate.future;
    yield const ModelReady();
  }

  @override
  Future<void> deleteModel(AiModelConfig config) async {}
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository([this.stored = const AppSettings()]);

  AppSettings stored;
  final List<AppSettings> saved = [];

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async {
    stored = settings;
    saved.add(settings);
  }

  @override
  Future<void> reset() async {
    stored = const AppSettings();
  }
}

ProviderContainer _container({
  required AiModelRepository models,
  required _FakeSettingsRepository settings,
  DeviceTier tier = DeviceTier.tier2,
  _FakeDownloadService? downloads,
}) {
  return ProviderContainer.test(
    overrides: [
      aiModelRepositoryProvider.overrideWithValue(models),
      settingsRepositoryProvider.overrideWithValue(settings),
      detectedTierProvider.overrideWith((ref) => tier),
      backgroundDownloadServiceProvider.overrideWithValue(
        downloads ?? _FakeDownloadService(),
      ),
    ],
  );
}

void main() {
  group("état initial", () {
    test("démarre au repos", () {
      // Arrange
      final container = _container(
        models: _FakeModelRepository(),
        settings: _FakeSettingsRepository(),
      );

      // Act
      final status = container.read(onboardingProvider);

      // Assert
      expect(status, isA<OnboardingIdle>());
    });
  });

  group("start", () {
    test("prépare les modèles du palier détecté puis passe à Ready", () async {
      // Arrange
      final models = _FakeModelRepository();
      final settings = _FakeSettingsRepository();
      final container = _container(models: models, settings: settings);
      final states = <OnboardingStatus>[];
      container.listen(
        onboardingProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(states[1], isA<OnboardingDetectingTier>());
      expect(states.whereType<OnboardingDownloading>(), isNotEmpty);
      expect(states.last, isA<OnboardingReady>());
      expect(models.prepared, ["zipformer-fr", "qwen3-1-7b-int4"]);
    });

    test("persiste le palier détecté et clôt le premier lancement", () async {
      // Arrange
      final settings = _FakeSettingsRepository();
      final container = _container(
        models: _FakeModelRepository(),
        settings: settings,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(settings.stored.tier, DeviceTier.tier2);
      expect(settings.stored.isFirstLaunch, isFalse);
    });

    test("n'écrit pas le palier quand il est déjà enregistré", () async {
      // Arrange
      final settings = _FakeSettingsRepository(
        const AppSettings(tier: DeviceTier.tier2),
      );
      final container = _container(
        models: _FakeModelRepository(),
        settings: settings,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(settings.saved, hasLength(1));
      expect(settings.saved.single.isFirstLaunch, isFalse);
    });

    test("atteint une progression complète sur le palier entier", () async {
      // Arrange
      final container = _container(
        models: _FakeModelRepository(),
        settings: _FakeSettingsRepository(),
      );
      final downloads = <OnboardingDownloading>[];
      container.listen(onboardingProvider, (_, next) {
        if (next is OnboardingDownloading) downloads.add(next);
      });

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(downloads.last.progress, 1.0);
      expect(downloads.last.downloadedBytes, downloads.last.totalBytes);
      expect(downloads.map((status) => status.modelIndex), [1, 2]);
      expect(downloads.every((status) => status.modelCount == 2), isTrue);
    });

    test("signale l'échec d'un modèle en OnboardingFailed", () async {
      // Arrange
      final container = _container(
        models: _FakeModelRepository(
          statuses: const [ModelError(message: "empreinte invalide")],
        ),
        settings: _FakeSettingsRepository(),
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      final failed = container.read(onboardingProvider);
      expect(failed, isA<OnboardingFailed>());
      expect((failed as OnboardingFailed).message, "empreinte invalide");
    });

    test("convertit une annulation en OnboardingFailed", () async {
      // Arrange
      final container = _container(
        models: _FakeModelRepository(statuses: const [ModelNotDownloaded()]),
        settings: _FakeSettingsRepository(),
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(container.read(onboardingProvider), isA<OnboardingFailed>());
    });

    test("expose l'erreur métier du téléchargement", () async {
      // Arrange
      final container = _container(
        models: _FakeModelRepository(
          statuses: const [ModelDownloading(progress: 0.2)],
          error: const ModelDownloadError("réseau coupé"),
        ),
        settings: _FakeSettingsRepository(),
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      final failed = container.read(onboardingProvider);
      expect(failed, isA<OnboardingFailed>());
      expect((failed as OnboardingFailed).error, isA<ModelDownloadError>());
    });

    test("ignore un second démarrage pendant la préparation", () async {
      // Arrange
      final models = _GatedModelRepository();
      final container = _container(
        models: models,
        settings: _FakeSettingsRepository(),
      );
      final onboarding = container.read(onboardingProvider.notifier);

      // Act
      final first = onboarding.start(l10n: _l10n);
      await pumpEventQueue();
      final second = onboarding.start(l10n: _l10n);
      models.gate.complete();
      await Future.wait([first, second]);

      // Assert
      expect(models.prepareCalls, 2);
      expect(container.read(onboardingProvider), isA<OnboardingReady>());
    });
  });

  group("notification de téléchargement", () {
    test("ouvre puis ferme le service autour des modèles", () async {
      // Arrange
      final downloads = _FakeDownloadService();
      final container = _container(
        models: _FakeModelRepository(),
        settings: _FakeSettingsRepository(),
        downloads: downloads,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(downloads.started, isTrue);
      expect(downloads.stopped, isTrue);
      expect(downloads.channelName, _l10n.downloadChannelName);
    });

    test("met à jour la notification à chaque pourcentage", () async {
      // Arrange
      final downloads = _FakeDownloadService();
      final container = _container(
        models: _FakeModelRepository(
          statuses: const [
            ModelDownloading(progress: 0.2),
            ModelDownloading(progress: 0.5),
            ModelReady(),
          ],
        ),
        settings: _FakeSettingsRepository(),
        downloads: downloads,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      final sorted = [...downloads.percents]..sort();
      expect(downloads.percents, isNotEmpty);
      expect(downloads.percents, orderedEquals(sorted));
      expect(downloads.percents.toSet(), hasLength(downloads.percents.length));
    });

    test("n'ouvre pas le service quand tout est déjà installé", () async {
      // Arrange
      final downloads = _FakeDownloadService();
      final container = _container(
        models: _FakeModelRepository(statuses: const [ModelReady()]),
        settings: _FakeSettingsRepository(),
        downloads: downloads,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(downloads.started, isFalse);
      expect(downloads.stopped, isFalse);
    });

    test("ferme le service après un échec de téléchargement", () async {
      // Arrange
      final downloads = _FakeDownloadService();
      final container = _container(
        models: _FakeModelRepository(
          statuses: const [ModelDownloading(progress: 0.3)],
          error: const ModelDownloadError("réseau coupé"),
        ),
        settings: _FakeSettingsRepository(),
        downloads: downloads,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(downloads.started, isTrue);
      expect(downloads.stopped, isTrue);
    });

    test("ferme le service après la dernière mise à jour", () async {
      // Arrange
      final downloads = _FakeDownloadService();
      final container = _container(
        models: _FakeModelRepository(
          statuses: const [
            ModelDownloading(progress: 0.2),
            ModelDownloading(progress: 0.6),
            ModelReady(),
          ],
        ),
        settings: _FakeSettingsRepository(),
        downloads: downloads,
      );

      // Act
      await container.read(onboardingProvider.notifier).start(l10n: _l10n);

      // Assert
      expect(downloads.events.first, "start");
      expect(downloads.events.last, "stop");
    });
  });
}
