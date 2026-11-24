import "package:material_ui/material_ui.dart";

import "../../../../../core/extensions/build_context_extension.dart";
import "../../../../../core/theme/app_colors.dart";

/// Fond ambiant partagé par les écrans, dans l'esprit des apps Google AI Edge.
///
/// Peint un dégradé vertical teinté très doux surmonté de deux halos radiaux
/// discrets, puis affiche [child] par-dessus. Les cartes posées dessus gardent
/// leur surface nette. S'adapte au mode clair ou sombre.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({required this.child, super.key});

  /// Clé du `DecoratedBox` racine qui porte le dégradé de base.
  static const Key baseKey = ValueKey("appGradientBackgroundBase");

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final baseColors = isDark
        ? AppColors.pageAmbientDark
        : AppColors.pageAmbientLight;
    final topGlow = isDark ? AppColors.glowTopDark : AppColors.glowTopLight;
    final bottomGlow = isDark
        ? AppColors.glowBottomDark
        : AppColors.glowBottomLight;

    return DecoratedBox(
      key: baseKey,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: baseColors,
        ),
      ),
      child: Stack(
        children: [
          _Glow(
            color: topGlow,
            center: const Alignment(-0.85, -1),
            radius: 1.1,
          ),
          _Glow(
            color: bottomGlow,
            center: const Alignment(0.9, 1),
            radius: 1.2,
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Halo radial unique qui s'estompe vers la transparence.
class _Glow extends StatelessWidget {
  const _Glow({
    required this.color,
    required this.center,
    required this.radius,
  });

  final Color color;
  final Alignment center;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}
