import "package:eloquent/features/dictionary/data/models/index.dart";
import "package:eloquent/features/dictionary/domain/entities/index.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("un mot du dictionnaire survit à l'aller-retour Isar", () {
    final addedAt = DateTime(2026, 11, 20, 11);
    final entity = DictEntry(
      id: 7,
      word: "Kossi",
      phonetic: "ko-si",
      category: "prénom",
      addedAt: addedAt,
    );

    final roundTrip = entity.toModel().toEntity();

    expect(roundTrip.word, "Kossi");
    expect(roundTrip.phonetic, "ko-si");
    expect(roundTrip.category, "prénom");
    expect(roundTrip.addedAt, addedAt);
    expect(roundTrip.id, 7);
  });
}
