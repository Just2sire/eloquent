import "dart:async";

import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/history/domain/entities/index.dart";
import "package:eloquent/features/history/presentation/pages/history_page.dart";
import "package:eloquent/features/history/presentation/providers/history_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("l'historique vide invite à dicter", (tester) async {
    // Arrange
    await _pumpPage(tester, history: _StubHistory([]));

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Aucune dictée enregistrée"), findsOneWidget);
  });

  testWidgets("une session affiche son aperçu et ses statistiques", (
    tester,
  ) async {
    // Arrange
    await _pumpPage(tester, history: _StubHistory([_session()]));

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Bonjour le monde."), findsOneWidget);
    expect(find.text("3 mots"), findsOneWidget);
  });

  testWidgets("glisser une session la supprime", (tester) async {
    // Arrange
    final history = _StubHistory([_session()]);
    await _pumpPage(tester, history: history);
    await tester.pumpAndSettle();

    // Act
    await tester.drag(find.text("Bonjour le monde."), const Offset(-500, 0));
    await tester.pumpAndSettle();

    // Assert
    expect(history.deleted, ["session-1"]);
    expect(find.text("Session supprimée"), findsOneWidget);
  });

  testWidgets("appuyer sur une session ouvre son détail", (tester) async {
    // Arrange
    await _pumpPage(tester, history: _StubHistory([_session()]));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Bonjour le monde."));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("détail session-1"), findsOneWidget);
  });

  testWidgets("un échec de chargement propose de réessayer", (tester) async {
    // Arrange
    final history = _StubHistory([], error: const DatabaseError("boom"));
    await _pumpPage(tester, history: history);
    await tester.pumpAndSettle();
    expect(find.text("Impossible de charger l'historique."), findsOneWidget);

    // Act
    await tester.tap(find.text("Réessayer"));
    await tester.pumpAndSettle();

    // Assert
    expect(history.refreshCount, 1);
  });

  testWidgets("le chargement affiche un indicateur", (tester) async {
    // Arrange
    await _pumpPage(tester, history: _PendingHistory());

    // Act
    await tester.pump();

    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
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

Future<void> _pumpPage(
  WidgetTester tester, {
  required History history,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final navigator = GoRouter(
    initialLocation: "/history",
    routes: [
      GoRoute(path: "/history", builder: (context, state) => const HistoryPage()),
      GoRoute(
        path: "/history/:id",
        builder: (context, state) => Scaffold(
          body: Center(child: Text("détail ${state.pathParameters["id"]}")),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [historyProvider.overrideWith(() => history)],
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
}

/// Notifier d'historique piloté par le test, sans Isar.
class _StubHistory extends History {
  _StubHistory(this.sessions, {this.error});

  final List<TranscriptionSession> sessions;
  final AppError? error;

  final List<String> deleted = [];
  int refreshCount = 0;

  @override
  Future<List<TranscriptionSession>> build() async {
    final failure = error;
    if (failure != null) throw failure;
    return List.of(sessions);
  }

  @override
  Future<void> refresh() async {
    refreshCount++;
    state = AsyncData(List.of(sessions));
  }

  @override
  Future<void> delete(String uid) async {
    deleted.add(uid);
    sessions.removeWhere((session) => session.uid == uid);
    state = AsyncData(List.of(sessions));
  }
}

/// Notifier dont le chargement ne se termine jamais.
class _PendingHistory extends History {
  @override
  Future<List<TranscriptionSession>> build() {
    return Completer<List<TranscriptionSession>>().future;
  }
}
