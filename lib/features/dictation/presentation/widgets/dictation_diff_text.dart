import "package:material_ui/material_ui.dart";

import "../../../../core/theme/app_colors.dart";
import "../../data/services/word_diff.dart";

/// Affiche le diff mot-à-mot entre le texte brut et le texte nettoyé.
///
/// Le texte ajouté est surligné en vert, le texte retiré est barré en rouge,
/// le reste est rendu normalement.
class DictationDiffText extends StatelessWidget {
  const DictationDiffText({
    required this.raw,
    required this.cleaned,
    super.key,
    this.style,
  });

  final String raw;
  final String cleaned;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base =
        (style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
            .copyWith(height: 1.6);
    final segments = wordDiff(raw, cleaned);

    final spans = <InlineSpan>[
      for (var i = 0; i < segments.length; i++)
        TextSpan(
          text: i == segments.length - 1
              ? segments[i].text
              : "${segments[i].text} ",
          style: _styleFor(context, base, segments[i].op),
        ),
    ];

    return SelectableText.rich(TextSpan(children: spans), style: base);
  }

  TextStyle _styleFor(BuildContext context, TextStyle base, DiffOp op) {
    return switch (op) {
      DiffOp.kept => base,
      DiffOp.added => base.copyWith(
        color: context.diffAdded,
        backgroundColor: context.diffAddedSoft,
      ),
      DiffOp.removed => base.copyWith(
        color: context.diffRemoved,
        decoration: TextDecoration.lineThrough,
        decorationColor: context.diffRemoved,
      ),
    };
  }
}
