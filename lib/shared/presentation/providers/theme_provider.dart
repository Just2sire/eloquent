import "package:material_ui/material_ui.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/configs/env.dart";
import "../../../core/theme/app_theme.dart";
import "../../domain/entities/storage_key.dart";
import "storage_providers.dart";

part "theme_provider.g.dart";

/// Mode de thème actif, persisté sur l'appareil.
///
/// Le choix de l'élève survit au redémarrage de l'application.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final stored = prefs.getString(Env.scopedKey(StorageKey.themeMode.name));

    return _modeFrom(stored);
  }

  /// Change le mode de thème et le persiste.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final storage = ref.read(storageServiceProvider);
    await storage.write(StorageKey.themeMode, mode.name);
  }

  /// Passe au mode de thème suivant : système → clair → sombre → système.
  Future<void> toggleTheme() => setThemeMode(_nextMode(state));

  /// Retrouve le mode correspondant à une valeur persistée.
  ThemeMode _modeFrom(String? stored) {
    for (final mode in ThemeMode.values) {
      if (mode.name == stored) return mode;
    }

    return ThemeMode.system;
  }

  /// Mode suivant dans le cycle système → clair → sombre → système.
  ThemeMode _nextMode(ThemeMode current) => switch (current) {
    ThemeMode.system => ThemeMode.light,
    ThemeMode.light => ThemeMode.dark,
    ThemeMode.dark => ThemeMode.system,
  };
}

/// Thème clair de l'application.
@Riverpod(keepAlive: true)
ThemeData lightTheme(Ref ref) => AppTheme.lightTheme;

/// Thème sombre de l'application.
@Riverpod(keepAlive: true)
ThemeData darkTheme(Ref ref) => AppTheme.darkTheme;
