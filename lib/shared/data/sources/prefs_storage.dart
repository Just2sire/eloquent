import "package:shared_preferences/shared_preferences.dart";

import "../../../core/configs/env.dart";
import "../../domain/repositories/storage_repository.dart";

/// Stockage non sensible, adossé aux préférences partagées.
///
/// Les clés sont préfixées par l'environnement (`Env.storagePrefix`) afin que
/// les builds de développement, de préversion et de production ne partagent
/// aucune donnée sur un même appareil.
class PrefsStorage implements StorageRepository {
  const PrefsStorage(this._prefs);
  final SharedPreferences _prefs;

  @override
  Future<void> write(String key, String value) =>
      _prefs.setString(Env.scopedKey(key), value);

  @override
  Future<String?> read(String key) async =>
      _prefs.getString(Env.scopedKey(key));

  @override
  Future<void> delete(String key) async =>
      _prefs.remove(Env.scopedKey(key));

  @override
  Future<void> clear() async {
    final keys = _prefs
        .getKeys()
        .where((key) => key.startsWith(Env.storagePrefix))
        .toList();

    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  Future<Map<String, String>> readAll() async {
    return Map.fromEntries(
      _prefs
          .getKeys()
          .where((key) => key.startsWith(Env.storagePrefix))
          .map((k) => MapEntry(k, _prefs.getString(k) ?? ""))
          .where((e) => e.value.isNotEmpty),
    );
  }
}
