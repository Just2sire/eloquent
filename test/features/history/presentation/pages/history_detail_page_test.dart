import "dart:async";

import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/history/domain/entities/index.dart";
import "package:eloquent/features/history/domain/repositories/index.dart";
import "package:eloquent/features/history/presentation/pages/history_detail_page.dart";
import "package:eloquent/features/history/presentation/providers/history_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("le détail affiche le texte nettoyé et le texte brut", (
    tester,
  ) async {
    // Arrange
    await _pumpDetail(tester, session: _session());

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Bonjour le monde."), findsOneWidget);
    expect(find.text("bonjour le monde"), findsOneWidget);
    expect(find.text("Texte brut"), findsOneWidget);
  });

  testWidgets("copier place le texte nettoyé dans le presse-papiers", (
    tester,
  ) async {
    // Arrange
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == "Clipboard.setData") {
          copied = (call.arguments as Map)["text"] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpDetail(tester, session: _session());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Copier"));
    await tester.pumpAndSettle();

    // Assert
    expect(copied, "Bonjour le monde.");
    expect(find.text("Texte copié"), findsOneWidget);
  });

  testWidgets("supprimer demande confirmation puis revient à la liste", (
    tester,
  ) async {
    // Arrange
    final history = _StubHistory();
    await _pumpDetail(tester, session: _session(), history: history);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Supprimer"));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, "Annuler"));
    await tester.pumpAndSettle();

    // Assert
    expect(history.deleted, isEmpty);
    expect(find.text("Texte nettoyé"), findsOneWidget);
  });

  testWidgets("confirmer la suppression revient à la liste", (tester) async {
    // Arrange
    final history = _StubHistory();
    await _pumpDetail(tester, session: _session(), history: history);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Supprimer"));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, "Supprimer"));
    await tester.pumpAndSettle();

    // Assert
    expect(history.deleted, ["session-1"]);
    expect(find.text("liste"), findsOneWidget);
  });

  testWidgets("une session absente affiche un message", (tester) async {
    // Arrange
    await _pumpDetail(tester);

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Cette session n'existe plus."), findsOneWidget);
  });
}

TranscriptionSession _session() {
  return TranscriptionSession(
    uid: "session-1",
    createdAt: DateTime(2026, 11, 23, 14, 32),
    language: DictationLanguage.fr,
    rawText: "bonjour le monde",
    cleanedText: "Bonjour le monde.",
    wordCount: 3,
    durationSeconds: 42,
    wpm: 90,
  );
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  TranscriptionSession? session,
  _StubHistory? history,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final navigator = GoRouter(
    initialLocation: "/history",
    routes: [
      GoRoute(
        path: "/history",
        builder: (context, state) => const Scaffold(body: Text("liste")),
      ),
      GoRoute(
        path: "/history/:id",
        builder: (context, state) => HistoryDetailPage(
          uid: state.pathParameters["id"] ?? "",
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        historyRepositoryProvider.overrideWithValue(
          _FakeHistoryRepository(session),
        ),
        historyProvider.overrideWith(() => history ?? _StubHistory()),
      ],
      child: MaterialApp.router(
        locale: const Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerConfig: navigator,
      ),
    ),
  );
  await tester.pumpAndSettle();

  // Le détail est empilé depuis la liste, comme lors d'un appui réel.
  unawaited(navigator.push("/history/session-1"));
  await tester.pumpAndSettle();
}

class _FakeHistoryRepository implements HistoryRepository {
  _FakeHistoryRepository(this.session);

  final TranscriptionSession? session;

  @override
  Future<void> save(TranscriptionSession session) async {}

  @override
  Future<List<TranscriptionSession>> getSessions({
    int offset = 0,
    int limit = 50,
  }) async {
    final stored = session;
    return stored == null ? [] : [stored];
  }

  @override
  Future<TranscriptionSession?> getSession(String uid) async => session;

  @override
  Future<void> deleteSession(String uid) async {}

  @override
  Future<void> clear() async {}
}

/// Notifier d'historique qui enregistre les suppressions.
class _StubHistory extends History {
  final List<String> deleted = [];

  @override
  Future<List<TranscriptionSession>> build() async => [];

  @override
  Future<void> delete(String uid) async {
    deleted.add(uid);
    state = const AsyncData<List<TranscriptionSession>>([]);
  }
}
