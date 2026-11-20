import "package:material_ui/material_ui.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/configs/env.dart";
import "../../domain/entities/storage_key.dart";
import "storage_providers.dart";

part "locale_provider.g.dart";

/// Locale active de l'application, persistée dans les préférences partagées.
///
/// Défaut : `fr`. Langues supportées : `fr`, `en`.
@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  static const _supportedCodes = ["fr", "en"];

  @override
  Locale build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final code =
        prefs.getString(Env.scopedKey(StorageKey.locale.name)) ?? "fr";
    final resolved = _supportedCodes.contains(code) ? code : "fr";
    return Locale(resolved);
  }

  /// Change et persiste la locale.
  Future<void> setLocale(Locale locale) async {
    final storage = ref.read(storageServiceProvider);
    await storage.write(StorageKey.locale, locale.languageCode);
    state = locale;
  }
}
