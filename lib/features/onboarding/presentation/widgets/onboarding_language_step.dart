import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../dictation/domain/enums/index.dart";

/// Étape de choix de la langue de dictée.
///
/// La sélection est enregistrée dès l'appui : quitter l'application au milieu
/// du parcours ne fait pas perdre le choix.
class OnboardingLanguageStep extends StatelessWidget {
  const OnboardingLanguageStep({
    required this.selected,
    required this.onSelected,
    required this.onContinue,
    super.key,
  });

  final DictationLanguage selected;
  final ValueChanged<DictationLanguage> onSelected;
  final VoidCallback onContinue;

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
                Text(
                  l10n.onboardingLanguageTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.gapVMd,
                Text(
                  l10n.onboardingLanguageBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                AppSpacing.gapVXxl,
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
                  selected: {selected},
                  onSelectionChanged: (selection) =>
                      onSelected(selection.first),
                ),
              ],
            ),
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
}
