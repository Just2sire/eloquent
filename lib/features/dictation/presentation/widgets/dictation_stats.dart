import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";

/// Résumé chiffré d'une dictée : mots, durée et débit.
class DictationStats extends StatelessWidget {
  const DictationStats({
    required this.wordCount,
    required this.durationSeconds,
    required this.wpm,
    super.key,
  });

  final int wordCount;
  final int durationSeconds;
  final double wpm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        _StatItem(
          icon: Icons.notes_rounded,
          label: l10n.dictationWordCount(wordCount),
        ),
        _StatItem(
          icon: Icons.timer_outlined,
          label: l10n.dictationDurationLabel(durationSeconds),
        ),
        _StatItem(
          icon: Icons.speed_rounded,
          label: l10n.dictationWpmLabel(wpm.round().toString()),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSpacing.iconSm, color: color),
        AppSpacing.gapHXs,
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
