/// Fragment de transcription émis pendant une dictée.
///
/// `text` porte l'hypothèse courante complète, pas seulement les mots ajoutés :
/// l'écran de dictée remplace son texte à chaque fragment, il ne le concatène
/// pas. `isFinal` marque le dernier fragment, quand le flux s'arrête.
class AsrChunk {
  const AsrChunk({required this.text, this.isFinal = false});

  final String text;
  final bool isFinal;
}
