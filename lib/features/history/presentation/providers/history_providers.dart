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
}

/// Session isolée, chargée depuis la base pour la page de détail.
@riverpod
Future<TranscriptionSession?> historySession(Ref ref, String uid) {
  return ref.watch(historyRepositoryProvider).getSession(uid);
}
