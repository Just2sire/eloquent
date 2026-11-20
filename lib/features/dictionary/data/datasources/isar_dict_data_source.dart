import "package:isar_community/isar.dart";

import "../../../../core/errors/app_error.dart";
import "../models/index.dart";
import "dict_local_data_source.dart";

/// Implémentation Isar du dictionnaire personnalisé.
class IsarDictDataSource implements DictLocalDataSource {
  const IsarDictDataSource(this._isar);

  final Isar _isar;

  @override
  Future<void> save(DictEntryModel entry) async {
    try {
      await _isar.writeTxn(() => _isar.dictEntryModels.put(entry));
    } catch (error) {
      throw DatabaseError("Failed to save dictionary entry: $error");
    }
  }

  @override
  Future<List<DictEntryModel>> getAll() async {
    try {
      return await _isar.dictEntryModels.where().sortByWord().findAll();
    } catch (error) {
      throw DatabaseError("Failed to read dictionary: $error");
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _isar.writeTxn(() => _isar.dictEntryModels.delete(id));
    } catch (error) {
      throw DatabaseError("Failed to delete dictionary entry: $error");
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _isar.writeTxn(() => _isar.dictEntryModels.clear());
    } catch (error) {
      throw DatabaseError("Failed to clear dictionary: $error");
    }
  }
}
