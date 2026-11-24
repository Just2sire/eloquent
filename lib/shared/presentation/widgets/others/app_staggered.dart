import "package:material_ui/material_ui.dart";

import "app_fade_slide_in.dart";

/// Intervalle par défaut entre deux entrées en cascade.
const Duration kStaggerInterval = Duration(milliseconds: 60);

/// Colonne dont les enfants entrent en cascade (chacun un peu après le
/// précédent), via [AppFadeSlideIn].
class AppStaggered extends StatelessWidget {
  const AppStaggered({
    required this.children,
    super.key,
    this.interval = kStaggerInterval,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.min,
  });

  final List<Widget> children;
  final Duration interval;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: [
        for (var i = 0; i < children.length; i++)
          AppFadeSlideIn(delay: interval * i, child: children[i]),
      ],
    );
  }
}
