import "../models/index.dart";

/// Contrat d'accès local au dictionnaire personnalisé.
abstract class DictLocalDataSource {
  Future<void> save(DictEntryModel entry);

  Future<List<DictEntryModel>> getAll();

  Future<void> delete(int id);

  Future<void> clear();
}
