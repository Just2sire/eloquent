import "package:isar_community/isar.dart";

import "../../domain/entities/index.dart";

part "dict_entry_model.g.dart";

/// Représentation Isar d'un mot du dictionnaire personnalisé.
@collection
class DictEntryModel {
  Id id = Isar.autoIncrement;

  @Index(caseSensitive: false)
  late String word;

  String? phonetic;
  String? category;

  late DateTime addedAt;
}

/// Conversion du modèle Isar vers l'entité domaine.
extension DictEntryModelMapper on DictEntryModel {
  DictEntry toEntity() {
    return DictEntry(
      id: id,
      word: word,
      phonetic: phonetic,
      category: category,
      addedAt: addedAt,
    );
  }
}

/// Conversion de l'entité domaine vers le modèle Isar.
extension DictEntryEntityMapper on DictEntry {
  DictEntryModel toModel() {
    return DictEntryModel()
      ..id = id ?? Isar.autoIncrement
      ..word = word
      ..phonetic = phonetic
      ..category = category
      ..addedAt = addedAt;
  }
}
