import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Loader discret à points qui pulsent en vague, l'un après l'autre.
///
/// Utilisé pour signaler un traitement en cours (« nettoyage… »). Respecte
/// « réduire les animations » : les points restent alors statiques.
class AppDotsLoader extends StatefulWidget {
  const AppDotsLoader({
    super.key,
    this.count = 4,
    this.dotSize = 6,
    this.spacing = AppSpacing.sm,
    this.color,
  });

  final int count;
  final double dotSize;
  final double spacing;
  final Color? color;

  @override
  State<AppDotsLoader> createState() => _AppDotsLoaderState();
}

class _AppDotsLoaderState extends State<AppDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppSpacing.durationGigaSlow,
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.count; i++) ...[
          if (i > 0) SizedBox(width: widget.spacing),
          if (reduceMotion)
            _Dot(size: widget.dotSize, color: color, opacity: 0.5)
          else
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _Dot(
                size: widget.dotSize,
                color: color,
                opacity: _opacityFor(i),
              ),
            ),
        ],
      ],
    );
  }

  /// Opacité d'un point : une vague sinusoïdale décalée par position.
  double _opacityFor(int index) {
    final phase = _controller.value * 2 * math.pi;
    final wave = (math.sin(phase - index * 0.9) + 1) / 2;
    return 0.3 + 0.7 * wave;
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color, required this.opacity});

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}
