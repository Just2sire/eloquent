import "package:intl/intl.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../../shared/presentation/widgets/others/app_error_banner.dart";
import "../../../ai/domain/enums/index.dart";
import "../../domain/entities/onboarding_status.dart";

/// Étape de téléchargement des modèles.
///
/// La vue suit `OnboardingStatus` : invitation, détection du palier,
/// progression, succès ou échec. Aucun message technique n'atteint l'écran.
class OnboardingDownloadStep extends StatelessWidget {
  const OnboardingDownloadStep({
    required this.status,
    required this.tier,
    required this.totalBytes,
    required this.onStart,
    required this.onFinish,
    super.key,
  });

  final OnboardingStatus status;

  /// Palier affiché avant le téléchargement, pour expliquer le catalogue.
  final DeviceTier tier;

  /// Taille cumulée des modèles du palier.
  final int totalBytes;

  final VoidCallback onStart;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      OnboardingIdle() => _DownloadIntro(
        tier: tier,
        totalBytes: totalBytes,
        onStart: onStart,
      ),
      OnboardingDetectingTier() => const _DetectingView(),
      final OnboardingDownloading downloading => _ProgressView(
        status: downloading,
      ),
      OnboardingReady() => _ReadyView(onFinish: onFinish),
      OnboardingFailed() => _FailedView(onRetry: onStart),
    };
  }
}

class _DownloadIntro extends StatelessWidget {
  const _DownloadIntro({
    required this.tier,
    required this.totalBytes,
    required this.onStart,
  });

  final DeviceTier tier;
  final int totalBytes;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.download_rounded,
                  size: AppSpacing.iconXxxl,
                  color: theme.colorScheme.primary,
                ),
                AppSpacing.gapVXl,
                Text(
                  l10n.onboardingModelsTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.gapVMd,
                Text(
                  l10n.onboardingModelsBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                AppSpacing.gapVXl,
                _TierSummary(tier: tier, totalBytes: totalBytes),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.download_rounded),
            label: Text(l10n.onboardingDownloadAction),
          ),
        ),
      ],
    );
  }
}

class _DetectingView extends StatelessWidget {
  const _DetectingView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: AppSpacing.xxl + AppSpacing.sm,
            height: AppSpacing.xxl + AppSpacing.sm,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.onboardingDetectingTier,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ProgressView extends StatelessWidget {
  const _ProgressView({required this.status});

  final OnboardingDownloading status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final variant = theme.colorScheme.onSurfaceVariant;
    final percent = (status.progress * 100).round();

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.download_rounded,
            size: AppSpacing.iconXl,
            color: theme.colorScheme.primary,
          ),
          AppSpacing.gapVLg,
          Text(
            l10n.onboardingModelsTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          AppSpacing.gapVXxl,
          LinearProgressIndicator(
            value: status.progress,
            minHeight: AppSpacing.sm,
            borderRadius: AppSpacing.roundedFull,
          ),
          AppSpacing.gapVMd,
          Text(
            l10n.onboardingDownloadProgress(percent),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.gapVXs,
          Text(
            l10n.onboardingDownloadedBytes(
              _formatSize(context, status.downloadedBytes),
              _formatSize(context, status.totalBytes),
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: variant),
          ),
          AppSpacing.gapVXxl,
          Text(
            l10n.onboardingDownloadingModel(
              status.modelIndex,
              status.modelCount,
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge,
          ),
          AppSpacing.gapVXs,
          Text(
            status.modelName,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: variant),
          ),
        ],
      ),
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: AppSpacing.iconXxxl,
                  color: context.success,
                ),
                AppSpacing.gapVXl,
                Text(
                  l10n.onboardingReadyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.gapVMd,
                Text(
                  l10n.onboardingReadyBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onFinish,
            child: Text(l10n.onboardingReadyAction),
          ),
        ),
      ],
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppErrorBanner(message: l10n.onboardingErrorBody),
                AppSpacing.gapVMd,
                Text(
                  l10n.onboardingModelsBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.onboardingRetryAction),
          ),
        ),
      ],
    );
  }
}

/// Palier retenu et taille cumulée du téléchargement.
class _TierSummary extends StatelessWidget {
  const _TierSummary({required this.tier, required this.totalBytes});

  final DeviceTier tier;
  final int totalBytes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppSpacing.roundedLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.memory_rounded,
                size: AppSpacing.iconMd,
                color: variant,
              ),
              AppSpacing.gapHSm,
              Flexible(
                child: Text(
                  _tierLabel(tier, context.l10n),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          AppSpacing.gapVXs,
          Text(
            context.l10n.onboardingModelsSize(
              _formatSize(context, totalBytes),
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: variant),
          ),
        ],
      ),
    );
  }
}

String _tierLabel(DeviceTier tier, AppLocalizations l10n) {
  return switch (tier) {
    DeviceTier.tier1 => l10n.onboardingTier1,
    DeviceTier.tier2 => l10n.onboardingTier2,
    DeviceTier.tier3 => l10n.onboardingTier3,
  };
}

const int _megabyte = 1000 * 1000;
const int _gigabyte = 1000 * _megabyte;

/// Taille lisible, avec l'unité et le séparateur décimal de la locale.
String _formatSize(BuildContext context, int bytes) {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();

  if (bytes >= _gigabyte) {
    final value = NumberFormat("0.0", locale).format(bytes / _gigabyte);
    return "$value ${l10n.onboardingSizeGigabytes}";
  }

  final value = NumberFormat("0", locale).format(bytes / _megabyte);
  return "$value ${l10n.onboardingSizeMegabytes}";
}
