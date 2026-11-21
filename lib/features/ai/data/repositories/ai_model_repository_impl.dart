import "dart:async";

import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";
import "../datasources/index.dart";

/// Orchestre le stockage local et le téléchargement pour exposer l'état d'un
/// modèle à l'interface.
class AiModelRepositoryImpl implements AiModelRepository {
  AiModelRepositoryImpl(this._modelManager, this._downloader);

  final ModelManagerDataSource _modelManager;
  final ModelDownloader _downloader;

  /// Préparations en cours, une par modèle : deux écrans qui demandent le même
  /// modèle au même moment ne doivent pas télécharger deux fois 977 Mo.
  final Map<String, Future<void>> _pending = {};

  /// Ne recalcule pas les empreintes : hacher un bundle de 977 Mo à chaque
  /// affichage serait prohibitif. La vérification a lieu à l'installation.
  @override
  Future<AiModelStatus> statusOf(AiModelConfig config) async {
    final isDownloaded = await _modelManager.isDownloaded(config);
    if (isDownloaded) return const ModelReady();
    return const ModelNotDownloaded();
  }

  @override
  Stream<AiModelStatus> prepare(AiModelConfig config) {
    final statuses = StreamController<AiModelStatus>();
    final previous = _pending[config.id] ?? Future<void>.value();
    final run = previous.then((_) => _prepare(config, statuses));
    _pending[config.id] = run;

    unawaited(
      run.whenComplete(() {
        if (identical(_pending[config.id], run)) {
          _pending.remove(config.id);
        }
      }),
    );

    return statuses.stream;
  }

  @override
  Future<void> deleteModel(AiModelConfig config) async {
    await _downloader.cancelDownload(config.id);
    await _modelManager.deleteModel(config);
  }

  Future<void> _prepare(
    AiModelConfig config,
    StreamController<AiModelStatus> statuses,
  ) async {
    try {
      await _downloadIfNeeded(config, statuses);
    } on ModelDownloadCancelledError {
      _emit(statuses, const ModelNotDownloaded());
    } on AppError catch (error) {
      _emit(statuses, ModelError(message: error.message));
    } catch (error) {
      _emit(statuses, ModelError(message: error.toString()));
    } finally {
      await statuses.close();
    }
  }

  Future<void> _downloadIfNeeded(
    AiModelConfig config,
    StreamController<AiModelStatus> statuses,
  ) async {
    if (await _modelManager.isDownloaded(config)) {
      _emit(statuses, const ModelReady());
      return;
    }

    _emit(statuses, const ModelDownloading(progress: 0));
    await _downloader.download(
      config,
      onProgress: (progress, _, _) {
        _emit(statuses, ModelDownloading(progress: progress));
      },
    );

    final isValid = await _modelManager.verifyChecksum(config);
    if (!isValid) {
      _emit(statuses, const ModelError(message: "Checksum mismatch"));
      return;
    }

    _emit(statuses, const ModelReady());
  }

  void _emit(StreamController<AiModelStatus> statuses, AiModelStatus status) {
    if (statuses.isClosed) return;
    statuses.add(status);
  }
}
