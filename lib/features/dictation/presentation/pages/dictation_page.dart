import "dart:async";

import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/errors/app_error.dart";
import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../../shared/presentation/widgets/others/index.dart";
import "../../../settings/presentation/providers/settings_providers.dart";
import "../../domain/enums/index.dart";
import "../providers/index.dart";
import "../widgets/index.dart";

/// Écran principal : dicter, relire le texte obtenu, puis le transformer.
class DictationPage extends ConsumerStatefulWidget {
  const DictationPage({super.key});

  @override
  ConsumerState<DictationPage> createState() => _DictationPageState();
}

class _DictationPageState extends ConsumerState<DictationPage> {
  @override
  void initState() {
    super.initState();
    // Le moteur se charge dès l'ouverture de l'écran : l'appui sur le micro
    // n'attend plus que la capture.
    unawaited(ref.read(dictationProvider.notifier).preload());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dictationProvider);
    final notifier = ref.read(dictationProvider.notifier);

    final view = switch (state) {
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
      DictationRunningCommand(:final rawText, :final partialResponse) =>
        _RunningCommandView(
          rawText: rawText,
          partialResponse: partialResponse,
        ),
      DictationReady() => _ReadyView(
        state: state,
        onTransform: notifier.transform,
        onRunCommand: notifier.runCommand,
        onReset: notifier.reset,
      ),
      DictationError(:final error) => _ErrorView(
        message: _errorMessage(context.l10n, error),
        onReset: notifier.reset,
      ),
    };

    return AppScaffold(
      // Transition douce d'un état du pipeline à l'autre.
      body: AnimatedSwitcher(
        duration: AppSpacing.durationBase,
        switchInCurve: AppSpacing.curveEnter,
        switchOutCurve: AppSpacing.curveExit,
        transitionBuilder: AppSwitcherTransitions.fadeSlide,
        // Les vues s'appuient sur Expanded/Spacer : le remplissage est explicite.
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: KeyedSubtree(key: ValueKey(state.runtimeType), child: view),
      ),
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

/// Durée en `mm:ss`, ou `h:mm:ss` au-delà d'une heure.
String _formatElapsed(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  final mm = m.toString().padLeft(2, "0");
  final ss = s.toString().padLeft(2, "0");
  return h > 0 ? "$h:$mm:$ss" : "$mm:$ss";
}

class _IdleView extends ConsumerWidget {
  const _IdleView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentSettingsProvider).dictationProfile;

    return Column(
      children: [
        const _BrandHeader(),
        const Spacer(),
        AppFadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
              AppSpacing.gapVLg,
              _IdleProfileChips(
                selected: profile,
                onSelected: (p) =>
                    ref.read(settingsProvider.notifier).setDictationProfile(p),
              ),
            ],
          ),
        ),
        const Spacer(),
        AppFadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: DictationMicButton(
            label: l10n.dictationStartAction,
            onPressed: onStart,
          ),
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

    return Column(
      children: [
        const _BrandHeader(),
        AppSpacing.gapVLg,
        _StatusCard(
          icon: Icons.auto_awesome_rounded,
          title: l10n.dictationPreparingLabel,
          subtitle: l10n.dictationPreparingHint,
          showSpinner: true,
        ),
        const Spacer(),
      ],
    );
  }
}

class _RecordingView extends StatefulWidget {
  const _RecordingView({required this.partialText, required this.onStop});

  final String partialText;
  final VoidCallback onStop;

  @override
  State<_RecordingView> createState() => _RecordingViewState();
}

class _RecordingViewState extends State<_RecordingView> {
  Timer? _timer;
  int _elapsed = 0;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasText = widget.partialText.trim().isNotEmpty;

    return Column(
      children: [
        _BrandHeader(
          status: l10n.dictationRecordingLabel,
          statusIcon: Icons.mic_rounded,
          statusColor: theme.colorScheme.error,
        ),
        AppSpacing.gapVLg,
        Expanded(
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  borderRadius: AppSpacing.roundedSm,
                  child: Padding(
                    padding: AppSpacing.insetVXs,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.dictationLiveTranscription,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_expanded) ...[
                  AppSpacing.gapVSm,
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        hasText
                            ? widget.partialText
                            : l10n.dictationRecordingPlaceholder,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                          color: hasText
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        AppSpacing.gapVLg,
        Text(
          _formatElapsed(_elapsed),
          style: theme.textTheme.titleMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapVSm,
        DictationWaveform(color: theme.colorScheme.primary),
        AppSpacing.gapVLg,
        DictationMicButton(
          label: l10n.dictationStopAction,
          isRecording: true,
          onPressed: widget.onStop,
        ),
        AppSpacing.gapVXl,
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
        const _BrandHeader(),
        AppSpacing.gapVLg,
        _StatusCard(
          icon: Icons.auto_awesome_rounded,
          title: l10n.dictationCleaningLabel,
          subtitle: l10n.dictationCleaningStatsHint,
          showSpinner: true,
        ),
        AppSpacing.gapVLg,
        Expanded(
          child: _Card(
            child: SingleChildScrollView(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReadyView extends StatefulWidget {
  const _ReadyView({
    required this.state,
    required this.onTransform,
    required this.onRunCommand,
    required this.onReset,
  });

  final DictationReady state;
  final ValueChanged<TransformType> onTransform;
  final VoidCallback onRunCommand;
  final VoidCallback onReset;

  @override
  State<_ReadyView> createState() => _ReadyViewState();
}

class _ReadyViewState extends State<_ReadyView> {
  bool _showDiff = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = widget.state;
    final displayed = state.transformResult ?? state.cleanedText;

    // Le diff n'a de sens que sur le texte nettoyé (pas une transformation) et
    // s'il y a réellement eu des corrections.
    final canDiff =
        state.transformResult == null && state.rawText != state.cleanedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BrandHeader(
          status: l10n.dictationReadyTitle,
          statusIcon: Icons.check_circle_rounded,
          statusColor: context.success,
        ),
        AppSpacing.gapVLg,
        DictationStats(
          wordCount: state.wordCount,
          durationSeconds: state.durationSeconds,
          wpm: state.wpm,
        ),
        if (canDiff) ...[
          AppSpacing.gapVSm,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _showDiff = !_showDiff),
              icon: Icon(
                _showDiff
                    ? Icons.visibility_off_outlined
                    : Icons.difference_outlined,
                size: AppSpacing.iconMd,
              ),
              label: Text(
                _showDiff ? l10n.dictationHideDiff : l10n.dictationShowDiff,
              ),
            ),
          ),
        ],
        AppSpacing.gapVSm,
        Expanded(
          child: _Card(
            child: SingleChildScrollView(
              child: _showDiff && canDiff
                  ? DictationDiffText(
                      raw: state.rawText,
                      cleaned: state.cleanedText,
                    )
                  : SelectableText(
                      displayed,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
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
          onSelected: widget.onTransform,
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
            onPressed: widget.onRunCommand,
            icon: const Icon(Icons.smart_toy_outlined),
            label: Text(l10n.dictationRunCommandAction),
          ),
        ),
        AppSpacing.gapVSm,
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: widget.onReset,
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

class _RunningCommandView extends StatelessWidget {
  const _RunningCommandView({
    required this.rawText,
    required this.partialResponse,
  });

  final String rawText;
  final String partialResponse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _BrandHeader(),
        AppSpacing.gapVLg,
        _StatusCard(
          icon: Icons.smart_toy_outlined,
          title: l10n.dictationCommandLabel,
          subtitle: l10n.dictationCommandHint,
          showSpinner: true,
        ),
        AppSpacing.gapVMd,
        if (partialResponse.isNotEmpty)
          Expanded(
            child: _Card(
              child: SingleChildScrollView(
                child: SelectableText(
                  partialResponse,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
            ),
          ),
      ],
    );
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

    return Column(
      children: [
        const _BrandHeader(),
        const Spacer(),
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
        const Spacer(),
      ],
    );
  }
}

/// En-tête de marque commun à tous les états, avec un libellé d'état optionnel.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader({this.status, this.statusIcon, this.statusColor});

  final String? status;
  final IconData? statusIcon;
  final Color? statusColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              size: AppSpacing.iconMd,
              color: theme.colorScheme.tertiary,
            ),
            AppSpacing.gapHSm,
            Text(
              context.l10n.appName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (status != null) ...[
          AppSpacing.gapVMd,
          Row(
            children: [
              if (statusIcon != null) ...[
                Icon(
                  statusIcon,
                  size: AppSpacing.iconMd,
                  color: statusColor ?? theme.colorScheme.onSurfaceVariant,
                ),
                AppSpacing.gapHSm,
              ],
              Text(
                status!,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: statusColor ?? theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Carte de statut (préparation, nettoyage) : icône, titre et sous-titre.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showSpinner = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSpacing.iconMd, color: context.primaryText),
              AppSpacing.gapHSm,
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapVSm,
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (showSpinner) ...[
            AppSpacing.gapVMd,
            const Center(child: AppDotsLoader()),
          ],
        ],
      ),
    );
  }
}

/// Carte blanche arrondie qui flotte sur le dégradé ambiant.
/// Chips de sélection du profil de dictée affichées sur l'écran inactif.
class _IdleProfileChips extends StatelessWidget {
  const _IdleProfileChips({required this.selected, required this.onSelected});

  final DictationProfile selected;
  final ValueChanged<DictationProfile> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.center,
      children: [
        for (final profile in DictationProfile.values)
          ChoiceChip(
            label: Text(_idleProfileLabel(profile, l10n)),
            selected: selected == profile,
            onSelected: (_) => onSelected(profile),
          ),
      ],
    );
  }
}

String _idleProfileLabel(DictationProfile profile, AppLocalizations l10n) {
  return switch (profile) {
    DictationProfile.quickNote => l10n.dictationProfileQuickNote,
    DictationProfile.email => l10n.dictationProfileEmail,
    DictationProfile.meeting => l10n.dictationProfileMeeting,
    DictationProfile.formalLetter => l10n.dictationProfileFormalLetter,
  };
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: AppSpacing.roundedXl,
        boxShadow: context.isDarkMode
            ? AppSpacing.elevationShadowSmDark
            : AppSpacing.elevationShadowSm,
      ),
      child: child,
    );
  }
}
