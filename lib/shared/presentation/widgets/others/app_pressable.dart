import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Enveloppe un contenu d'un léger retrait à l'appui (feedback tactile vivant).
///
/// Respecte « réduire les animations » : le retrait est alors désactivé, mais
/// l'appui reste fonctionnel.
class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.child,
    required this.onTap,
    super.key,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback onTap;

  /// Échelle atteinte à l'appui (1 = pas de retrait).
  final double scale;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppSpacing.durationFast,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (reduceMotion) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.child,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: 1 - (1 - widget.scale) * _controller.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
