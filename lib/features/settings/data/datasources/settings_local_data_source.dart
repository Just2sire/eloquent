/// Contrat d'accès local aux réglages persistés.
abstract class SettingsLocalDataSource {
  Future<Map<String, dynamic>?> read();

  Future<void> write(Map<String, dynamic> values);

  Future<void> clear();
}
