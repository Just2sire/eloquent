import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/errors/app_error.dart";
import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../domain/enums/index.dart";
import "../providers/index.dart";
import "../widgets/index.dart";

/// Écran principal : dicter, relire le texte obtenu, puis le transformer.
class DictationPage extends ConsumerWidget {
  const DictationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dictationProvider);
    final notifier = ref.read(dictationProvider.notifier);

    return AppScaffold(
      appBar: AppBar(title: Text(context.l10n.dictationTitle)),
      body: switch (state) {
        DictationIdle() => _IdleView(onStart: notifier.start),
        DictationPreparing() => const _PreparingView(),
        DictationRecording(:final partialText) => _RecordingView(
          partialText: partialText,
          onStop: notifier.stop,
        ),
        DictationCleaning(:final rawText, :final partialClean) => _CleaningView(
          rawText: rawText,
          partialClean: partialClean,
        ),
        DictationReady() => _ReadyView(
          state: state,
          onTransform: notifier.transform,
          onReset: notifier.reset,
        ),
        DictationError(:final error) => _ErrorView(
          message: _errorMessage(context.l10n, error),
          onReset: notifier.reset,
        ),
      },
    );
  }
}

/// Message utilisateur d'une erreur du pipeline.
///
/// Les erreurs métier portent un message technique en anglais : l'écran
/// choisit lui-même la phrase française selon la nature de l'échec.
String _errorMessage(AppLocalizations l10n, AppError error) {
  return switch (error) {
    MicrophonePermissionError() => l10n.dictationErrorMicrophone,
    AsrInitError() => l10n.dictationErrorModel,
    _ => l10n.dictationErrorGeneric,
  };
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        const Spacer(),
        Text(
          l10n.dictationIdleTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        AppSpacing.gapVMd,
        Text(
          l10n.dictationIdleSubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        DictationMicButton(
          label: l10n.dictationStartAction,
          onPressed: onStart,
        ),
        AppSpacing.gapVXl,
      ],
    );
  }
}

class _PreparingView extends StatelessWidget {
  const _PreparingView();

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
            l10n.dictationPreparingLabel,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          AppSpacing.gapVSm,
          Text(
            l10n.dictationPreparingHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingView extends StatelessWidget {
  const _RecordingView({required this.partialText, required this.onStop});

  final String partialText;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasText = partialText.trim().isNotEmpty;

    return Column(
      children: [
        _StatusDot(
          label: l10n.dictationRecordingLabel,
          color: theme.colorScheme.error,
        ),
        AppSpacing.gapVLg,
        Expanded(
          child: _TextSurface(
            child: SelectableText(
              hasText ? partialText : l10n.dictationRecordingPlaceholder,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: hasText
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        AppSpacing.gapVLg,
        DictationMicButton(
          label: l10n.dictationStopAction,
          isRecording: true,
          onPressed: onStop,
        ),
      ],
    );
  }
}

class _CleaningView extends StatelessWidget {
  const _CleaningView({required this.rawText, required this.partialClean});

  final String rawText;
  final String partialClean;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = partialClean.trim().isEmpty ? rawText : partialClean;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: AppSpacing.iconSm,
              height: AppSpacing.iconSm,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            AppSpacing.gapHSm,
            Text(
              l10n.dictationCleaningLabel,
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
        AppSpacing.gapVSm,
        Text(
          l10n.dictationCleaningHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapVLg,
        Expanded(
          child: _TextSurface(
            child: SelectableText(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.state,
    required this.onTransform,
    required this.onReset,
  });

  final DictationReady state;
  final ValueChanged<TransformType> onTransform;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayed = state.transformResult ?? state.cleanedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: AppSpacing.iconLg,
              color: context.success,
            ),
            AppSpacing.gapHSm,
            Expanded(
              child: Text(
                l10n.dictationReadyTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        AppSpacing.gapVSm,
        DictationStats(
          wordCount: state.wordCount,
          durationSeconds: state.durationSeconds,
          wpm: state.wpm,
        ),
        AppSpacing.gapVLg,
        Expanded(
          child: _TextSurface(
            child: SelectableText(
              displayed,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ),
        ),
        AppSpacing.gapVLg,
        Text(
          l10n.dictationTransformTitle,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapVSm,
        DictationTransformChips(
          selected: state.transformType,
          isBusy: state.isTransforming,
          onSelected: onTransform,
        ),
        if (state.isTransforming) ...[
          AppSpacing.gapVSm,
          Row(
            children: [
              const SizedBox(
                width: AppSpacing.iconSm,
                height: AppSpacing.iconSm,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              AppSpacing.gapHSm,
              Text(
                l10n.dictationTransformingLabel,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
        AppSpacing.gapVLg,
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _copy(context, displayed),
            icon: const Icon(Icons.copy_rounded),
            label: Text(l10n.dictationCopyAction),
          ),
        ),
        AppSpacing.gapVSm,
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.dictationNewAction),
          ),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    context.showSnackBar(context.l10n.dictationCopiedMessage);
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onReset});

  final String message;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: AppSpacing.iconXxl,
            color: theme.colorScheme.error,
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.dictationErrorTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          AppSpacing.gapVSm,
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapVXl,
          FilledButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.dictationNewAction),
          ),
        ],
      ),
    );
  }
}

/// Zone de texte encadrée, défilante quand le contenu dépasse.
class _TextSurface extends StatelessWidget {
  const _TextSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: AppSpacing.insetLg,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppSpacing.roundedLg,
      ),
      child: SingleChildScrollView(child: child),
    );
  }
}

/// Pastille de couleur suivie d'un libellé d'état.
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: AppSpacing.sm,
          height: AppSpacing.sm,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        AppSpacing.gapHSm,
        Text(label, style: theme.textTheme.titleSmall?.copyWith(color: color)),
      ],
    );
  }
}
