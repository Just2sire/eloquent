import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../shared/presentation/providers/isar_provider.dart";
import "../../data/datasources/index.dart";
import "../../data/repositories/history_repository_impl.dart";
import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";

part "history_providers.g.dart";

/// Source de données Isar de l'historique.
@Riverpod(keepAlive: true)
HistoryLocalDataSource historyLocalDataSource(Ref ref) {
  return IsarHistoryDataSource(ref.watch(isarProvider));
}

/// Repository d'accès à l'historique des dictées.
@Riverpod(keepAlive: true)
HistoryRepository historyRepository(Ref ref) {
  return HistoryRepositoryImpl(ref.watch(historyLocalDataSourceProvider));
}

/// Sessions de dictée, de la plus récente à la plus ancienne.
@Riverpod(keepAlive: true)
class History extends _$History {
  @override
  Future<List<TranscriptionSession>> build() {
    return ref.watch(historyRepositoryProvider).getSessions();
  }

  /// Recharge la liste depuis la base locale.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(historyRepositoryProvider).getSessions(),
    );
  }

  /// Supprime une session puis rafraîchit la liste.
  Future<void> delete(String uid) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(historyRepositoryProvider);
      await repository.deleteSession(uid);
      return repository.getSessions();
    });
  }

  /// Met à jour les étiquettes d'une session et rafraîchit la liste.
  Future<void> setTags(String uid, List<String> tags) async {
    final repository = ref.read(historyRepositoryProvider);
    final session = await repository.getSession(uid);
    if (session == null) return;
    await repository.save(
      TranscriptionSession(
        uid: session.uid,
        createdAt: session.createdAt,
        language: session.language,
        rawText: session.rawText,
        cleanedText: session.cleanedText,
        wordCount: session.wordCount,
        durationSeconds: session.durationSeconds,
        wpm: session.wpm,
        title: session.title,
        tags: tags,
        lastTransformResult: session.lastTransformResult,
        lastTransformType: session.lastTransformType,
      ),
    );
    await refresh();
  }
}

/// Requête de recherche courante dans l'historique.
@Riverpod(keepAlive: true)
class HistorySearchQuery extends _$HistorySearchQuery {
  @override
  String build() => "";

  String get query => state;

  set query(String value) => state = value;

  void clear() => state = "";
}

/// Sessions filtrées par la requête de recherche.
@Riverpod(keepAlive: true)
List<TranscriptionSession> filteredSessions(Ref ref) {
  final all = ref.watch(historyProvider).asData?.value;
  final sessions = all ?? const <TranscriptionSession>[];
  final query =
      ref.watch(historySearchQueryProvider).trim().toLowerCase();

  if (query.isEmpty) return sessions;

  return sessions.where((s) {
    final titleMatch = (s.title ?? "").toLowerCase().contains(query);
    final textMatch = s.cleanedText.toLowerCase().contains(query);
    return titleMatch || textMatch;
  }).toList(growable: false);
}

/// Session isolée pour la page de détail ; se rafraîchit avec l'historique.
@riverpod
Future<TranscriptionSession?> historySession(Ref ref, String uid) {
  ref.watch(historyProvider);
  return ref.watch(historyRepositoryProvider).getSession(uid);
}
