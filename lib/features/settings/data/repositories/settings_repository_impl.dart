import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";
import "../datasources/index.dart";
import "../models/index.dart";

/// Implémentation du repository de réglages adossée aux préférences locales.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<AppSettings> load() async {
    final values = await _local.read();
    if (values == null) return const AppSettings();

    return AppSettingsModel.fromJson(values).toEntity();
  }

  @override
  Future<void> save(AppSettings settings) {
    return _local.write(settings.toModel().toJson());
  }

  @override
  Future<void> reset() => _local.clear();
}
