import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/constants/model_catalog.dart";
import "../../../../core/errors/app_error.dart";
import "../../../ai/domain/entities/index.dart";
import "../../../ai/presentation/providers/index.dart";
import "../../../settings/presentation/providers/settings_providers.dart";
import "../../domain/entities/onboarding_status.dart";

part "onboarding_providers.g.dart";

/// Prépare les modèles du palier détecté au premier lancement.
///
/// Le palier est relu à chaque démarrage : un appareil ne change pas de RAM,
/// mais la détection reste la source de vérité plutôt qu'une valeur figée en
/// base au moment de l'installation.
@Riverpod(keepAlive: true)
class Onboarding extends _$Onboarding {
  @override
  OnboardingStatus build() => const OnboardingIdle();

  /// Détecte le palier, enregistre les réglages, puis prépare chaque modèle.
  ///
  /// Ne fait rien si une préparation est déjà en cours : un double tap sur
  /// « Continuer » ne doit pas lancer deux téléchargements de 977 Mo.
  Future<void> start() async {
    if (state is OnboardingDownloading || state is OnboardingDetectingTier) {
      return;
    }

    state = const OnboardingDetectingTier();

    try {
      final tier = await ref.read(detectedTierProvider.future);
      Log.i("Onboarding : palier détecté $tier");

      // Le palier est persisté avant le téléchargement pour que l'écran de
      // réglages affiche la bonne valeur même si l'utilisateur quitte en cours
      // de route.
      final settings = await ref.read(settingsProvider.future);
      if (settings.tier != tier) {
        await ref.read(settingsProvider.notifier).setTier(tier);
      }

      // Les modèles téléchargés dépendent de la stratégie choisie : les deux
      // modèles dédiés (`dual`) ou le seul modèle polyvalent (`single`).
      await _prepareModels(modelsForStrategy(tier, settings.modelStrategy));
      await ref.read(settingsProvider.notifier).completeFirstLaunch();

      if (!ref.mounted) return;
      state = const OnboardingReady();
    } on AppError catch (error, stackTrace) {
      Log.e("Onboarding interrompu", error: error, stackTrace: stackTrace);
      _fail(error.message, error);
    } catch (error, stackTrace) {
      Log.e("Onboarding interrompu", error: error, stackTrace: stackTrace);
      _fail(error.toString());
    }
  }

  Future<void> _prepareModels(List<AiModelConfig> models) async {
    final repository = ref.read(aiModelRepositoryProvider);
    final totalBytes = models.fold<int>(
      0,
      (total, model) => total + model.sizeBytes,
    );
    var completedBytes = 0;

    for (var index = 0; index < models.length; index++) {
      final model = models[index];

      await for (final status in repository.prepare(model)) {
        switch (status) {
          case ModelDownloading(:final progress):
            _reportProgress(
              models: models,
              index: index,
              model: model,
              progress: progress,
              completedBytes: completedBytes,
              totalBytes: totalBytes,
            );
          case ModelError(:final message):
            throw ModelDownloadError(message);
          case ModelNotDownloaded():
            // Le repository revient à cet état quand l'utilisateur annule.
            throw const ModelDownloadCancelledError();
          case ModelReady():
          case ModelLoaded():
            break;
        }
      }

      completedBytes += model.sizeBytes;
    }
  }

  void _reportProgress({
    required List<AiModelConfig> models,
    required int index,
    required AiModelConfig model,
    required double progress,
    required int completedBytes,
    required int totalBytes,
  }) {
    if (!ref.mounted) return;

    final downloadedBytes =
        completedBytes + (model.sizeBytes * progress).round();
    final fraction = totalBytes == 0 ? 0.0 : downloadedBytes / totalBytes;

    state = OnboardingDownloading(
      modelName: model.name,
      modelIndex: index + 1,
      modelCount: models.length,
      progress: fraction.clamp(0.0, 1.0),
      downloadedBytes: downloadedBytes,
      totalBytes: totalBytes,
    );
  }

  void _fail(String message, [AppError? error]) {
    if (!ref.mounted) return;
    state = OnboardingFailed(message: message, error: error);
  }
}
