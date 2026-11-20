# PROGRESS — Eloquent

> Dernière mise à jour : 20 novembre 2026  
> Phase : **Phase 1 — MVP** · Sprint **1.1 — Initialisation projet & architecture**  
> Statut : **en cours** — la couche Isar est terminée et validée.

## Légende

- `[x]` fait et vérifié
- `[ ]` à faire
- `⚠️` écart ou point d'attention à traiter

---

## 1. État global

| Élément | Statut |
|---------|--------|
| Projet Flutter Android initialisé (`com.just2sire.eloquent`) | ✅ |
| Architecture FDD (`core`, `shared`, `features`) | 🟡 partielle |
| Thème Material 3 + polices + accessibilité | ✅ |
| Routing `go_router` (toutes les routes en placeholder) | ✅ |
| Riverpod 3 + code generation | ✅ |
| Stockage clé/valeur (`SharedPreferences`) | ✅ |
| **Base locale Isar (modèles + init + repositories)** | ✅ **terminé cette session** |
| Build APK debug (arm64) | ✅ |
| Hiérarchie d'erreurs `AppError` | ✅ |
| Couche IA (ASR, LLM, ModelManager, downloads) | ⬜ Sprint 1.2 |
| Écrans réels (dictée, historique, dictionnaire, réglages) | ⬜ Sprints 1.3 → 1.6 |

---

## 2. Sprint 1.1 — checklist détaillée

### 2.1 Initialisation

- [x] Projet Flutter Android créé (`--org com.just2sire`, applicationId `com.just2sire.eloquent`)
- [x] `pubspec.yaml` : UI, l10n, routing, Riverpod 3, stockage, deep links, notifications
- [x] Structure `core/` : `configs`, `constants`, `errors`, `extensions`, `routing`, `theme`
- [x] Structure `shared/` : `data/services`, `data/sources`, `data/repositories`, `domain`, `presentation`
- [x] Thème Material You de base (`lib/core/theme/`)
- [x] Tous les fichiers `index.dart` des dossiers créés

### 2.2 Features — état actuel

| Feature | `data` | `domain` | `presentation` |
|---------|--------|----------|----------------|
| `dictation` | ⬜ datasources ASR/LLM | 🟡 enums (`DictationLanguage`, `TransformType`) | ⬜ |
| `history` | ✅ modèles Isar + datasource + repository | ✅ entité + repository abstrait | ✅ providers |
| `dictionary` | ✅ modèles Isar + datasource + repository | ✅ entité + repository abstrait | ✅ providers |
| `ai` | ⬜ | 🟡 enum `DeviceTier` | ⬜ |
| `onboarding` | ⬜ | ⬜ | ⬜ |
| `settings` | ✅ datasource préférences + repository | ✅ entité + repository abstrait | ✅ providers |

### 2.3 Datasources abstraites

- [ ] `ai/data/datasources/model_downloader.dart`
- [ ] `ai/data/datasources/model_manager_data_source.dart`
- [ ] `dictation/data/datasources/asr_data_source.dart`
- [ ] `dictation/data/datasources/llm_data_source.dart`
- [x] `history/data/datasources/history_local_data_source.dart`
- [x] `dictionary/data/datasources/dict_local_data_source.dart`
- [x] `settings/data/datasources/settings_local_data_source.dart`

### 2.4 Repository interfaces

- [ ] `ai/domain/repositories/ai_model_repository.dart`
- [ ] `dictation/domain/repositories/dictation_repository.dart`
- [x] `history/domain/repositories/history_repository.dart`
- [x] `dictionary/domain/repositories/dict_repository.dart`
- [x] `settings/domain/repositories/settings_repository.dart`
- [ ] `onboarding/domain/repositories/onboarding_repository.dart`

### 2.5 Modèles Isar

- [x] `history/data/models/transcription_session_model.dart`
- [x] `dictionary/data/models/dict_entry_model.dart`
- [x] Schémas générés par `isar_community_generator`
- [x] Enregistrement centralisé des collections (`lib/shared/data/sources/isar_database.dart`)

### 2.6 Entités domaine pures

- [x] `history/domain/entities/transcription_session.dart`
- [x] `dictionary/domain/entities/dict_entry.dart`
- [ ] `ai/domain/entities/` (`AiModelConfig`, `AiModelStatus`)
- [x] `ai/domain/enums/device_tier.dart`
- [x] `settings/domain/entities/app_settings.dart`

### 2.7 Providers Riverpod

- [x] `shared/presentation/providers/isar_provider.dart`
- [x] `history/presentation/providers/history_providers.dart`
- [x] `dictionary/presentation/providers/dict_providers.dart`
- [ ] `dictation/presentation/providers/dictation_providers.dart`
- [x] `settings/presentation/providers/settings_providers.dart`
- [ ] `onboarding/presentation/providers/onboarding_providers.dart`
- [ ] `ai/presentation/providers/` (si nécessaire)

### 2.8 Erreurs, routing, démarrage

- [x] `lib/core/errors/app_error.dart` (+ `DatabaseError`, `SettingsPersistenceError`)
- [x] `go_router` configuré avec toutes les routes en placeholder
- [x] Isar ouvert au démarrage et injecté dans `ProviderScope`
- [x] `flutter analyze` : aucune erreur, aucun warning (2 infos préexistantes en l10n)
- [x] `flutter test` : 14 tests, tous verts
- [ ] Lancer l'app sur le device et vérifier le démarrage réel

---

## 3. Dernière session — couche Isar (terminée)

### 3.1 Initialisation de la base

`lib/shared/data/sources/isar_database.dart`

- `kIsarSchemas` centralise les collections enregistrées :
  - `TranscriptionSessionModelSchema`
  - `DictEntryModelSchema`
- `openIsarDatabase()` :
  - retourne l'instance existante via `Isar.getInstance(name)` ;
  - sinon ouvre `Isar.open(kIsarSchemas, directory: ...)` dans
    `getApplicationSupportDirectory()` ;
  - le nom de la base est préfixé par l'environnement (`Env.scopedKey("eloquent")`),
    donc `dev_`, `staging_` et production ne partagent pas leurs données.

`lib/shared/presentation/providers/isar_provider.dart`

- Provider `isarProvider` surchargé dans `main.dart` avec l'instance ouverte.
- Tous les datasources Isar le lisent via `ref.watch(isarProvider)`.

### 3.2 Feature `history`

| Fichier | Rôle |
|---------|------|
| `data/models/transcription_session_model.dart` | Collection Isar + mappers `toEntity()` / `toModel()` |
| `data/datasources/history_local_data_source.dart` | Contrat local (save, getAll paginé, getByUid, delete, clear) |
| `data/datasources/isar_history_data_source.dart` | Implémentation Isar, erreurs converties en `DatabaseError` |
| `data/repositories/history_repository_impl.dart` | Mapping entité ↔ modèle, génération d'`uid` (uuid), mise à jour sans doublon |
| `domain/entities/transcription_session.dart` | Entité pure |
| `domain/repositories/history_repository.dart` | Contrat repository |
| `presentation/providers/history_providers.dart` | `historyLocalDataSourceProvider`, `historyRepositoryProvider`, `historyProvider` (`AsyncNotifier`) |

Comportement notable :

- l'`uid` unique est généré par le repository s'il est vide ;
- une session existante est mise à jour (même `id` Isar) au lieu d'être dupliquée ;
- la liste est triée par `createdAt` décroissant et paginée (`offset`, `limit`) ;
- index Isar sur `uid` (unique) et `createdAt`.

### 3.3 Feature `dictionary`

| Fichier | Rôle |
|---------|------|
| `data/models/dict_entry_model.dart` | Collection Isar + mappers |
| `data/datasources/dict_local_data_source.dart` | Contrat local (save, getAll, delete, clear) |
| `data/datasources/isar_dict_data_source.dart` | Implémentation Isar |
| `data/repositories/dict_repository_impl.dart` | Mapping entité ↔ modèle |
| `domain/entities/dict_entry.dart` | Entité pure (id local optionnel) |
| `domain/repositories/dict_repository.dart` | Contrat repository |
| `presentation/providers/dict_providers.dart` | `dictProvider` (`AsyncNotifier`), `customWordsProvider` pour les prompts LLM |

Comportement notable :

- les mots sont triés alphabétiquement ;
- index Isar insensible à la casse sur `word` ;
- `add()` ignore les mots vides après `trim()` ;
- `customWordsProvider` expose directement `List<String>` pour l'injection dans les prompts.

### 3.4 Tests ajoutés

- `test/features/history/transcription_session_model_test.dart`
  (aller-retour modèle ↔ entité, tous les champs)
- `test/features/dictionary/dict_entry_model_test.dart`
  (aller-retour d'un mot, conservation de l'`id`)

> Les tests CRUD Isar réels (base en mémoire) nécessitent le binaire natif
> Isar et restent à ajouter en test d'intégration sur device.

### 3.5 Validation

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze   # 0 erreur, 0 warning, 2 infos l10n préexistantes
flutter test      # 3 tests verts
flutter build apk --debug --target-platform android-arm64   # ✅ APK généré
```

> Le build Android debug valide l'enregistrement du plugin Isar et de ses
> bibliothèques natives. Il reste à installer l'APK sur un device pour vérifier
> l'ouverture réelle de la base au démarrage.

### 3.6 Feature `settings` (branche `feature/settings`)

| Fichier | Rôle |
|---------|------|
| `domain/entities/app_settings.dart` | Entité pure : tier, langue ASR, auto-clean, délai de déchargement, mode cloud, premier lancement |
| `domain/repositories/settings_repository.dart` | Contrat `load` / `save` / `reset` |
| `data/models/app_settings_model.dart` | Sérialisation JSON + mappers `toEntity()` / `toModel()` |
| `data/datasources/settings_local_data_source.dart` | Contrat local (read / write / clear) |
| `data/datasources/prefs_settings_data_source.dart` | Implémentation `SharedPreferences` via `StorageRepositoryImpl`, erreurs converties en `SettingsPersistenceError` |
| `data/repositories/settings_repository_impl.dart` | Mapping entité ↔ modèle, valeurs par défaut si rien n'est stocké |
| `presentation/providers/settings_providers.dart` | `settingsLocalDataSourceProvider`, `settingsRepositoryProvider`, `settingsProvider` (`AsyncNotifier`), `currentSettingsProvider` |

Comportement notable :

- tous les réglages sont persistés dans **un seul JSON** sous `StorageKey.appSettingsJson`,
  préfixé par l'environnement (`Env.scopedKey`) ;
- une valeur absente ou invalide retombe champ par champ sur le défaut de `AppSettings` ;
- `currentSettingsProvider` expose `AppSettings` directement (défauts pendant le chargement)
  pour les features consommatrices (dictation, ai) ;
- `DeviceTier` a été créé dans `features/ai/domain/enums/` car `AppSettings` en dépend
  (specs §4) ; `settings` dépend donc de `ai`, jamais l'inverse ;
- la clé API Gemini n'est **pas** sérialisée : elle relèvera du coffre chiffré en Phase 2.

Tests ajoutés :

- `test/features/settings/data/models/app_settings_model_test.dart` (aller-retour JSON, défauts, valeurs inconnues, absence de la clé API) ;
- `test/features/settings/data/repositories/settings_repository_impl_test.dart` (défauts, relecture, écriture, reset) ;
- `test/features/settings/presentation/providers/settings_providers_test.dart` (chargement, persistance, état d'erreur).

---

## 4. Prochaines étapes (ordre recommandé)

1. **Terminer le Sprint 1.1**
   - squelettes `dictation_providers.dart`, `onboarding_providers.dart`
   - entités/repositories `ai` (`AiModelConfig`, `AiModelStatus`)
   - lancer l'app vide sur le device et vérifier le démarrage Isar
2. **Sprint 1.2 — couche native + ModelManager**
   - ajouter `sherpa_onnx`, `flutter_edge_ai_litertlm`, `llamadart`, `dio`,
     `crypto`, `device_info_plus`
   - `minSdk 28` est déjà en place dans `android/app/build.gradle.kts`
   - implémenter `SherpaAsrDataSource`, `EdgeAiLlmDataSource`, `ModelManagerImpl`
3. **Sprint 1.3 → 1.6** : ASR temps réel, LLM + prompts, écrans historique /
   dictionnaire, réglages, release interne.

---

## 5. Décisions actées et points d'attention

### Décisions actées

- **Riverpod 3** : `flutter_riverpod ^3.4.3`, `riverpod_annotation ^4.0.7`,
  `riverpod_generator ^4.0.9`.
- **Isar** : fork maintenu `isar_community` 3.4.1.
- **`minSdk 28`** : appliqué dans `android/app/build.gradle.kts`.
- **Nom de l'application** : « Eloquent » dans les ARB FR/EN et le l10n généré.
- **Aucun backend / aucune authentification** : l'application est offline-first.
- **Réglages** : un seul JSON sous `StorageKey.appSettingsJson`, exposé par
  `settingsProvider` (`AsyncNotifier`) et `currentSettingsProvider`.
- **Clé API Gemini** : présente dans `AppSettings` mais jamais persistée en clair
  (coffre chiffré en Phase 2).

### Points restants

| Sujet | Détail |
|-------|--------|
| `docs/` ignoré par Git | Le dossier `docs/` est exclu par `.gitignore`, donc les specs ne sont pas versionnées. |
| Dépendances IA | `sherpa_onnx`, `flutter_edge_ai_litertlm`, `llamadart`, `dio`, `crypto`, `device_info_plus`, `record`, `permission_handler` ne sont pas encore dans `pubspec.yaml`. |
| Tests Isar réels | Les mappers sont testés ; les tests CRUD sur une base Isar en mémoire restent à ajouter (binaire natif requis). |
| l10n | 2 infos de dépréciation Flutter subsistent dans les fichiers générés ; elles ne bloquent pas le build. |
| `StorageKey` hérité | `accessToken`, `refreshToken`, `userProfileJson`, `syncManifestJson`… viennent du template Fianou et ne servent plus à rien : à supprimer après validation. |
| Commande `build_runner` | `--delete-conflicting-outputs` est ignoré par build_runner 2.17 ; `dart run build_runner build` suffit. `AGENTS.md` sera corrigé dans un commit `docs`. |

---

## 6. Convention pour ajouter une collection Isar

1. Créer le modèle annoté dans `features/<feature>/data/models/`.
2. Ajouter le fichier au barrel `models/index.dart`.
3. Enregistrer son `*Schema` dans `kIsarSchemas`
   (`lib/shared/data/sources/isar_database.dart`).
4. Lancer `dart run build_runner build --delete-conflicting-outputs`.
5. Exposer le modèle via un datasource + repository, puis un provider Riverpod.
6. Ne jamais importer `presentation/` d'une autre feature.
