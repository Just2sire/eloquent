import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../ai/domain/enums/index.dart";

/// Étape de choix de la stratégie de modèles (dual recommandé / single avancé).
///
/// Le mode `single` n'est proposé que si l'appareil le supporte ; un
/// avertissement s'affiche quand la mémoire disponible est juste suffisante ou
/// insuffisante.
class OnboardingStrategyStep extends StatelessWidget {
  const OnboardingStrategyStep({
    required this.selected,
    required this.onSelected,
    required this.onContinue,
    required this.singleAvailable,
    required this.singleMemoryFit,
    super.key,
  });

  final ModelStrategy selected;
  final ValueChanged<ModelStrategy> onSelected;
  final VoidCallback onContinue;

  /// Vrai si le palier matériel permet de proposer le mode `single`.
  final bool singleAvailable;

  /// Adéquation mémoire du mode `single`, ou `null` si indisponible/en cours.
  final MemoryFit? singleMemoryFit;

  bool get _singleSelectable =>
      singleAvailable && singleMemoryFit != MemoryFit.insufficient;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        AppSpacing.gapVLg,
        Text(
          l10n.onboardingStrategyTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        AppSpacing.gapVMd,
        Text(
          l10n.onboardingStrategyBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapVXl,
        Expanded(
          child: ListView(
            children: [
              _StrategyCard(
                title: l10n.onboardingStrategyDualTitle,
                body: l10n.onboardingStrategyDualBody,
                badge: l10n.onboardingStrategyRecommended,
                selected: selected == ModelStrategy.dual,
                enabled: true,
                onTap: () => onSelected(ModelStrategy.dual),
              ),
              AppSpacing.gapVMd,
              _StrategyCard(
                title: l10n.onboardingStrategySingleTitle,
                body: l10n.onboardingStrategySingleBody,
                badge: l10n.onboardingStrategyAdvanced,
                selected: selected == ModelStrategy.single,
                enabled: _singleSelectable,
                warning: _warningFor(l10n),
                onTap: _singleSelectable
                    ? () => onSelected(ModelStrategy.single)
                    : null,
              ),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onContinue,
            child: Text(l10n.onboardingContinueAction),
          ),
        ),
      ],
    );
  }

  String? _warningFor(AppLocalizations l10n) {
    if (!singleAvailable) return l10n.onboardingStrategySingleUnavailable;
    return switch (singleMemoryFit) {
      MemoryFit.insufficient => l10n.onboardingStrategyMemoryInsufficient,
      MemoryFit.tight => l10n.onboardingStrategyMemoryTight,
      _ => null,
    };
  }
}

/// Carte sélectionnable d'une stratégie, avec badge et avertissement optionnel.
class _StrategyCard extends StatelessWidget {
  const _StrategyCard({
    required this.title,
    required this.body,
    required this.badge,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.warning,
  });

  final String title;
  final String body;
  final String badge;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderColor = selected ? colors.primary : colors.outlineVariant;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: AppSpacing.roundedXl,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedXl,
          child: Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              borderRadius: AppSpacing.roundedXl,
              border: Border.all(
                color: borderColor,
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
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _Badge(label: badge, highlighted: selected),
                  ],
                ),
                AppSpacing.gapVSm,
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (warning != null) ...[
                  AppSpacing.gapVMd,
                  Row(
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
                          warning!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: context.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: AppSpacing.chipPadding,
      decoration: BoxDecoration(
        color: highlighted ? colors.primary : colors.surfaceContainerHighest,
        borderRadius: AppSpacing.roundedFull,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: highlighted ? colors.onPrimary : colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
