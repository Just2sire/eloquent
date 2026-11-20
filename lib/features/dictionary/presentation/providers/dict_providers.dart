import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../shared/presentation/providers/isar_provider.dart";
import "../../data/datasources/index.dart";
import "../../data/repositories/dict_repository_impl.dart";
import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";

part "dict_providers.g.dart";

/// Source de données Isar du dictionnaire.
@Riverpod(keepAlive: true)
DictLocalDataSource dictLocalDataSource(Ref ref) {
  return IsarDictDataSource(ref.watch(isarProvider));
}

/// Repository d'accès au dictionnaire personnalisé.
@Riverpod(keepAlive: true)
DictRepository dictRepository(Ref ref) {
  return DictRepositoryImpl(ref.watch(dictLocalDataSourceProvider));
}

/// Mots personnalisés, triés alphabétiquement.
@Riverpod(keepAlive: true)
class Dict extends _$Dict {
  @override
  Future<List<DictEntry>> build() {
    return ref.watch(dictRepositoryProvider).getEntries();
  }

  /// Ajoute un mot après nettoyage des espaces superflus.
  Future<void> add(String word, {String? phonetic, String? category}) async {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(dictRepositoryProvider);
      await repository.add(
        DictEntry(
          word: trimmed,
          phonetic: phonetic,
          category: category,
          addedAt: DateTime.now(),
        ),
      );
      return repository.getEntries();
    });
  }

  /// Supprime un mot puis rafraîchit la liste.
  Future<void> delete(int id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(dictRepositoryProvider);
      await repository.deleteEntry(id);
      return repository.getEntries();
    });
  }
}

/// Mots bruts à injecter dans les prompts LLM.
@Riverpod(keepAlive: true)
List<String> customWords(Ref ref) {
  final entries = ref.watch(dictProvider).value ?? const <DictEntry>[];
  return entries.map((entry) => entry.word).toList(growable: false);
}
