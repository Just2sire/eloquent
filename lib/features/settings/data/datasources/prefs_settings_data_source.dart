import "../../../../core/errors/app_error.dart";
import "../../../../shared/data/repositories/storage_repository_impl.dart";
import "../../../../shared/domain/entities/storage_key.dart";
import "settings_local_data_source.dart";

/// Implémentation des réglages adossée aux préférences partagées.
class PrefsSettingsDataSource implements SettingsLocalDataSource {
  const PrefsSettingsDataSource(this._storage);

  final StorageRepositoryImpl _storage;

  @override
  Future<Map<String, dynamic>?> read() async {
    try {
      return await _storage.readJson(StorageKey.appSettingsJson);
    } catch (error) {
      throw SettingsPersistenceError("Failed to read settings: $error");
    }
  }

  @override
  Future<void> write(Map<String, dynamic> values) async {
    try {
      await _storage.writeJson(StorageKey.appSettingsJson, values);
    } catch (error) {
      throw SettingsPersistenceError("Failed to write settings: $error");
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(StorageKey.appSettingsJson);
    } catch (error) {
      throw SettingsPersistenceError("Failed to clear settings: $error");
    }
  }
}
