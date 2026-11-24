import "dart:async";

import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Entrée animée : fondu + légère montée, jouée une fois à l'affichage.
///
/// Un [delay] optionnel permet d'échelonner plusieurs entrées (effet cascade).
/// Respecte « réduire les animations » : l'enfant est alors affiché d'emblée.
class AppFadeSlideIn extends StatefulWidget {
  const AppFadeSlideIn({
    required this.child,
    super.key,
    this.delay = Duration.zero,
    this.duration,
    this.offset = 0.08,
  });

  final Widget child;
  final Duration delay;
  final Duration? duration;

  /// Décalage vertical de départ, en fraction de la hauteur de l'enfant.
  final double offset;

  @override
  State<AppFadeSlideIn> createState() => _AppFadeSlideInState();
}

class _AppFadeSlideInState extends State<AppFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration ?? AppSpacing.durationBase,
  );
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return widget.child;

    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppSpacing.curveEnter,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offset),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
