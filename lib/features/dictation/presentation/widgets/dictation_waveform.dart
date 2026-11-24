import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_spacing.dart";

/// Waveform décorative animée affichée pendant la capture.
///
/// Les barres oscillent via une animation locale ; elles ne reflètent pas
/// l'amplitude réelle du micro (le contrat `AsrDataSource` ne l'expose pas).
/// Quand [active] est faux, la waveform se fige à mi-hauteur.
class DictationWaveform extends StatefulWidget {
  const DictationWaveform({
    super.key,
    this.barCount = 28,
    this.height = 44,
    this.active = true,
    this.color,
  });

  final int barCount;
  final double height;
  final bool active;
  final Color? color;

  @override
  State<DictationWaveform> createState() => _DictationWaveformState();
}

class _DictationWaveformState extends State<DictationWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppSpacing.durationGigaSlow,
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(DictationWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: _Bar(
                  heightFactor: _factorFor(i),
                  maxHeight: widget.height,
                  color: color,
                ),
              );
            }),
          );
        },
      ),
    );
  }

  /// Hauteur relative d'une barre, entre ~0.2 et 1, modulée par sa position et
  /// l'avancement de l'animation.
  double _factorFor(int index) {
    if (!widget.active) return 0.35;
    final phase = _controller.value * 2 * math.pi;
    // Enveloppe plus haute au centre, plus basse sur les bords.
    final centered = 1 - (index / (widget.barCount - 1) - 0.5).abs() * 2;
    final envelope = 0.35 + 0.65 * centered;
    final wave = (math.sin(phase * 2 + index * 0.6) + 1) / 2;
    return (0.2 + 0.8 * wave) * envelope;
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.heightFactor,
    required this.maxHeight,
    required this.color,
  });

  final double heightFactor;
  final double maxHeight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: math.max(3, maxHeight * heightFactor),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppSpacing.roundedFull,
      ),
    );
  }
}
