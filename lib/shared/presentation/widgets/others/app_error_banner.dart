import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Bandeau d'erreur affiché en tête d'un formulaire ou d'une vue.
///
/// Le message est déjà localisé par l'appelant : ce widget ne décide pas du
/// texte, il ne fait que le mettre en forme.
class AppErrorBanner extends StatelessWidget {
  const AppErrorBanner({required this.message, super.key});

  /// Message d'erreur destiné à l'élève.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: AppSpacing.insetMd,
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: AppSpacing.iconMd,
            color: theme.colorScheme.onErrorContainer,
          ),
          AppSpacing.gapHSm,
          Flexible(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
