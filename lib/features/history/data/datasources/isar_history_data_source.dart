import "package:isar_community/isar.dart";

import "../../../../core/errors/app_error.dart";
import "../models/index.dart";
import "history_local_data_source.dart";

/// Implémentation Isar de l'historique des sessions de dictée.
class IsarHistoryDataSource implements HistoryLocalDataSource {
  const IsarHistoryDataSource(this._isar);

  final Isar _isar;

  @override
  Future<void> save(TranscriptionSessionModel session) async {
    try {
      await _isar.writeTxn(() => _isar.transcriptionSessionModels.put(session));
    } catch (error) {
      throw DatabaseError("Failed to save session: $error");
    }
  }

  @override
  Future<List<TranscriptionSessionModel>> getAll({
    int offset = 0,
    int limit = 50,
  }) async {
    try {
      return await _isar.transcriptionSessionModels
          .where()
          .sortByCreatedAtDesc()
          .offset(offset)
          .limit(limit)
          .findAll();
    } catch (error) {
      throw DatabaseError("Failed to read history: $error");
    }
  }

  @override
  Future<TranscriptionSessionModel?> getByUid(String uid) async {
    try {
      return await _isar.transcriptionSessionModels
          .where()
          .uidEqualTo(uid)
          .findFirst();
    } catch (error) {
      throw DatabaseError("Failed to read session $uid: $error");
    }
  }

  @override
  Future<void> delete(String uid) async {
    try {
      await _isar.writeTxn(() async {
        final session = await _isar.transcriptionSessionModels
            .where()
            .uidEqualTo(uid)
            .findFirst();

        if (session != null) {
          await _isar.transcriptionSessionModels.delete(session.id);
        }
      });
    } catch (error) {
      throw DatabaseError("Failed to delete session $uid: $error");
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _isar.writeTxn(() => _isar.transcriptionSessionModels.clear());
    } catch (error) {
      throw DatabaseError("Failed to clear history: $error");
    }
  }
}
