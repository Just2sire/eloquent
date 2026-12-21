import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../domain/enums/index.dart";

/// Rangée d'outils de transformation du texte dicté.
class DictationTransformChips extends StatelessWidget {
  const DictationTransformChips({
    required this.selected,
    required this.onSelected,
    super.key,
    this.isBusy = false,
  });

  /// Outil dont le résultat est actuellement affiché, s'il y en a un.
  final TransformType? selected;

  final ValueChanged<TransformType> onSelected;

  /// Désactive les puces pendant une transformation.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final type in TransformType.values.where(
          (t) => t != TransformType.command,
        ))
          ChoiceChip(
            label: Text(_labelFor(type, l10n)),
            selected: selected == type,
            onSelected: isBusy ? null : (_) => onSelected(type),
          ),
      ],
    );
  }
}

String _labelFor(TransformType type, AppLocalizations l10n) {
  return switch (type) {
    TransformType.formal => l10n.dictationTransformFormal,
    TransformType.summary => l10n.dictationTransformSummary,
    TransformType.short => l10n.dictationTransformShort,
    TransformType.long => l10n.dictationTransformLong,
    TransformType.bullets => l10n.dictationTransformBullets,
    TransformType.translate => l10n.dictationTransformTranslate,
    TransformType.command => l10n.dictationTransformCommand,
  };
}
