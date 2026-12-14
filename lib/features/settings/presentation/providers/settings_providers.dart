import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../shared/presentation/providers/storage_providers.dart";
import "../../../ai/domain/enums/index.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../data/datasources/index.dart";
import "../../data/repositories/settings_repository_impl.dart";
import "../../domain/entities/index.dart";
import "../../domain/repositories/index.dart";

part "settings_providers.g.dart";

/// Source de données des réglages, adossée aux préférences partagées.
@Riverpod(keepAlive: true)
SettingsLocalDataSource settingsLocalDataSource(Ref ref) {
  return PrefsSettingsDataSource(ref.watch(storageServiceProvider));
}

/// Repository d'accès aux réglages de l'application.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider));
}

/// Réglages de l'application, chargés depuis le stockage local.
@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  @override
  Future<AppSettings> build() {
    return ref.watch(settingsRepositoryProvider).load();
  }

  /// Remplace les réglages courants et les persiste.
  Future<void> _persist(AppSettings settings) async {
    state = await AsyncValue.guard(() async {
      await ref.read(settingsRepositoryProvider).save(settings);
      return settings;
    });
  }

  /// Change le palier matériel utilisé pour choisir les modèles.
  Future<void> setTier(DeviceTier tier) {
    return _persist(_current.copyWith(tier: tier));
  }

  /// Change la langue de dictée.
  Future<void> setAsrLanguage(DictationLanguage language) {
    return _persist(_current.copyWith(asrLanguage: language));
  }

  /// Change la stratégie de modèles (un modèle polyvalent ou deux dédiés).
  Future<void> setModelStrategy(ModelStrategy strategy) {
    return _persist(_current.copyWith(modelStrategy: strategy));
  }

  /// Active ou coupe le nettoyage LLM automatique.
  Future<void> setAutoClean(bool enabled) {
    return _persist(_current.copyWith(autoClean: enabled));
  }

  /// Change le délai de déchargement du LLM après inactivité.
  Future<void> setInactivityUnloadMinutes(int minutes) {
    return _persist(_current.copyWith(inactivityUnloadMinutes: minutes));
  }

  /// Active ou coupe le mode cloud, désactivé par défaut.
  Future<void> setCloudModeEnabled(bool enabled) {
    return _persist(_current.copyWith(cloudModeEnabled: enabled));
  }

  /// Change le profil de dictée.
  Future<void> setDictationProfile(DictationProfile profile) {
    return _persist(_current.copyWith(dictationProfile: profile));
  }

  /// Marque le premier lancement comme terminé.
  Future<void> completeFirstLaunch() {
    return _persist(_current.copyWith(isFirstLaunch: false));
  }

  /// Rétablit les réglages par défaut.
  Future<void> reset() async {
    state = await AsyncValue.guard(() async {
      await ref.read(settingsRepositoryProvider).reset();
      return const AppSettings();
    });
  }

  AppSettings get _current => state.value ?? const AppSettings();
}

/// Réglages courants, ou valeurs par défaut pendant le chargement.
@Riverpod(keepAlive: true)
AppSettings currentSettings(Ref ref) {
  return ref.watch(settingsProvider).value ?? const AppSettings();
}
