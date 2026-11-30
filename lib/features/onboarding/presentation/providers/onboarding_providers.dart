import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/constants/model_catalog.dart";
import "../../../../core/errors/app_error.dart";
import "../../../../l10n/app_localizations.dart";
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
  /// Dernier pourcentage affiché dans la notification de téléchargement.
  ///
  /// `null` en dehors d'un téléchargement : la notification n'est ouverte
  /// qu'entre le premier octet reçu et la fin de la préparation.
  int? _lastNotifiedPercent;

  /// Mises à jour de notification encore en vol, sérialisées.
  ///
  /// Une mise à jour lancée juste avant `stop()` recréerait le service après
  /// sa fermeture : la file garantit que `stop()` part toujours en dernier.
  Future<void> _pendingNotification = Future<void>.value();

  /// `false` dès que le service est fermé, pour ignorer les mises à jour
  /// tardives émises par le flux de téléchargement.
  bool _notificationActive = false;

  @override
  OnboardingStatus build() => const OnboardingIdle();

  /// Détecte le palier, enregistre les réglages, puis prépare chaque modèle.
  ///
  /// Ne fait rien si une préparation est déjà en cours : un double tap sur
  /// « Continuer » ne doit pas lancer deux téléchargements de 977 Mo.
  Future<void> start({required AppLocalizations l10n}) async {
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

      await _prepareModels(kTierModels[tier] ?? const [], l10n);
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

  Future<void> _prepareModels(
    List<AiModelConfig> models,
    AppLocalizations l10n,
  ) async {
    final repository = ref.read(aiModelRepositoryProvider);
    final downloads = ref.read(backgroundDownloadServiceProvider);
    final totalBytes = models.fold<int>(
      0,
      (total, model) => total + model.sizeBytes,
    );
    var completedBytes = 0;
    var notificationStarted = false;

    try {
      for (var index = 0; index < models.length; index++) {
        final model = models[index];

        await for (final status in repository.prepare(model)) {
          switch (status) {
            case ModelDownloading(:final progress):
              if (!notificationStarted) {
                notificationStarted = true;
                _lastNotifiedPercent = null;
                _notificationActive = true;
                await downloads.start(
                  title: l10n.downloadNotificationTitle,
                  body: l10n.downloadNotificationBody(
                    l10n.onboardingDownloadingModel(index + 1, models.length),
                    0,
                  ),
                  channelName: l10n.downloadChannelName,
                  channelDescription: l10n.downloadChannelDescription,
                );
              }
              _reportProgress(
                models: models,
                index: index,
                model: model,
                progress: progress,
                completedBytes: completedBytes,
                totalBytes: totalBytes,
                l10n: l10n,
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
    } finally {
      if (notificationStarted) {
        _lastNotifiedPercent = null;
        _notificationActive = false;
        await _pendingNotification;
        await downloads.stop();
      }
    }
  }

  void _reportProgress({
    required List<AiModelConfig> models,
    required int index,
    required AiModelConfig model,
    required double progress,
    required int completedBytes,
    required int totalBytes,
    required AppLocalizations l10n,
  }) {
    if (!ref.mounted) return;

    final downloadedBytes =
        completedBytes + (model.sizeBytes * progress).round();
    final fraction = totalBytes == 0 ? 0.0 : downloadedBytes / totalBytes;
    final clamped = fraction.clamp(0.0, 1.0);

    state = OnboardingDownloading(
      modelName: model.name,
      modelIndex: index + 1,
      modelCount: models.length,
      progress: clamped,
      downloadedBytes: downloadedBytes,
      totalBytes: totalBytes,
    );

    _notifyProgress(
      models: models,
      index: index,
      progress: clamped,
      l10n: l10n,
    );
  }

  /// Met à jour la notification, sans dépasser une écriture par pourcentage.
  void _notifyProgress({
    required List<AiModelConfig> models,
    required int index,
    required double progress,
    required AppLocalizations l10n,
  }) {
    if (!_notificationActive) return;

    final percent = (progress * 100).round();
    if (percent == _lastNotifiedPercent) return;
    _lastNotifiedPercent = percent;

    final service = ref.read(backgroundDownloadServiceProvider);
    final title = l10n.downloadNotificationTitle;
    final body = l10n.downloadNotificationBody(
      l10n.onboardingDownloadingModel(index + 1, models.length),
      percent,
    );

    _pendingNotification = _pendingNotification.then(
      (_) => service.updateProgress(title: title, body: body, percent: percent),
    );
  }

  void _fail(String message, [AppError? error]) {
    if (!ref.mounted) return;
    state = OnboardingFailed(message: message, error: error);
  }
}
