import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";
import "../datasources/index.dart";
import "../models/index.dart";

/// Implémentation du repository du dictionnaire adossée à Isar.
class DictRepositoryImpl implements DictRepository {
  DictRepositoryImpl(this._local);

  final DictLocalDataSource _local;

  @override
  Future<void> add(DictEntry entry) => _local.save(entry.toModel());

  @override
  Future<List<DictEntry>> getEntries() async {
    final models = await _local.getAll();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<void> deleteEntry(int id) => _local.delete(id);

  @override
  Future<void> clear() => _local.clear();
}
