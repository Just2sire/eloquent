import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../../shared/presentation/widgets/others/index.dart";
import "../../../ai/domain/enums/index.dart";
import "../../../ai/presentation/providers/index.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../domain/entities/index.dart";
import "../providers/settings_providers.dart";

/// Options de délai de déchargement proposées, en minutes (0 = jamais).
const List<int> kUnloadMinuteOptions = [1, 5, 10, 0];

/// Écran des réglages : langue, nettoyage, moteur et options avancées.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      scrollable: true,
      body: settings.when(
        data: (data) => _SettingsBody(settings: data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(l10n.dictationErrorGeneric, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _SettingsBody extends ConsumerWidget {
  const _SettingsBody({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(settingsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFadeSlideIn(
          child: _Section(
            title: l10n.settingsSectionDictation,
            children: [
              _RowLabel(label: l10n.settingsLanguageLabel),
              AppSpacing.gapVSm,
              SegmentedButton<DictationLanguage>(
                segments: [
                  ButtonSegment(
                    value: DictationLanguage.fr,
                    label: Text(l10n.onboardingLanguageFr),
                  ),
                  ButtonSegment(
                    value: DictationLanguage.en,
                    label: Text(l10n.onboardingLanguageEn),
                  ),
                ],
                selected: {settings.asrLanguage},
                onSelectionChanged: (selection) =>
                    notifier.setAsrLanguage(selection.first),
              ),
              AppSpacing.gapVLg,
              _SwitchRow(
                label: l10n.settingsAutoCleanLabel,
                body: l10n.settingsAutoCleanBody,
                value: settings.autoClean,
                onChanged: notifier.setAutoClean,
              ),
              AppSpacing.gapVLg,
              _RowLabel(label: l10n.settingsProfileLabel),
              AppSpacing.gapVXs,
              _BodyText(text: l10n.settingsProfileBody),
              AppSpacing.gapVSm,
              _ProfileChips(
                selected: settings.dictationProfile,
                onSelected: notifier.setDictationProfile,
              ),
            ],
          ),
        ),
        AppSpacing.gapVMd,
        AppFadeSlideIn(
          delay: const Duration(milliseconds: 80),
          child: _EngineSection(
            strategy: settings.modelStrategy,
            tier: settings.tier,
            onSelected: notifier.setModelStrategy,
          ),
        ),
        AppSpacing.gapVMd,
        AppFadeSlideIn(
          delay: const Duration(milliseconds: 160),
          child: _Section(
            title: l10n.settingsSectionAdvanced,
            children: [
              _RowLabel(label: l10n.settingsUnloadLabel),
              AppSpacing.gapVXs,
              _BodyText(text: l10n.settingsUnloadBody),
              AppSpacing.gapVSm,
              SegmentedButton<int>(
                segments: [
                  for (final minutes in kUnloadMinuteOptions)
                    ButtonSegment(
                      value: minutes,
                      label: Text(
                        minutes == 0
                            ? l10n.settingsUnloadNever
                            : l10n.settingsUnloadMinutes(minutes),
                      ),
                    ),
                ],
                selected: {_selectedUnload(settings.inactivityUnloadMinutes)},
                onSelectionChanged: (selection) =>
                    notifier.setInactivityUnloadMinutes(selection.first),
              ),
            ],
          ),
        ),
        AppSpacing.gapVLg,
        AppFadeSlideIn(
          delay: const Duration(milliseconds: 240),
          child: OutlinedButton.icon(
            onPressed: () => _reset(context, ref),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.settingsResetAction),
          ),
        ),
        AppSpacing.gapVXl,
      ],
    );
  }

  int _selectedUnload(int stored) =>
      kUnloadMinuteOptions.contains(stored) ? stored : kUnloadMinuteOptions[1];

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await context.showConfirmDialog(
      title: l10n.settingsResetAction,
      content: l10n.settingsResetConfirmBody,
      confirmLabel: l10n.settingsResetAction,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(settingsProvider.notifier).reset();
    if (!context.mounted) return;
    context.showSnackBar(l10n.settingsResetDoneMessage);
  }
}

/// Section « Moteur » : choix dual / single avec avertissement mémoire.
class _EngineSection extends ConsumerWidget {
  const _EngineSection({
    required this.strategy,
    required this.tier,
    required this.onSelected,
  });

  final ModelStrategy strategy;
  final DeviceTier tier;
  final ValueChanged<ModelStrategy> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final singleAvailable =
        ref.watch(singleStrategyModelProvider(tier)) != null;
    final memoryFit = ref.watch(singleStrategyMemoryFitProvider(tier)).value;
    final singleSelectable =
        singleAvailable && memoryFit != MemoryFit.insufficient;

    return _Section(
      title: l10n.settingsSectionEngine,
      children: [
        _EngineOption(
          title: l10n.onboardingStrategyDualTitle,
          body: l10n.onboardingStrategyDualBody,
          selected: strategy == ModelStrategy.dual,
          enabled: true,
          onTap: () => onSelected(ModelStrategy.dual),
        ),
        AppSpacing.gapVSm,
        _EngineOption(
          title: l10n.onboardingStrategySingleTitle,
          body: l10n.onboardingStrategySingleBody,
          selected: strategy == ModelStrategy.single,
          enabled: singleSelectable,
          onTap: singleSelectable
              ? () => onSelected(ModelStrategy.single)
              : null,
          warning: _warning(l10n, singleAvailable, memoryFit),
        ),
        if (strategy == ModelStrategy.single && singleSelectable) ...[
          AppSpacing.gapVSm,
          _Note(text: l10n.settingsEngineSingleNote),
        ],
      ],
    );
  }

  String? _warning(AppLocalizations l10n, bool available, MemoryFit? fit) {
    if (!available) return l10n.onboardingStrategySingleUnavailable;
    return switch (fit) {
      MemoryFit.insufficient => l10n.onboardingStrategyMemoryInsufficient,
      MemoryFit.tight => l10n.onboardingStrategyMemoryTight,
      _ => null,
    };
  }
}

/// Carte de section avec un titre et une liste de contrôles.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.gapVMd,
          ...children,
        ],
      ),
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.bodyLarge);
  }
}

class _BodyText extends StatelessWidget {
  const _BodyText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              AppSpacing.gapVXs,
              Text(
                body,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AppSpacing.gapHMd,
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

/// Option de moteur sélectionnable (coche à droite quand active).
class _EngineOption extends StatelessWidget {
  const _EngineOption({
    required this.title,
    required this.body,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.warning,
  });

  final String title;
  final String body;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.roundedLg,
        child: Container(
          padding: AppSpacing.cardPaddingCompact,
          decoration: BoxDecoration(
            borderRadius: AppSpacing.roundedLg,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected
                  ? AppSpacing.borderWidthThick
                  : AppSpacing.borderWidthBase,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: AppSpacing.iconMd,
                      color: colors.primary,
                    ),
                ],
              ),
              AppSpacing.gapVXs,
              Text(
                body,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (warning != null) ...[
                AppSpacing.gapVSm,
                _Note(text: warning!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chips de sélection du profil de dictée.
class _ProfileChips extends StatelessWidget {
  const _ProfileChips({required this.selected, required this.onSelected});

  final DictationProfile selected;
  final ValueChanged<DictationProfile> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final profile in DictationProfile.values)
          ChoiceChip(
            label: Text(_profileLabel(profile, l10n)),
            selected: selected == profile,
            onSelected: (_) => onSelected(profile),
          ),
      ],
    );
  }
}

String _profileLabel(DictationProfile profile, AppLocalizations l10n) {
  return switch (profile) {
    DictationProfile.quickNote => l10n.dictationProfileQuickNote,
    DictationProfile.email => l10n.dictationProfileEmail,
    DictationProfile.meeting => l10n.dictationProfileMeeting,
    DictationProfile.formalLetter => l10n.dictationProfileFormalLetter,
  };
}

/// Ligne d'information avec une icône, pour un avertissement ou une note.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppSpacing.iconSm,
          color: context.warning,
        ),
        AppSpacing.gapHSm,
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: context.warning),
          ),
        ),
      ],
    );
  }
}
