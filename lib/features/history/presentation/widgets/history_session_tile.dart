import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../domain/entities/index.dart";

/// Carte d'une session dans la liste de l'historique.
///
/// L'appui ouvre le détail ; le glissement vers la gauche supprime la session.
class HistorySessionTile extends StatelessWidget {
  const HistorySessionTile({
    required this.session,
    required this.onTap,
    required this.onDismissed,
    super.key,
  });

  final TranscriptionSession session;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final variant = theme.colorScheme.onSurfaceVariant;
    final preview = session.cleanedText.trim();
    final displayTitle =
        session.title ?? context.formatDateTime(session.createdAt);

    return Dismissible(
      key: ValueKey(session.uid),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: AppSpacing.insetHXl,
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: AppSpacing.roundedLg,
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedLg,
          child: Padding(
            padding: AppSpacing.listItemPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AppSpacing.gapHSm,
                    Text(
                      _languageLabel(session.language, l10n),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: variant,
                      ),
                    ),
                  ],
                ),
                if (session.title != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.formatDateTime(session.createdAt),
                    style: theme.textTheme.labelSmall?.copyWith(color: variant),
                  ),
                ],
                AppSpacing.gapVXs,
                Text(
                  preview.isEmpty ? session.rawText : preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: variant),
                ),
                AppSpacing.gapVSm,
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      l10n.dictationWordCount(session.wordCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: variant,
                      ),
                    ),
                    Text(
                      l10n.dictationDurationLabel(session.durationSeconds),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: variant,
                      ),
                    ),
                    for (final tag in session.tags)
                      _TagChip(label: tag),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Puce d'étiquette compacte dans la liste.
class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppSpacing.roundedSm,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

String _languageLabel(DictationLanguage language, AppLocalizations l10n) {
  return switch (language) {
    DictationLanguage.fr => l10n.onboardingLanguageFr,
    DictationLanguage.en => l10n.onboardingLanguageEn,
  };
}
