/// Mot ou terme propre ajouté par l'utilisateur.
class DictEntry {
  const DictEntry({
    required this.word,
    required this.addedAt,
    this.id,
    this.phonetic,
    this.category,
  });

  final int? id;
  final String word;
  final String? phonetic;
  final String? category;
  final DateTime addedAt;
}
