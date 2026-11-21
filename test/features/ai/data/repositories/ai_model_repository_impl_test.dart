import "dart:async";

import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/data/repositories/index.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

AiModelConfig _config() {
  return const AiModelConfig(
    id: "modele-de-test",
    name: "Modèle de test",
    type: AiModelType.llm,
    minTier: DeviceTier.tier1,
    files: [
      AiModelFile(
        name: "modele.litertlm",
        url: "https://example.test/modele.litertlm",
        sizeBytes: 3,
        sha256: "abc",
      ),
    ],
  );
}

class _FakeManager implements ModelManagerDataSource {
  _FakeManager({this.downloaded = false, this.checksumValid = true});

  bool downloaded;
  bool checksumValid;
  int deleteCalls = 0;

  @override
  String getModelPath(AiModelConfig config) => "/models/${config.id}";

  @override
  Future<bool> isDownloaded(AiModelConfig config) async => downloaded;

  @override
  Future<bool> verifyChecksum(AiModelConfig config) async => checksumValid;

  @override
  Future<void> deleteModel(AiModelConfig config) async {
    deleteCalls++;
    downloaded = false;
  }

  @override
  Future<int> getAvailableStorageMb() async => 0;
}

class _FakeDownloader implements ModelDownloader {
  _FakeDownloader({this.error});

  final AppError? error;
  final List<double> progress = const [0.5, 1.0];
  int downloadCalls = 0;
  int cancelCalls = 0;

  @override
  Future<void> download(
    AiModelConfig config, {
    ProgressCallback? onProgress,
  }) async {
    downloadCalls++;
    for (final value in progress) {
      onProgress?.call(value, 0, 100);
    }

    final failure = error;
    if (failure != null) throw failure;
  }

  @override
  Future<void> cancelDownload(String modelId) async {
    cancelCalls++;
  }
}

/// Téléchargement qui ne se termine qu'à l'ouverture de `gate`.
class _GatedDownloader implements ModelDownloader {
  _GatedDownloader(this._gate, this._onCompleted);

  final Completer<void> _gate;
  final void Function() _onCompleted;
  int downloadCalls = 0;

  @override
  Future<void> download(
    AiModelConfig config, {
    ProgressCallback? onProgress,
  }) async {
    downloadCalls++;
    await _gate.future;
    _onCompleted();
  }

  @override
  Future<void> cancelDownload(String modelId) async {}
}

void main() {
  group("statusOf", () {
    test("signale un modèle absent", () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(),
        _FakeDownloader(),
      );

      // Act
      final status = await repository.statusOf(_config());

      // Assert
      expect(status, isA<ModelNotDownloaded>());
    });

    test("signale un modèle installé", () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(downloaded: true),
        _FakeDownloader(),
      );

      // Act
      final status = await repository.statusOf(_config());

      // Assert
      expect(status, isA<ModelReady>());
    });
  });

  group("prepare", () {
    test("émet ModelReady sans télécharger un modèle installé", () async {
      // Arrange
      final downloader = _FakeDownloader();
      final repository = AiModelRepositoryImpl(
        _FakeManager(downloaded: true),
        downloader,
      );

      // Act
      final statuses = await repository.prepare(_config()).toList();

      // Assert
      expect(statuses.single, isA<ModelReady>());
      expect(downloader.downloadCalls, 0);
    });

    test("émet la progression puis ModelReady après un téléchargement valide",
        () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(),
        _FakeDownloader(),
      );

      // Act
      final statuses = await repository.prepare(_config()).toList();

      // Assert
      expect(
        statuses.whereType<ModelDownloading>().map((status) => status.progress),
        [0, 0.5, 1.0],
      );
      expect(statuses.last, isA<ModelReady>());
    });

    test("signale une empreinte invalide après le téléchargement", () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(checksumValid: false),
        _FakeDownloader(),
      );

      // Act
      final statuses = await repository.prepare(_config()).toList();

      // Assert
      final error = statuses.whereType<ModelError>().single;
      expect(error.message, "Checksum mismatch");
    });

    test("convertit un échec de téléchargement en ModelError", () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(),
        _FakeDownloader(error: const ModelDownloadError("boom")),
      );

      // Act
      final statuses = await repository.prepare(_config()).toList();

      // Assert
      final error = statuses.whereType<ModelError>().single;
      expect(error.message, "boom");
    });

    test("revient à ModelNotDownloaded après une annulation", () async {
      // Arrange
      final repository = AiModelRepositoryImpl(
        _FakeManager(),
        _FakeDownloader(error: const ModelDownloadCancelledError()),
      );

      // Act
      final statuses = await repository.prepare(_config()).toList();

      // Assert
      expect(statuses.last, isA<ModelNotDownloaded>());
    });

    test("ne télécharge qu'une fois pour deux préparations simultanées",
        () async {
      // Arrange
      final manager = _FakeManager();
      final gate = Completer<void>();
      final downloader = _GatedDownloader(
        gate,
        () => manager.downloaded = true,
      );
      final repository = AiModelRepositoryImpl(manager, downloader);

      // Act
      final first = repository.prepare(_config()).toList();
      final second = repository.prepare(_config()).toList();
      gate.complete();
      await Future.wait([first, second]);

      // Assert
      expect(downloader.downloadCalls, 1);
    });
  });

  group("deleteModel", () {
    test("supprime le modèle installé", () async {
      // Arrange
      final manager = _FakeManager(downloaded: true);
      final repository = AiModelRepositoryImpl(manager, _FakeDownloader());

      // Act
      await repository.deleteModel(_config());

      // Assert
      expect(manager.deleteCalls, 1);
    });

    test("annule un téléchargement en cours avant de supprimer", () async {
      // Arrange
      final downloader = _FakeDownloader();
      final repository = AiModelRepositoryImpl(_FakeManager(), downloader);

      // Act
      await repository.deleteModel(_config());

      // Assert
      expect(downloader.cancelCalls, 1);
    });
  });
}
