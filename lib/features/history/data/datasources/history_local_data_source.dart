import "../models/index.dart";

/// Contrat d'accès local à l'historique des sessions de dictée.
abstract class HistoryLocalDataSource {
  Future<void> save(TranscriptionSessionModel session);

  Future<List<TranscriptionSessionModel>> getAll({
    int offset = 0,
    int limit = 50,
  });

  Future<TranscriptionSessionModel?> getByUid(String uid);

  Future<void> delete(String uid);

  Future<void> clear();
}
