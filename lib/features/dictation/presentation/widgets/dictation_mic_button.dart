import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Gros bouton circulaire de dictée, entouré d'un halo quand la capture est
/// active.
///
/// Le libellé sert à la fois de texte sous le bouton et de description
/// d'accessibilité : l'icône seule ne dirait pas ce que fait l'appui.
class DictationMicButton extends StatelessWidget {
  const DictationMicButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isRecording = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isRecording;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = isRecording ? colors.error : colors.primary;
    final background = enabled
        ? accent
        : colors.surfaceContainerHighest;
    final foreground = enabled
        ? (isRecording ? colors.onError : colors.onPrimary)
        : colors.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: AppSpacing.durationBase,
          curve: AppSpacing.curveDefault,
          width: AppSpacing.yotta + AppSpacing.huge,
          height: AppSpacing.yotta + AppSpacing.huge,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: isRecording ? 0.24 : 0.10),
                accent.withValues(alpha: 0),
              ],
            ),
          ),
          child: Center(
            child: Semantics(
              button: true,
              enabled: enabled,
              label: label,
              child: Material(
                color: background,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: enabled ? onPressed : null,
                  child: SizedBox(
                    width: AppSpacing.yotta,
                    height: AppSpacing.yotta,
                    child: Icon(
                      isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      size: AppSpacing.iconXl + AppSpacing.sm,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        AppSpacing.gapVSm,
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: enabled ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
