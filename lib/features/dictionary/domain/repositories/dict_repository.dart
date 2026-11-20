import "../entities/index.dart";

/// Contrat de persistance du dictionnaire personnalisé.
abstract class DictRepository {
  Future<void> add(DictEntry entry);

  Future<List<DictEntry>> getEntries();

  Future<void> deleteEntry(int id);

  Future<void> clear();
}
