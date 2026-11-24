import "package:eloquent/features/dictation/data/services/word_diff.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("wordDiff", () {
    test("marque tout le texte identique comme conservé", () {
      // Arrange / Act
      final segments = wordDiff("bonjour le monde", "bonjour le monde");

      // Assert
      expect(segments, const [DiffSegment("bonjour le monde", DiffOp.kept)]);
    });

    test("marque un mot inséré comme ajouté", () {
      // Arrange / Act
      final segments = wordDiff("bonjour monde", "bonjour le monde");

      // Assert
      expect(segments, const [
        DiffSegment("bonjour", DiffOp.kept),
        DiffSegment("le", DiffOp.added),
        DiffSegment("monde", DiffOp.kept),
      ]);
    });

    test("marque un mot retiré comme supprimé", () {
      // Arrange / Act
      final segments = wordDiff("euh bonjour le monde", "bonjour le monde");

      // Assert
      expect(segments, const [
        DiffSegment("euh", DiffOp.removed),
        DiffSegment("bonjour le monde", DiffOp.kept),
      ]);
    });

    test("un changement de casse est une suppression puis un ajout", () {
      // Arrange / Act
      final segments = wordDiff("eloquent", "Eloquent");

      // Assert
      expect(segments, const [
        DiffSegment("eloquent", DiffOp.removed),
        DiffSegment("Eloquent", DiffOp.added),
      ]);
    });

    test("fusionne les mots contigus de même opération", () {
      // Arrange / Act
      final segments = wordDiff("a b c", "a x y c");

      // Assert
      expect(segments, const [
        DiffSegment("a", DiffOp.kept),
        DiffSegment("b", DiffOp.removed),
        DiffSegment("x y", DiffOp.added),
        DiffSegment("c", DiffOp.kept),
      ]);
    });

    test("ignore les espaces surnuméraires", () {
      // Arrange / Act
      final segments = wordDiff("  bonjour   monde  ", "bonjour monde");

      // Assert
      expect(segments, const [DiffSegment("bonjour monde", DiffOp.kept)]);
    });

    test("texte brut vide : tout est ajouté", () {
      // Arrange / Act
      final segments = wordDiff("", "bonjour monde");

      // Assert
      expect(segments, const [DiffSegment("bonjour monde", DiffOp.added)]);
    });
  });
}
