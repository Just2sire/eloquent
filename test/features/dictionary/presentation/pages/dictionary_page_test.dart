import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/dictionary/domain/entities/index.dart";
import "package:eloquent/features/dictionary/presentation/pages/dictionary_page.dart";
import "package:eloquent/features/dictionary/presentation/providers/dict_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("un dictionnaire vide invite à ajouter des mots", (tester) async {
    // Arrange
    await _pumpPage(tester, dict: _StubDict([]));

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Aucun mot pour l'instant"), findsOneWidget);
  });

  testWidgets("la liste affiche les mots enregistrés", (tester) async {
    // Arrange
    await _pumpPage(tester, dict: _StubDict([_entry("Kossi", id: 1)]));

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Kossi"), findsOneWidget);
  });

  testWidgets("ajouter un mot appelle le provider", (tester) async {
    // Arrange
    final dict = _StubDict([]);
    await _pumpPage(tester, dict: dict);
    await tester.pumpAndSettle();

    // Act
    await tester.enterText(find.byType(TextField), "LoRA");
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();

    // Assert
    expect(dict.added, ["LoRA"]);
  });

  testWidgets("supprimer un mot appelle le provider", (tester) async {
    // Arrange
    final dict = _StubDict([_entry("Kossi", id: 7)]);
    await _pumpPage(tester, dict: dict);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pump();

    // Assert
    expect(dict.deleted, [7]);
    expect(find.text("Mot supprimé"), findsOneWidget);
  });

  testWidgets("un échec de chargement propose de réessayer", (tester) async {
    // Arrange
    await _pumpPage(
      tester,
      dict: _StubDict([], error: const DatabaseError("boom")),
    );

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Impossible de charger le dictionnaire."), findsOneWidget);
    expect(find.text("Réessayer"), findsOneWidget);
  });

  testWidgets("la catégorie d'un mot s'affiche en chip", (tester) async {
    // Arrange / Act
    await _pumpPage(
      tester,
      dict: _StubDict([_entry("LiteRT", id: 1, category: "Projects")]),
    );
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Projects"), findsOneWidget);
  });

  testWidgets("taper un mot ouvre la feuille de catégorie", (tester) async {
    // Arrange
    await _pumpPage(tester, dict: _StubDict([_entry("Kossi", id: 1)]));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Kossi"));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Catégorie"), findsOneWidget);
  });

  testWidgets("« Aucune catégorie » appelle setCategory", (tester) async {
    // Arrange
    final dict = _StubDict([_entry("LiteRT", id: 5, category: "Projects")]);
    await _pumpPage(tester, dict: dict);
    await tester.pumpAndSettle();
    await tester.tap(find.text("LiteRT"));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Aucune catégorie"));
    await tester.pumpAndSettle();

    // Assert
    expect(dict.categorized, [(5, null)]);
  });

  testWidgets("l'onglet Collections groupe les mots par catégorie", (
    tester,
  ) async {
    // Arrange
    await _pumpPage(
      tester,
      dict: _StubDict([_entry("LiteRT", id: 1, category: "Projects")]),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Collections"));
    await tester.pumpAndSettle();

    // Assert : l'en-tête de groupe et le mot apparaissent dans l'onglet.
    expect(find.text("LiteRT"), findsOneWidget);
    expect(find.text("Projects"), findsWidgets);
  });
}

DictEntry _entry(String word, {int? id, String? category}) {
  return DictEntry(
    word: word,
    id: id,
    category: category,
    addedAt: DateTime(2026),
  );
}

Future<void> _pumpPage(WidgetTester tester, {required _StubDict dict}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [dictProvider.overrideWith(() => dict)],
      child: const MaterialApp(
        locale: Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: DictionaryPage(),
      ),
    ),
  );
}

/// Notifier de dictionnaire piloté par le test, sans Isar.
class _StubDict extends Dict {
  _StubDict(this.entries, {this.error});

  final List<DictEntry> entries;
  final AppError? error;

  final List<String> added = [];
  final List<int> deleted = [];
  final List<(int?, String?)> categorized = [];

  @override
  Future<List<DictEntry>> build() async {
    final failure = error;
    if (failure != null) throw failure;
    return List.of(entries);
  }

  @override
  Future<void> add(String word, {String? phonetic, String? category}) async {
    added.add(word);
  }

  @override
  Future<void> delete(int id) async {
    deleted.add(id);
  }

  @override
  Future<void> setCategory(DictEntry entry, String? category) async {
    categorized.add((entry.id, category));
  }
}
