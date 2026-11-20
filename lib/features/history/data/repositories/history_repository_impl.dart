import "package:uuid/uuid.dart";

import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";
import "../datasources/index.dart";
import "../models/index.dart";

/// Implémentation du repository d'historique adossée à Isar.
class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._local);

  static const _uuid = Uuid();

  final HistoryLocalDataSource _local;

  @override
  Future<void> save(TranscriptionSession session) async {
    final model = session.toModel();

    if (model.uid.isEmpty) {
      model.uid = _uuid.v4();
    }

    // Réutilise l'identifiant interne pour mettre à jour une session
    // existante plutôt que d'en créer une seconde.
    final existing = await _local.getByUid(model.uid);
    if (existing != null) {
      model.id = existing.id;
    }

    await _local.save(model);
  }

  @override
  Future<List<TranscriptionSession>> getSessions({
    int offset = 0,
    int limit = 50,
  }) async {
    final models = await _local.getAll(offset: offset, limit: limit);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<TranscriptionSession?> getSession(String uid) async {
    final model = await _local.getByUid(uid);
    return model?.toEntity();
  }

  @override
  Future<void> deleteSession(String uid) => _local.delete(uid);

  @override
  Future<void> clear() => _local.clear();
}
