import "../entities/index.dart";

/// Contrat de persistance de l'historique des dictées.
abstract class HistoryRepository {
  Future<void> save(TranscriptionSession session);

  Future<List<TranscriptionSession>> getSessions({
    int offset = 0,
    int limit = 50,
  });

  Future<TranscriptionSession?> getSession(String uid);

  Future<void> deleteSession(String uid);

  Future<void> clear();
}
