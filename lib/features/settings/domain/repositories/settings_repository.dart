import "../entities/index.dart";

/// Contrat de persistance des réglages de l'application.
abstract class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);

  Future<void> reset();
}
