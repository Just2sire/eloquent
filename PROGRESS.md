# PROGRESS — Eloquent

> Dernière mise à jour : 14 décembre 2026  
> Phase : **Phase 1 — MVP** · Sprint **1.6 — enrichissement de l'historique**  
> Statut : **en cours** — profils de dictée mergés (§3.40) ; déchargement LLM inactivité en PR (§3.41).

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
| **Base locale Isar (modèles + init + repositories)** | ✅ |
| Build APK debug (arm64) | ✅ |
| Hiérarchie d'erreurs `AppError` | ✅ |
| **Fondations IA (entités, contrats, catalogue de modèles)** | ✅ **terminé cette session** |
| Couche IA (ASR, LLM, ModelManager, downloads) | 🟡 stockage, téléchargement, repository, sonde et onboarding (Sprint 1.2) |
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
| `dictation` | 🟡 contrats ASR/LLM | 🟡 enums (`DictationLanguage`, `TransformType`) + `AsrChunk` | 🟡 sélection des modèles |
| `history` | ✅ modèles Isar + datasource + repository | ✅ entité + repository abstrait | ✅ providers |
| `dictionary` | ✅ modèles Isar + datasource + repository | ✅ entité + repository abstrait | ✅ providers |
| `ai` | ✅ contrats + stockage + téléchargement + repository + sonde | ✅ entités + repository abstrait + catalogue | 🟡 `tierModels`, `modelManagerDataSource`, `modelDownloader`, `aiModelRepository`, `detectedTier` |
| `onboarding` | ⬜ | ✅ `OnboardingStatus` | 🟡 `onboardingProvider` |
| `settings` | ✅ datasource préférences + repository | ✅ entité + repository abstrait | ✅ providers |

### 2.3 Datasources abstraites

- [x] `ai/data/datasources/model_downloader.dart`
- [x] `ai/data/datasources/model_manager_data_source.dart`
- [x] `dictation/data/datasources/asr_data_source.dart`
- [x] `dictation/data/datasources/llm_data_source.dart`
- [x] `history/data/datasources/history_local_data_source.dart`
- [x] `dictionary/data/datasources/dict_local_data_source.dart`
- [x] `settings/data/datasources/settings_local_data_source.dart`

### 2.4 Repository interfaces

- [x] `ai/domain/repositories/ai_model_repository.dart`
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
- [x] `ai/domain/entities/` (`AiModelConfig`, `AiModelStatus`)
- [x] `ai/domain/enums/device_tier.dart`
- [x] `ai/domain/enums/ai_model_type.dart`
- [x] `core/constants/model_catalog.dart`
- [x] `settings/domain/entities/app_settings.dart`

### 2.7 Providers Riverpod

- [x] `shared/presentation/providers/isar_provider.dart`
- [x] `history/presentation/providers/history_providers.dart`
- [x] `dictionary/presentation/providers/dict_providers.dart`
- [x] `dictation/presentation/providers/dictation_providers.dart`
- [x] `settings/presentation/providers/settings_providers.dart`
- [x] `onboarding/presentation/providers/onboarding_providers.dart`
- [x] `ai/presentation/providers/` (`tierModels`)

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
dart run build_runner build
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

### 3.7 Fondations IA (branche `feature/ai-foundation`)

| Fichier | Rôle |
|---------|------|
| `ai/domain/enums/ai_model_type.dart` | Famille de modèle : `asr`, `llm`, `embedding` |
| `ai/domain/entities/ai_model_config.dart` | Description pure d'un modèle (id, URL, taille, empreinte, palier, langue, paramètres d'inférence) |
| `ai/domain/entities/ai_model_status.dart` | Hiérarchie scellée : `ModelNotDownloaded`, `ModelDownloading`, `ModelReady`, `ModelLoaded`, `ModelError` |
| `ai/domain/repositories/ai_model_repository.dart` | Contrat `statusOf` / `prepare` / `deleteModel` |
| `ai/data/datasources/model_manager_data_source.dart` | Contrat de stockage local + `ProgressCallback` |
| `ai/data/datasources/model_downloader.dart` | Contrat de téléchargement |
| `core/constants/model_catalog.dart` | Catalogue des 6 modèles + `kTierModels` |

Comportement notable :

- le catalogue est la seule source d'URL, de taille et d'empreinte
  (AGENTS.md §6) ;
- `kTierModels` ne liste que les modèles téléchargés au premier lancement ;
  `kMiniLMEmbedding` reste hors paliers (chargement à la demande, Phase 2) ;
- `AiModelConfig.language` porte un code ISO (`"fr"`) et non `DictationLanguage` :
  importer l'enum de `dictation` créerait une dépendance circulaire
  `ai` ↔ `dictation`, interdite par AGENTS.md §4.5 ;
- `AiModelFile.sha256` est nullable tant que l'empreinte officielle n'est pas
  vérifiée (voir §3.9 pour le passage à un modèle multi-fichiers) ;
- `AiModelRepository.prepare` retourne un `Stream<AiModelStatus>` : la progression
  réutilise la hiérarchie d'états au lieu de faire remonter un `ProgressCallback`
  (type de la couche `data`) jusqu'au domaine.

Aucun provider n'est encore branché : l'implémentation du repository et des
datasources arrive avec le Sprint 1.2.

Tests ajoutés : `test/core/constants/model_catalog_test.dart` (identifiant unique
par modèle, ASR + LLM dans chaque palier, respect de `minTier`, embedding hors
paliers, langue déclarée sur chaque modèle ASR).

### 3.8 Providers de sélection de modèles (branche `chore/sprint-1-1-providers`)

| Fichier | Rôle |
|---------|------|
| `ai/presentation/providers/ai_model_providers.dart` | `tierModels(tier)` : liste de téléchargement d'un palier |
| `dictation/presentation/providers/dictation_providers.dart` | `asrModel(tier, langue)` et `llmModel(tier)` : modèles retenus pour la dictée |

Comportement notable :

- les trois providers sont des **familles** qui reçoivent le palier (et la
  langue) en paramètre : ils ne lisent ni `settingsProvider`, ni la
  `presentation/` d'une autre feature ;
- `asrModel` retourne `null` quand le catalogue n'a pas la langue demandée
  (seul `fr` est proposé aujourd'hui) ;
- `llmModel` retourne le premier modèle `llm` du palier : `kQwen3Int4` en
  Tier 1, `kQwen25Int8` en Tier 2 et 3.

Pas d'`onboarding_providers.dart` à ce stade : son contenu naturel (« quels
modèles manquent ? ») exige `AiModelRepository`, qui n'existait pas encore. Il
arrive avec le Sprint 1.2 (§3.14).

Tests ajoutés :

- `test/features/ai/presentation/providers/ai_model_providers_test.dart`
  (liste du palier, aucun palier vide) ;
- `test/features/dictation/presentation/providers/dictation_providers_test.dart`
  (langue, palier, langue absente, nettoyage par palier).

### 3.9 Catalogue aligné sur le POC 0.3 (branche `refactor/ai-model-files`)

Le POC `proof_of_concept/poc_asr_llm` contient les URLs et empreintes réellement
utilisées sur device. Il invalide deux hypothèses de la spec :

- **un modèle ASR n'est pas une archive mais un dossier de fichiers** : le
  Zipformer FR (Kroko 2025-08) se compose de `encoder.onnx`, `decoder.onnx`,
  `joiner.onnx` et `tokens.txt`, avec quatre empreintes distinctes ;
- **les URLs et empreintes des deux modèles retenus sont connues** : Zipformer
  (`csukuangfj/sherpa-onnx-streaming-zipformer-fr-kroko-2025-08-06`, 68 Mo) et
  Qwen3 1.7B INT4 (`litert-community/Qwen3-1.7B`, 977 184 032 octets).

`AiModelConfig` porte donc une liste `files` de `AiModelFile` (nom, URL, taille,
empreinte) au lieu d'un `downloadUrl` / `filename` / `sha256` uniques.
`sizeBytes` devient la somme des fichiers et `isVerified` indique si toutes les
empreintes sont connues.

`kTierModels` ne liste que les modèles **vérifiés**, donc téléchargeables :
Zipformer + Qwen3 sur les trois paliers. Whisper, Qwen 2.5 et MiniLM restent au
catalogue mais ne sont pas téléchargés tant que `isVerified` est faux — les
inclure aurait fait télécharger 148 Mo d'archive impossible à charger. Tier 2 et
3 retombent sur la configuration Tier 1 en attendant un modèle plus large validé.

Le POC confirme aussi les seuils de palier (RAM totale) : Tier 1 < 8 Go,
Tier 2 8–12 Go, Tier 3 ≥ 12 Go. Utile pour `DeviceCapabilityProbe` en Sprint 1.2.

Tests : `model_catalog_test.dart` gagne deux invariants — tout modèle téléchargé
déclare ses empreintes, et chaque fichier téléchargé a une adresse. Les tests de
`dictation_providers` vérifient la retombée sur Tier 1.

### 3.10 Stockage local des modèles (branche `feature/model-manager`)

`LocalModelManagerDataSource` implémente `ModelManagerDataSource` sur le disque :

- chaque modèle occupe `<racine>/<config.id>/`, avec un fichier par entrée de
  `config.files` ;
- `getModelPath` renvoie le fichier pour un bundle unique (LLM LiteRT-LM) et le
  dossier pour un modèle multi-fichiers (ASR Sherpa-ONNX) : les deux runtimes
  n'attendent pas la même chose ;
- `isDownloaded` compare la taille de chaque fichier, `verifyChecksum` recalcule
  les SHA-256 via `crypto` ; un fichier sans empreinte est déclaré non vérifié ;
- `deleteModel` supprime le dossier, sans erreur s'il est déjà absent ;
- les échecs d'E/S remontent en `ModelStorageError`, nouvelle sous-classe
  d'`AppError`.

La racine est `<dossier de support privé>/models`, résolue dans `main()` et
injectée via `modelsRootProvider.overrideWithValue(...)`, comme Isar :
`getModelPath` est synchrone. Le POC utilisait le stockage externe pour pousser
les fichiers par ADB ; l'app distribuée n'en a pas besoin et le dossier privé
évite toute permission.

`getAvailableStorageMb` renvoie `kUnknownAvailableStorageMb` (`-1`) : `dart:io`
n'expose pas l'espace libre et aucun plugin de stockage n'est validé par
`docs/specs-techniques.md`. Un TODO Phase 1 marque le canal natif `StatFs`.

Tests : `local_model_manager_data_source_test.dart` (11 cas — chemins, présence,
tailles, empreintes conforme / altérée / absente, suppression) et
`model_storage_providers_test.dart` (racine injectée).

### 3.11 Téléchargement des modèles (branche `feature/model-downloader`)

`DioModelDownloader` implémente `ModelDownloader` avec le comportement validé
par le POC 0.3 :

- chaque fichier arrive dans `<nom>.part`, renommé seulement après validation de
  sa taille et de son SHA-256 : un fichier corrompu ne remplace jamais l'installé ;
- reprise via `Range: bytes=<n>-` quand un `.part` partiel existe ; si le serveur
  répond `200` au lieu de `206`, le partiel est supprimé et le fichier repart de
  zéro plutôt que d'être concaténé deux fois ;
- un fichier déjà présent à la bonne taille est ignoré ;
- `onProgress` reçoit une fraction calculée sur `config.sizeBytes`, donc la
  progression reste continue d'un fichier à l'autre ;
- annulation par `CancelToken` par identifiant de modèle (`cancelDownload`),
  traduite en `ModelDownloadCancelledError` ;
- un fichier sans empreinte ou sans URL est refusé : `ModelDownloadError`.

`modelDirectoryFor(modelsRoot, config)` centralise la convention
`<racine>/<id>` partagée avec `LocalModelManagerDataSource`.

Tests : `dio_model_downloader_test.dart` (11 cas avec un adaptateur Dio factice,
aucun réseau) — écriture et empreinte, fichier complet ignoré, reprise `Range`,
serveur ignorant la reprise, empreinte non conforme, empreinte ou URL absente,
progression finale, erreur HTTP, annulation.

### 3.12 Repository des modèles (branche `feature/ai-model-repository`)

`AiModelRepositoryImpl` relie le stockage local et le téléchargement :

- `statusOf` ne lit que la présence et la taille (`isDownloaded`) : hacher un
  bundle de 977 Mo à chaque affichage serait prohibitif, la vérification a lieu
  à l'installation ;
- `prepare` émet `ModelReady` sans rien télécharger si le modèle est déjà là,
  sinon `ModelDownloading` (progression) puis `ModelReady` après validation de
  l'empreinte, ou `ModelError` ;
- une annulation (`ModelDownloadCancelledError`) ramène à `ModelNotDownloaded`,
  pas à une erreur : l'utilisateur a interrompu, ce n'est pas un échec ;
- deux `prepare` simultanés pour le même modèle sont sérialisés par un chaînage
  de `Future` : le second attend la fin du premier et trouve le modèle installé,
  au lieu de télécharger deux fois le même gigabyte ;
- `deleteModel` annule d'abord un téléchargement en cours, puis supprime.

`aiModelRepositoryProvider` assemble les deux datasources.

Tests : `ai_model_repository_impl_test.dart` (10 cas avec des doubles en
mémoire) — statut présent / absent, pas de téléchargement si installé,
progression, empreinte invalide, échec réseau, annulation, préparation
concurrente, suppression, annulation avant suppression.

### 3.13 Sonde matérielle (branche `feature/device-capability-probe`)

`DeviceCapabilityProbe` choisit le palier de modèles :

- la RAM totale vient de `/proc/meminfo` (`MemTotal`), comme dans le POC 0.3 :
  c'est la source que `device_info_plus` consulte en second recours, elle ne
  demande aucune permission et évite une dépendance de plus ;
- seuils mesurés par le POC : Tier 1 sous 8 Go, Tier 2 de 8 à 12 Go, Tier 3 à
  partir de 12 Go ;
- une mémoire illisible (fichier absent, format inattendu) retombe sur Tier 1 :
  mieux vaut proposer les modèles les plus légers que planter au démarrage ;
- `getAvailableRamMb` expose `MemAvailable` pour les garde-fous mémoire ;
- `supportsVulkan` renvoie toujours `false` : `dart:io` n'expose pas la prise en
  charge Vulkan et le pipeline LLM utilise OpenCL. Un TODO Phase 2 marque la
  sonde native à écrire si un runtime l'exige.

`detectedTierProvider` calcule le palier une fois et le garde en cache pour la
vie du processus. `onboarding_providers.dart` le lira avant de préparer les
modèles du palier.

Tests : `device_capability_probe_test.dart` (8 cas — parsing `MemTotal` /
`MemAvailable`, champs absents, seuils 7 / 8 / 12 Go, fichier absent, mémoire
disponible, Vulkan) et `device_capability_providers_test.dart` (palier exposé
avec une sonde factice).

### 3.14 Onboarding (branche `feature/onboarding`)

`OnboardingStatus` (entité scellée) décrit l'écran de premier lancement :
`OnboardingIdle`, `OnboardingDetectingTier`, `OnboardingDownloading` (modèle
courant, rang, progression sur le palier entier, octets), `OnboardingReady`,
`OnboardingFailed` (message + `AppError`).

`onboardingProvider` orchestre :

1. lit `detectedTierProvider` et journalise le palier ;
2. persiste le palier via `settingsProvider` **avant** le téléchargement, pour
   que les réglages soient corrects même si l'utilisateur quitte en route ;
3. prépare chaque modèle de `kTierModels[tier]` avec
   `aiModelRepository.prepare`, en agrégeant la progression sur les octets de
   tout le palier — une barre qui repart à zéro entre le Zipformer et Qwen
   donnerait une impression de régression ;
4. appelle `completeFirstLaunch()` puis passe à `OnboardingReady`.

Décisions :

- **`Notifier<OnboardingStatus>`, pas `AsyncNotifier`.** Le schéma des specs
  (§5) annonçait un `AsyncNotifier<OnboardingStatus>` ; avec `AsyncNotifier`,
  `build()` s'exécuterait à la première lecture et lancerait 1 Go de
  téléchargement depuis n'importe quel écran. `start()` explicite garde l'état
  `Idle` tant que l'utilisateur n'a pas confirmé, et rend le provider testable.
- **Pas de repository d'onboarding.** L'orchestration tient en une méthode qui
  appelle deux providers ; une couche repository de plus ne ferait que
  transmettre (YAGNI).
- **Double démarrage ignoré.** Si l'état est déjà `DetectingTier` ou
  `Downloading`, `start()` retourne : un double tap ne lance pas deux fois le
  même gigabyte.
- **Annulation = échec visible.** Le repository émet `ModelNotDownloaded` quand
  l'utilisateur annule ; l'onboarding le convertit en `OnboardingFailed` pour
  proposer « Réessayer » plutôt que de laisser un écran figé.
- **Palier relu à chaque démarrage.** Il n'est pas figé en base : la sonde reste
  la source de vérité, et un appareil ne change pas de RAM.

Tests : `onboarding_providers_test.dart` (9 cas) — état initial, préparation
complète et `Ready`, palier persisté + premier lancement clos, palier déjà
enregistré non réécrit, progression finale à 100 % sur les deux modèles,
`ModelError`, annulation, `AppError` de téléchargement, second démarrage ignoré.

### 3.15 Contrats de dictée (branche `feature/dictation-datasource-contracts`)

Les deux interfaces que les implémentations natives devront respecter :

- `AsrDataSource` : `initialize(language:, modelPath:)`, `startStreaming()`,
  `stopStreaming()`, `dispose()`, `isReady` ;
- `LlmDataSource` : `load(modelPath, params:)`, `unload()`, `run(prompt)`,
  `isLoaded`.

`startStreaming()` ne prend pas de paramètre audio : le datasource possède la
capture micro et pousse le PCM vers son isolate. Un `AsrChunk` porte
l'hypothèse **complète** (pas les mots ajoutés) et un drapeau `isFinal` : l'écran
remplace son texte à chaque fragment, et le dernier fragment marque la fin du
flux. Le POC émettait `committed` + `partial` séparément ; l'app n'a besoin que
d'une seule chaîne par fragment, le découpage en segments viendra si l'export
l'exige.

Ces contrats ne contiennent aucune logique : pas de test. Les implémentations
(`SherpaAsrDataSource`, `EdgeAiLlmDataSource`) arrivent dans les branches
suivantes, avec leurs propres tests sur les parties pures (PCM, découpage).

### 3.16 Reconnaissance vocale (branche `feature/sherpa-asr`)

`SherpaAsrDataSource` porte la transcription temps réel, portée du POC 0.1 en
retirant toute l'instrumentation (RSS, latences, statistiques) :

- le moteur sherpa-onnx vit dans un **isolate** : les appels FFI sont bloquants
  et gèleraient l'interface s'ils tournaient sur le thread principal ;
- `_findFile` retrouve `encoder`, `decoder`, `joiner` et `tokens` en listant le
  dossier du modèle : `getModelPath` renvoie le dossier d'un modèle
  multi-fichiers, et aucun nom de fichier n'est codé en dur ;
- `initialize` remplace proprement un modèle déjà chargé et convertit tout échec
  natif en `AsrInitError` ;
- `startStreaming` demande la permission micro (`MicrophonePermissionError` si
  refusée), démarre `record` en PCM 16 bits mono 16 kHz et alimente l'isolate ;
- `stopStreaming` coupe la capture, envoie `flush` et attend le fragment final
  marqué `isFinal` ;
- l'endpointing de sherpa-onnx n'est pas utilisé (bug amont du POC 0.1 sur les
  transducteurs) : un flux continu, plus 0,8 s de silence au flush, restitue les
  derniers mots ;
- une erreur de l'isolate remonte en `AsrInitError` sur le flux, puis le flux se
  ferme.

`pcm16ToFloat32` est isolé dans `pcm.dart`, sans dépendance native, donc
testable.

Tests : `pcm_test.dart` (3 cas) — conversion petit-boutiste, tampon impair,
tampon vide. Les chemins natifs (isolate, FFI, micro) demandent un appareil et
sont couverts par les tests d'intégration à venir.

### 3.17 Nettoyage LLM (branche `feature/edge-ai-llm`)

`EdgeAiLlmDataSource` implémente `LlmDataSource` sur LiteRT-LM :

- le runtime natif rend la main entre deux tokens, donc **pas d'isolate** ici,
  contrairement à sherpa-onnx ;
- `load` installe le bundle « sur place » (`installModel(...).fromFile(...)`,
  aucune copie des 977 Mo) puis le charge via `getActiveModel` ;
- `run` ouvre une **session neuve à chaque exécution** et la ferme dans un
  `finally` : le KV cache ne survit pas d'un texte à l'autre, et une annulation
  du flux ne laisse pas de session ouverte ;
- `unload` ferme la session puis le modèle, et absorbe les erreurs de fermeture
  (elles ne doivent pas masquer l'échec initial) ;
- les paramètres viennent de `AiModelConfig.params` : `LlmInferenceParams.fromMap`
  lit `maxTokens`, `temperature`, `maxOutputTokens`, `topK`, `randomSeed` et
  `backend`, avec des valeurs par défaut si une clé manque ou est mal typée ;
- `litertlmModelType` déduit la famille du bundle de son nom : `flutter_edge_ai`
  en tire le gabarit de conversation, et étiqueter Qwen3 comme un modèle
  générique activerait le mode « réflexion » ;
- au **premier build** Android, le plugin télécharge les bibliothèques natives
  LiteRT-LM (archive vérifiée par checksum) et les met en cache dans
  `%LOCALAPPDATA%\litertlm_dart\native` : les builds suivants sont hors ligne.

Point ouvert : le contrat `LlmDataSource.run(prompt)` n'accepte qu'un seul tour,
alors que le POC plaçait les consignes dans `systemInstruction`. Les consignes
sont donc envoyées dans le tour utilisateur. Si la qualité mesurée baisse, il
faudra proposer à l'auteur un `run(prompt, {String? systemInstruction})`.

Tests : `edge_ai_llm_data_source_test.dart` (9 cas) — lecture des paramètres
(défauts, catalogue, valeur mal typée, entier accepté comme décimal, backend
demandé, backend inconnu) et reconnaissance du gabarit (Qwen3, Qwen 2.5,
inconnu). Les appels natifs demandent un appareil.

### 3.18 Prompts de nettoyage (branche `feature/llm-prompts`)

`dictation/data/services/prompts.dart` reprend la section 7 des specs :

- `buildCleanPrompt(rawText:, language:, customWords:)` assemble les consignes
  de nettoyage FR ou EN, la clause de vocabulaire personnalisé quand le
  dictionnaire n'est pas vide, puis la transcription brute ;
- `buildTransformPrompt(text:, type:, language:)` préfixe le texte par les
  consignes de l'outil demandé ;
- `kTransformPrompts` porte les cinq outils (`formal`, `summary`, `short`,
  `long`, `bullets`) dans les deux langues.

Tout arrive dans **un seul tour** : le contrat `LlmDataSource.run(prompt)`
n'accepte qu'une chaîne, il n'y a pas de `systemInstruction` séparé (voir le
point ouvert du §3.17).

Tests : `prompts_test.dart` (7 cas) — position de la transcription, absence de
clause vide, injection du vocabulaire dans l'ordre fourni, consignes anglaises,
texte placé après les consignes, langue de sortie, et couverture exhaustive des
outils × langues.

### 3.19 Orchestration de la dictée (branche `feature/dictation-notifier`)

`DictationState` (sealed) et `Dictation` (`@Riverpod(keepAlive: true)`) portent
le pipeline complet :

`DictationIdle → DictationPreparing → DictationRecording → DictationCleaning →
DictationReady`, plus `DictationError`.

- `start()` charge le modèle ASR si la langue ou le chemin a changé, tente de
  charger le LLM (sans lui, la dictée reste possible), puis ouvre le flux ;
- les fragments remplacent `partialText` : l'écran émet une hypothèse complète,
  pas des mots ajoutés ;
- `stop()` coupe la capture, **attend la livraison du dernier fragment** avant
  de lire le texte, nettoie via le LLM en publiant `partialClean` à chaque
  token, calcule mots et mots/minute, puis enregistre la session ;
- `transform(type)` applique un outil au texte nettoyé et met à jour la session
  déjà enregistrée (même `uid`, upsert Isar) ;
- `reset()` ramène l'écran à l'inactif.

Écarts assumés par rapport aux specs :

- `DictationPreparing` est ajouté : sans lui, l'écran resterait sur « inactif »
  pendant le chargement du modèle et l'appui suivant serait pris pour un arrêt ;
- `DictationError` ne porte que `AppError` (`error.message` sert de message) ;
  `waveformData` est omis, aucun capteur ne le produit aujourd'hui ;
- `DictationReady` expose `uid` et `createdAt` pour pouvoir réenregistrer la
  session après une transformation.

Un échec de chargement du LLM, de lecture du dictionnaire ou d'écriture dans
l'historique est loggé et n'interrompt pas la dictée : le texte brut reste
disponible. En revanche, un échec de transcription ou de transformation passe
l'écran en `DictationError` — le texte déjà produit reste dans l'historique.

Tests : `dictation_notifier_test.dart` (16 cas) avec des faux datasources ASR et
LLM, un faux repository d'historique et un faux modèle : démarrage et double
appui, fragments, nettoyage, repli sur le texte brut, transcription vide,
échec d'arrêt, transformation et persistance, refus sans modèle chargé, et les
deux helpers `countWords` / `wordsPerMinute`.

### 3.20 Écran de dictée (branche `feature/dictation-page`)

`DictationPage` remplace le placeholder de `AppRoutes.dictation` et rend chaque
état du notifier :

- **inactif** : titre, rappel que la transcription reste sur l'appareil et gros
  bouton micro ;
- **préparation** : indicateur circulaire et rappel que le premier lancement
  charge le modèle ;
- **enregistrement** : pastille rouge, hypothèse courante dans une zone
  défilante, bouton d'arrêt ;
- **nettoyage** : indicateur, puis texte partiel remplacé token par token ;
- **prêt** : statistiques (mots, durée, mots/minute), texte sélectionnable,
  puces des cinq outils, bouton copier et bouton « Nouvelle dictée » ;
- **erreur** : message localisé selon la nature de l'échec et retour à
  l'inactif.

Widgets de la feature (`presentation/widgets/`) : `DictationMicButton` (anneau
animé, libellé d'accessibilité), `DictationTransformChips` (un `ChoiceChip` par
outil, désactivé pendant une transformation) et `DictationStats`.

Deux points de conception :

- les `AppError` portent un message technique en anglais (contrat existant) ;
  l'écran choisit la phrase française : permission micro refusée, modèle absent,
  ou message générique. Aucun message technique n'atteint l'utilisateur ;
- le bouton d'erreur ramène à l'inactif plutôt que de relancer directement :
  réessayer après un refus de permission demande de toute façon une nouvelle
  action de l'utilisateur.

Tests : `dictation_page_test.dart` (7 cas) avec un notifier factice qui
enregistre les appels — démarrage depuis l'inactif, préparation, hypothèse et
arrêt, résumé chiffré, puce de transformation, message d'erreur micro.

### 3.21 Coquille à onglets (branche `feature/app-shell`)

L'application a maintenant une navigation principale : `AppShell` compose sa
propre `Scaffold` avec une `NavigationBar` à quatre onglets — Dictée,
Historique, Dictionnaire, Réglages. C'est l'exception prévue au §5.5 : toutes
les pages hébergées gardent `AppScaffold` et leur propre barre d'application.

- le routeur utilise `StatefulShellRoute.indexedStack` : chaque onglet conserve
  sa pile de navigation et son état quand on en change ;
- réappuyer sur l'onglet actif le ramène à sa racine
  (`goBranch(initialLocation: index == currentIndex)`) ;
- la racine `/` redirige vers `/dictation` : l'écran de dictée est désormais
  celui du lancement. L'onboarding prendra cette redirection à sa charge au
  premier lancement ;
- les sous-pages (`/history/:id`, `/settings/models`…) restent dans leur onglet,
  barre visible.

Tests : `app_shell_test.dart` (2 cas) sur le vrai routeur — la racine affiche la
dictée avec quatre destinations, et l'onglet Réglages ouvre bien l'écran des
paramètres.

### 3.22 Parcours de premier lancement (branche `feature/onboarding-flow`)

L'application ne peut plus être utilisée sans modèles : la garde d'entrée du
routeur impose l'onboarding tant que `isFirstLaunch` est vrai. `OnboardingPage`
tient les trois étapes dans un seul écran (`AnimatedSwitcher`) — accueil,
langue, téléchargement — afin qu'un téléchargement de près d'un gigaoctet ne
se perde pas au changement d'étape.

- **accueil** : rappel que la dictée reste sur l'appareil ;
- **langue** : `SegmentedButton` FR/EN, persistée dès l'appui via
  `settingsProvider.notifier.setAsrLanguage` ;
- **téléchargement** : palier détecté et taille cumulée, puis progression
  agrégée (modèle courant, pourcentage, octets), succès ou échec avec
  « Réessayer ».

Points de conception :

- la garde (`_onboardingGuard`) est asynchrone et reçoit `onboardingRequired`
  en paramètre : `router()` reste pur, `appRouterProvider` y branche la lecture
  de `settingsProvider.future`. Une erreur de lecture retombe sur « pas
  d'onboarding » plutôt que de bloquer l'app sur un parcours dont la fin ne
  pourrait pas être enregistrée ;
- `AppRoutes.onboarding` reste la seule route réelle : les anciennes
  sous-routes (`/onboarding/language`, `/tier`, `/download`) redirigent vers le
  début du parcours, donc les liens existants ne cassent pas ;
- le retour n'est proposé que hors téléchargement actif ou terminé ; abandonner
  en cours laisserait des fichiers `.part` sur le disque ;
- les tailles sont formatées avec le séparateur décimal de la locale et les
  unités `Mo`/`Go` ou `MB`/`GB` selon la langue.

Tests : `onboarding_page_test.dart` (7 cas) et `app_router_test.dart` (4 cas) —
étapes, persistance de la langue, lancement du téléchargement, progression,
échec générique (jamais le message technique), garde dans les deux sens, lien de
sous-étape, et fin du parcours qui ouvre la dictée.

### 3.23 Fond ambiant dégradé (branche `feature/ambient-theme`)

Les fonds de page étaient blanc pur / noir plat. Ils adoptent maintenant le
dégradé teinté très doux des apps Google AI Edge, les cartes restant nettes
par-dessus.

| Fichier | Rôle |
|---------|------|
| `core/theme/app_colors.dart` | Tokens `pageAmbientLight/Dark` (dégradé vertical) + 4 halos radiaux désaturés |
| `shared/presentation/widgets/others/app_gradient_background.dart` | Widget partagé : dégradé vertical + 2 halos radiaux, sensible au mode clair/sombre |
| `shared/presentation/widgets/layouts/app_scaffold.dart` | Fond transparent + dégradé plein écran par défaut, flag `ambientBackground` |
| `core/theme/app_theme.dart` | AppBar transparent + légère élévation des cartes claires |
| `core/routing/app_shell.dart` | Dégradé continu derrière les onglets et la barre de navigation |

Décisions :

- **Dégradé plein écran, pas seulement la zone sûre.** `AppGradientBackground`
  enveloppe la `Scaffold` entière (fond transparent) pour monter jusqu'à la
  barre de statut ; la couleur de barre de statut passe à transparent dans ce
  cas.
- **AppBar transparent globalement.** Le dégradé est continu de haut en bas ;
  `scrolledUnderElevation` est aussi mis à zéro pour ne pas réintroduire un
  bandeau au défilement. À surveiller sur device : une page qui fait défiler du
  contenu sous une barre de titre le verra transparaître (voulu pour l'esthétique
  Edge).
- **Opt-out par `color` ou `ambientBackground: false`.** Un écran qui impose une
  couleur de fond pleine (ou le désactive) retrouve l'ancien comportement.
- **Teintes volontairement subtiles.** On devine la couleur sans qu'elle crie,
  conformément aux maquettes.

Tests : `app_gradient_background_test.dart` (3 cas — rend l'enfant, stops clairs,
stops sombres). `flutter analyze` : 0 erreur / 0 warning (2 infos l10n
préexistantes). `flutter test` : 138 tests verts.

> Prochaines étapes de ce chantier visuel : refonte des écrans selon les
> maquettes (dictée, dictionnaire, barre de navigation à pastille), puis le
> chantier Modèle (Gemma 4 + sélecteur).

### 3.25 Stratégie de modèles + garde-fous RAM (branche `feature/model-strategy`)

Premier volet (**3a**) du chantier Modèle : le choix utilisateur entre un modèle
polyvalent et deux modèles dédiés, plus les avertissements mémoire. **Le pipeline
réel du mode `single` (ASR par fichier + nettoyage) et le téléchargement de Gemma
restent pour 3b.**

| Fichier | Rôle |
|---------|------|
| `ai/domain/enums/model_strategy.dart` | `ModelStrategy { dual, single }` |
| `ai/domain/enums/memory_fit.dart` | `MemoryFit { comfortable, tight, insufficient }` |
| `ai/domain/usecases/memory_advisor.dart` | `assessMemory(requiredMb, availableMb)`, fonction pure |
| `ai/domain/entities/ai_model_config.dart` | Champ additif `supportsAudioAsr` |
| `core/constants/model_catalog.dart` | `kGemma4E2B` (litert-community, Apache-2.0, non-gated) |
| `ai/presentation/providers/model_strategy_providers.dart` | RAM dispo, modèle single par palier, adéquation mémoire |
| `settings/.../app_settings*` | `modelStrategy` persisté (défaut `dual`) + setter |
| `onboarding/.../onboarding_strategy_step.dart` | Étape « Choix du moteur » + avertissement RAM |

Décisions / faits :

- **Le modèle est Gemma 4 E2B**, pas Gemma 3n. Bundle officiel
  `gemma-4-E2B-it.litertlm` (~2,58 Go) sur `litert-community`, **Apache-2.0 et
  non protégé** — donc téléchargeable en anonyme comme Qwen3 (le blocage « gated »
  de Gemma 3n ne s'applique pas). Audio (ASR) supporté.
- **Gemma reste non vérifié** (SHA-256 à renseigner) : `isVerified` faux → hors
  `kTierModels`, pas téléchargé automatiquement. Il entre dans les paliers en 3b
  avec le pipeline ASR par fichier.
- **`single` réservé au Tier 2+** (`minTier: tier2`, ≥ 8 Go). Le sélecteur
  désactive l'option et avertit si le palier est trop faible ou la RAM
  insuffisante ; il avertit sans bloquer quand la mémoire est juste suffisante.
- **Sélecteur en onboarding uniquement** pour 3a. Le toggle Réglages viendra avec
  l'écran Réglages (inexistant aujourd'hui).
- **Honnêteté 3a** : choisir `single` persiste la préférence et montre
  l'avertissement RAM, mais l'onboarding télécharge toujours le set `dual` tant
  que 3b n'a pas branché Gemma ; l'option est étiquetée « Avancé ».

Tests : `memory_advisor_test` (4 seuils), `model_strategy_providers_test`
(modèle par palier + adéquation RAM via sonde factice), `onboarding_strategy_step_test`
(rendu, sélection, indisponible, RAM insuffisante), `model_catalog_test` (Gemma
multimodal mais hors paliers), + sérialisation `modelStrategy`. `flutter analyze` :
0/0. `flutter test` : 163 tests verts.

> Reste pour **3b** : renseigner le SHA-256 de Gemma 4, l'ajouter aux paliers,
> implémenter l'ASR par fichier (enregistrer puis transcrire avec mise à jour
> rapide pour un semblant de streaming) et le nettoyage par le même modèle, puis
> brancher le mode `single` dans le pipeline `Dictation`.

### 3.24 Refonte de l'écran de dictée (branche `feature/ambient-screens`)

L'écran de dictée adopte l'allure des maquettes : en-tête de marque, cartes
blanches flottantes, vue diff et waveform. **Périmètre : restylage + diff +
waveform.** Le dictionnaire (image 5, collections/catégories) et le toggle cloud
restent en Phase 2 ; la page dictionnaire part en chantier séparé.

| Fichier | Rôle |
|---------|------|
| `dictation/data/services/word_diff.dart` | Diff mot-à-mot (LCS) brut → nettoyé, fonction pure |
| `dictation/presentation/widgets/dictation_diff_text.dart` | Rend le diff (vert ajouté, rouge barré) |
| `dictation/presentation/widgets/dictation_waveform.dart` | Waveform décorative animée |
| `dictation/presentation/pages/dictation_page.dart` | 6 états refaits (en-tête marque, cartes, carte live repliable, chrono, toggle diff) |
| `core/theme/app_colors.dart` | Tokens de diff (clair + sombre) |

Décisions :

- **Waveform décorative, pas d'amplitude réelle.** Une waveform liée au micro
  exigerait d'étendre `AsrDataSource` (contrat immuable §4.1) ; l'animation locale
  donne le même rendu sans toucher au contrat. Un TODO reste si l'amplitude réelle
  est demandée plus tard.
- **Diff sur le texte nettoyé seulement.** Le toggle « voir les modifications »
  n'apparaît que si une correction a eu lieu et tant qu'aucune transformation
  n'est appliquée (le diff compare brut ↔ nettoyé, pas une transformation).
- **Chrono local à la vue d'enregistrement.** Le notifier n'expose pas l'elapsed ;
  un `Timer.periodic` local suffit pour l'affichage. Les tests widget démontent la
  vue pour annuler ce timer.
- **Marque « Eloquent », pas « Google AI Edge ».** On réutilise `appName` avec une
  étincelle générique, sans reprendre l'identité Google des maquettes.

Tests : `word_diff_test.dart` (7 cas) + 3 cas d'écran ajoutés (waveform présente,
toggle de diff visible, diff affiché après toggle). `flutter analyze` : 0/0.
`flutter test` : 147 tests verts.

### 3.26 Écran d'historique (branche `feature/history-page`)

Les placeholders de l'onglet Historique sont remplacés par de vrais écrans, sur
la base des sessions déjà persistées dans Isar.

| Fichier | Rôle |
|---------|------|
| `history/presentation/pages/history_page.dart` | Liste des sessions (récent → ancien), pull-to-refresh, vide/erreur/chargement |
| `history/presentation/pages/history_detail_page.dart` | Détail : texte nettoyé + brut, stats, copier, supprimer (confirmation) |
| `history/presentation/widgets/history_session_tile.dart` | Carte d'une session, glisser pour supprimer |
| `history/presentation/providers/history_providers.dart` | `historySession(uid)` pour la page de détail |
| `core/routing/app_router.dart` | `/history` → `HistoryPage`, `/history/:id` → `HistoryDetailPage` |

Notable :

- bénéficie automatiquement du thème ambiant : les `Card` flottent sur le
  dégradé, aucun style en dur ;
- suppression par glissement dans la liste, par bouton confirmé dans le détail ;
- la page de détail n'affiche le texte brut que s'il diffère du nettoyé ;
- tous les textes passent par `AppLocalizations` (parité FR/EN).

Reprise : ce chantier avait été mis en stash au début de la session UI/modèle,
puis réappliqué proprement sur `master` à jour (après thème, écrans et 3a).

Tests : `history_page_test.dart` (6 cas — vide, aperçu+stats, suppression par
glissement, ouverture du détail, erreur+réessai, chargement) et
`history_detail_page_test.dart`. `flutter analyze` : 0/0. `flutter test` :
174 tests verts.

### 3.27 Écran de réglages (branche `feature/settings-page`)

Le placeholder `/settings` est remplacé par un vrai écran, bâti sur les
providers de réglages existants. C'est là qu'atterrit le volet « + réglages »
du sélecteur de stratégie demandé au début.

| Section | Contenu |
|---------|------|
| Dictée | Langue FR/EN (`setAsrLanguage`), nettoyage automatique (`setAutoClean`) |
| Moteur | Choix dual / single avec le même avertissement RAM qu'à l'onboarding (`setModelStrategy`) |
| Avancé | Délai de déchargement (1/5/10 min, `setInactivityUnloadMinutes`), bouton réinitialiser (`reset`) |

Décisions :

- **Toggle Moteur = préférence + avertissement.** Il persiste le choix et montre
  l'avertissement RAM (réutilise `singleStrategyMemoryFit`/`singleStrategyModel`),
  désactive `single` sous le Tier 2 ou RAM insuffisante. Le **téléchargement**
  depuis les réglages relève d'un futur écran « Gestion des modèles » : une note
  rappelle que le modèle polyvalent doit être installé.
- **Clés `onboardingStrategy*` réutilisées** pour les cartes dual/single, pas de
  duplication.
- **Pas de `Radio`** (déprécié) : options moteur en tuiles sélectionnables.
- Les sous-routes `models`/`cloud`/`about`/`dictionary` restent des placeholders.

Tests : `settings_page_test.dart` (6 cas — sections, langue persistée, nettoyage
basculé, single persisté sur Tier 2, single bloqué sur Tier 1, réinitialisation).
`flutter analyze` : 0/0. `flutter test` : 180 tests verts.

### 3.28 Écran de dictionnaire (branche `feature/dictionary-page`)

Le placeholder `/dictionary` est remplacé par le vrai écran, bâti sur les
providers de dictionnaire existants (`dictProvider`).

- **En-tête** : sous-titre « Ajoute des noms ou du jargon… » (image 5).
- **Ajout** : champ texte + bouton rond `+` → `dictProvider.add(mot)` (un mot
  vide est ignoré), vide le champ et referme le clavier.
- **Liste** : cartes de mots (flottantes sur le dégradé) avec icône corbeille →
  `dictProvider.delete(id)` + snackbar.
- **États** : vide (icône + message), chargement, erreur avec « Réessayer ».

Hors périmètre (Phase 2) : onglets « All words / Collections », chips de
catégories et toggle cloud de l'image 5. Le champ `category` de `DictEntry`
existe déjà mais n'est pas exposé.

Tests : `dictionary_page_test.dart` (5 cas — vide, liste, ajout appelle le
provider, suppression appelle le provider + snackbar, erreur + réessai).
`flutter analyze` : 0/0. `flutter test` : 185 tests verts.

### 3.29 Système de motion (branche `feature/motion-system`)

Fondation de la refonte « animée » : une boîte à outils de widgets d'animation
partagés, pour donner vie à l'app sans la rendre tape-à-l'œil. **Rien de visible
ne change encore** — l'application écran par écran vient dans les branches
suivantes.

| Widget | Rôle |
|--------|------|
| `AppFadeSlideIn` | Entrée fondu + légère montée, jouée une fois, `delay` optionnel |
| `AppStaggered` | Colonne dont les enfants entrent en cascade |
| `AppDotsLoader` | Loader à points qui pulsent en vague (« nettoyage… ») |
| `AppPressable` | Léger retrait (scale) au tap, feedback tactile |

Décisions :

- **Accessibilité non négociable** : chaque widget respecte
  `MediaQuery.disableAnimations` (« réduire les animations ») → rendu instantané.
- **Bâti sur l'existant** : réutilise les tokens durées/courbes d'`AppSpacing` et
  complète `AppAnimatedSwitcher`/`AppSwitcherTransitions` déjà présents.
- **Intensité subtile** : offsets faibles (8 %), scale 0.97, durées courtes.

Tests : `motion_widgets_test.dart` (6 cas — rend l'enfant, anime par défaut,
statique si réduites, cascade, points animés/statiques, appui). `flutter analyze`
: 0/0. `flutter test` : 191 tests verts.

> Suite : appliquer la boîte à outils écran par écran (dictée, listes, onboarding/
> réglages), puis la Phase 2 du dictionnaire (catégories/collections/chips).

### 3.30 Animation de l'écran de dictée (branche `feature/animate-dictation`)

Première application de la boîte à outils de motion :

- **Transitions d'état** : le corps de la page passe d'un état à l'autre
  (inactif → préparation → enregistrement → nettoyage → prêt) via un
  `AnimatedSwitcher` fondu+glissé, au lieu d'un remplacement sec.
- **Loader à points** : la carte de statut (préparation / nettoyage) affiche
  l'`AppDotsLoader` à la place du spinner — fidèle au « Polishing transcript… »
  des maquettes.
- **Entrée au premier affichage** : l'écran inactif fait monter en douceur son
  titre/sous-titre puis le bouton micro (l'`AnimatedSwitcher` n'animant pas son
  premier enfant).

Tests inchangés (9 cas de `dictation_page_test` toujours verts). `flutter analyze`
: 0/0. `flutter test` : 191 tests verts.

### 3.31 Animation des listes (branche `feature/animate-lists`)

Les listes de l'historique et du dictionnaire font entrer leurs éléments en
**cascade** (`AppFadeSlideIn` avec un `delay` croissant, plafonné à 8 crans pour
les longues listes). Les cartes gardent leur propre ripple ; l'entrée reste
subtile et respecte « réduire les animations ».

Tests inchangés (history + dictionary toujours verts). `flutter analyze` : 0/0.
`flutter test` : 191 tests verts.

### 3.32 Animation onboarding + réglages (branche `feature/animate-onboarding-settings`)

- **Réglages** : les trois sections et le bouton réinitialiser entrent en
  cascade (`AppFadeSlideIn`, délais 0/80/160/240 ms).
- **Onboarding** : l'étape d'accueil fait monter en douceur son contenu au
  premier affichage (l'`AnimatedSwitcher` des étapes n'animant pas le premier
  enfant).

Tests inchangés (settings + onboarding + routeur toujours verts).
`flutter analyze` : 0/0. `flutter test` : 191 tests verts.

### 3.33 Dictionnaire Phase 2 : catégories & collections (branche `feature/dictionary-collections`)

Rapprochement de la maquette (image 5), **sans toggle cloud ni « Learned from
edits »** (ce dernier supposerait un vrai apprentissage auto).

- **Onglets** « Tous les mots » / « Collections » (`TabBar`/`TabBarView`).
  Tous les mots : liste plate avec chip de catégorie ; Collections : mots
  groupés par catégorie (les sans-catégorie en dernier, sous « Sans catégorie »).
- **Chip de catégorie** sur chaque carte de mot.
- **Assignation** : taper un mot ouvre une feuille (bottom sheet) pour choisir
  une catégorie existante, en créer une, ou retirer la catégorie.

Décisions :

- **Aucune migration DB ni changement de contrat** : `DictEntry.category` est déjà
  persisté (Isar) et `save` est un upsert. `Dict.setCategory(entry, category)`
  réécrit l'entrée par identifiant via le repository existant.
- **`dictCategories`** : provider des catégories distinctes (triées) pour la
  feuille de choix.
- **« Learned from edits » et toggle cloud** omis (flaggés) ; le champ `category`
  reste unique par mot (pas de tags multiples).

Tests : `dictionary_page_test.dart` passe de 5 à 9 cas (chip affiché, ouverture
de la feuille, `setCategory` via « Aucune catégorie », groupement Collections).
`flutter analyze` : 0/0. `flutter test` : 195 tests verts.

### 3.34 Préchargement des modèles (branche `feature/model-preload`)

Le moteur ne se charge plus au moment de l'appui : `DictationPage` appelle
`preload()` dès l'ouverture de l'écran, donc quand l'utilisateur arrive sur
l'onglet Dictée.

- **ASR prioritaire** : `preload()` charge le modèle de reconnaissance en
  entier ; l'appui sur le micro n'attend plus que la permission et la capture.
- **LLM en arrière-plan** : une fois l'ASR prêt, `_ensureLlm` démarre le
  nettoyage sans être attendu. `start()` ne l'attend jamais ; `stop()` attend le
  chargement déjà lancé avant de nettoyer, donc il est prêt bien avant la fin
  d'une dictée normale.
- **Un seul chargement** : `_preloading` et `_llmLoading` partagent le futur en
  cours ; `start()` attend le préchargement au lieu de relancer le moteur.
- **Changement de réglages** : un `ref.listen` sur `currentSettingsProvider`
  relance le préchargement si la langue, le palier ou le nettoyage change.
- **Échec silencieux** : le préchargement logge et laisse l'état inactif ;
  `start()` reste la seule source d'erreur visible pour l'utilisateur.

Tests : 4 cas de préchargement, un démarrage qui n'attend pas le LLM, un arrêt
qui attend le nettoyage en cours, et le montage de l'écran qui déclenche
`preload`. `flutter analyze` : 0/0. `flutter test` : 202 tests verts.

### 3.35 Écran noir en release (branche `fix/release-black-screen`)

L'APK release s'ouvrait sur un écran noir, alors que le build debug affichait
l'onboarding. `adb logcat` montrait l'arrêt de `main()` avant `runApp()` :
`PlatformException(invalid_icon, The resource notification_icon could not be
found…)`, levée par `NotificationService.createAndInit`.

- **Cause** : AGP 9 active le shrinker de ressources en release par défaut. Le
  plugin de notifications désigne son icône par son nom (`"notification_icon"`)
  au runtime, donc aucune référence statique ne la retient : le shrinker la
  supprimait. Le debug, non shrinké, gardait l'icône.
- **Correctif** : `android/app/src/main/res/raw/keep.xml` déclare
  `tools:keep="@drawable/notification_icon"`. Le `resources.txt` du mapping
  release la marque désormais « reachable from keep xml file ».
- **Vérification** : APK release reconstruit, installé sur le SM-G973U, ouverture
  sur l'écran « Bienvenue » ; plus aucun `E/flutter` dans logcat.

`flutter analyze` : 2 infos l10n connues (générées). `flutter test` : 202 verts.

### 3.36 Téléchargement des modèles en arrière-plan (branche `feature/background-model-download`)

Le téléchargement des modèles continue quand l'utilisateur change d'application
ou verrouille l'écran : un service Android de premier plan maintient le processus
vivant et affiche la progression.

- **Service natif** : `ModelDownloadService` (`foregroundServiceType="dataSync"`)
  avec notification non supprimable, sans nouvelle dépendance. Il ne fait que
  garder le processus éveillé ; le téléchargement reste dans le Dart existant,
  donc la reprise `.part` et la vérification SHA-256 sont inchangées.
- **Pilotage** : `MethodChannel "eloquent/downloads"` (`start`, `progress`,
  `stop`) depuis `BackgroundDownloadService`. Le notifier d'onboarding ouvre le
  service au premier octet reçu, le met à jour au changement de pourcentage
  (au plus 100 écritures), puis le ferme en `finally` — succès, annulation ou
  échec.
- **Résilience** : toute erreur du canal (service refusé, permission, plateforme
  sans natif) est journalisée et n'interrompt jamais le téléchargement.
- **Textes** : titre, corps et canal viennent des ARB (FR/EN) via
  `AppLocalizations` ; aucune chaîne native dupliquée.
- **Limite assumée** : un swipe qui ferme l'application arrête le service ; la
  reprise se fait au prochain lancement grâce aux fichiers `.part`.

Tests : 4 cas sur le canal (textes transmis, pourcentage, service indisponible,
plateforme sans natif) et 4 cas sur le notifier (open/close, mises à jour,
aucune notification quand tout est installé, fermeture après échec).
`flutter analyze` : 2 infos l10n connues (générées). `flutter test` : 210 verts.

Vérifié sur SM-G973U : la notification « Téléchargement des modèles » affiche la
progression et le téléchargement continue quand l'app passe en arrière-plan.
`stop()` attend désormais les mises à jour en vol, et le service ignore toute
progression reçue après sa fermeture — sinon une mise à jour tardive recréait
une notification fantôme après un échec.

### 3.37 Titres auto + tags + recherche full-text (branche `feature/auto-title-tags-search`)

Deux enrichissements de l'historique à faible effort / fort impact. PR #37, mergée
dans `master` le 14 décembre 2026.

**Titres automatiques :**

| Fichier | Rôle |
|---------|------|
| `dictation/data/services/prompts.dart` | `buildTitlePrompt(cleanedText:, language:)` — prompt 5-7 mots |
| `dictation/presentation/providers/dictation_notifier.dart` | `_generateTitle` : tâche `unawaited` après `_saveSession`, guards `ref.mounted` |
| `history/domain/entities/transcription_session.dart` | Champ `String? title` |
| `history/data/models/transcription_session_model.dart` | Colonne Isar `title` nullable |

**Tags + recherche :**

| Fichier | Rôle |
|---------|------|
| `history/domain/entities/transcription_session.dart` | Champ `List<String> tags` |
| `history/data/models/transcription_session_model.dart` | Colonne Isar `tags`, index `IndexType.value` |
| `history/presentation/providers/history_providers.dart` | `HistorySearchQuery` (keepAlive, getter/setter), `filteredSessions`, `setTags()` |
| `history/presentation/pages/history_page.dart` | `_SearchBar`, `_NoResults` |
| `history/presentation/pages/history_detail_page.dart` | `_TagEditor` (ajout/suppression de tags) |
| `history/presentation/widgets/history_session_tile.dart` | Affiche le titre ou la date, chips de tags |

Décisions :

- **Titre en arrière-plan** : `unawaited` pour ne pas retarder l'état `DictationReady` ;
  `ref.invalidate(historyProvider)` rafraîchit la liste une fois le titre prêt.
- **Guards `ref.mounted`** après chaque gap asynchrone dans `_generateTitle` :
  évite l'exception « Ref after dispose » quand le `ProviderContainer` de test
  se ferme avant la fin de la tâche de fond.
- **Filtrage en mémoire** : `filteredSessions` filtre dans le provider, sans
  toucher à `HistoryLocalDataSource` (interface immuable, §4.1).
- **Setter Riverpod** : `HistorySearchQuery` expose `get query` + `set query` pour
  satisfaire simultanément `use_setters_to_change_properties` et
  `avoid_setters_without_getters`.

Tests : modèle Isar mis à jour (title + tags), 211 tests verts.
`flutter analyze` : 0 erreur, 0 warning.

---

### 3.38 Export multi-format (branche `feature/export-multi-format`)

Bouton « Exporter » dans le détail d'une session. PR #38, mergée dans `master`
le 14 décembre 2026.

| Fichier | Rôle |
|---------|------|
| `history/data/services/session_exporter.dart` | `SessionExporter._()` — pur formatage (`.asPlainText`, `.asMarkdown`, `.suggestedFileName`) |
| `history/presentation/pages/history_detail_page.dart` | Bouton Export + `_showExportSheet()`, `_shareAsTxt`, `_shareAsMd`, `_copyMarkdown`, `_ExportBottomSheet` |
| `pubspec.yaml` | `share_plus: ^10.0.3` |
| `l10n/app_fr.arb` + `app_en.arb` | 6 clés (export, formats .txt / .md, copier) |

Décisions :

- **`share_plus` uniquement** : zéro `.so`, BSD-3, Android share sheet natif ;
  export PDF reporté.
- **`SessionExporter` pur** : aucune I/O, aucune dépendance framework ; testé
  en isolation.
- **Fichier temporaire** via `path_provider` (déjà dans `pubspec.yaml`) puis
  `Share.shareXFiles` : conforme à l'API v10 (`Share`, non `SharePlus`).

`flutter analyze` : 0 erreur, 0 warning.

---

### 3.39 Post-traitements à la carte (branche `feature/post-treatments`)

6 transformations on-device accessibles depuis la page de détail d'une session.
En PR vers `master`.

| Fichier | Rôle |
|---------|------|
| `dictation/domain/enums/transform_type.dart` | Ajout de `TransformType.translate` (FR→EN / EN→FR selon langue de la session) |
| `dictation/data/services/prompts.dart` | Entrée `translate` dans `kTransformPrompts` |
| `dictation/presentation/widgets/dictation_transform_chips.dart` | Case `translate` dans le switch de libellés |
| `history/presentation/providers/history_transform_notifier.dart` | `HistoryTransformState` + `HistoryTransform` (family `@riverpod uid`) : charge la session, streame les tokens, persiste le résultat, invalide `historyProvider` |
| `history/presentation/pages/history_detail_page.dart` | Section Post-traitements : `_PostTreatmentSection`, `_PostTreatmentChips`, `_TransformDiffText`, `_transformTypeLabel` |
| `l10n/app_fr.arb` + `app_en.arb` | 4 clés (`dictationTransformTranslate`, `historyPostTreatmentsTitle`, `historyPostTransformResultLabel`, `historyTransformCopied`) |

Décisions :

- **`HistoryTransform` family** : paramétré par `uid`, déconnecté du
  `DictationNotifier` (qui ne connaît que l'état de la dictée en cours) ; chaque
  page de détail dispose de son propre notifier, détruit à la navigation retour.
- **Guards `ref.mounted`** après chaque gap asynchrone : même pattern que
  `_generateTitle`, évite « Ref after dispose ».
- **Diff mot-à-mot** : `wordDiff(original, result)` depuis
  `dictation/data/services/word_diff.dart` (non-UI, importable depuis history) ;
  widget `_TransformDiffText` local à la page (vert = ajouté, rouge barré = retiré).
- **Langue de la session** : le prompt utilise `session.language` (non les réglages
  actuels), pour cohérence avec la transcription d'origine.

`flutter analyze` : 0 erreur, 0 warning.

### 3.40 Profils de dictée (branche `feature/dictation-profiles`)

4 profils contextuels (`quickNote`, `email`, `meeting`, `formalLetter`) qui
adaptent le prompt de nettoyage LLM à l'usage visé.
En PR vers `master`.

| Fichier | Rôle |
|---------|------|
| `dictation/domain/enums/dictation_profile.dart` | Enum `DictationProfile` (4 valeurs) |
| `dictation/domain/enums/index.dart` | Barrel mis à jour |
| `dictation/data/services/prompts.dart` | `buildCleanPrompt` accepte `profile` ; `_profileModifier()` ajoute le modificateur de contexte |
| `dictation/presentation/providers/dictation_notifier.dart` | `_clean()` passe `profile: settings.dictationProfile` |
| `dictation/presentation/pages/dictation_page.dart` | `_IdleView` → `ConsumerWidget` + `_IdleProfileChips` (ChoiceChips) |
| `settings/domain/entities/app_settings.dart` | Champ `dictationProfile` |
| `settings/data/models/app_settings_model.dart` | Sérialisation JSON avec `_enumByName` (rétrocompat) |
| `settings/presentation/providers/settings_providers.dart` | `setDictationProfile()` |
| `settings/presentation/pages/settings_page.dart` | `_ProfileChips` dans la section Dictation |
| `l10n/app_fr.arb` + `app_en.arb` | 7 clés (libellés profils + section réglages) |

Décisions :

- **`quickNote` par défaut** : anciens JSON sans ce champ dé-sérialisent proprement
  vers `quickNote` via le fallback `_enumByName`.
- **Modificateur contextuel additionnel** : `quickNote` retourne `""` (pas de modificateur) ;
  les 3 autres profils ajoutent une ligne `\nContexte : …` au prompt système.
- **Sélecteur idle** : 4 `ChoiceChip` sous l'indicateur micro pour changer de profil
  avant d'enregistrer, sans quitter l'écran.
- **Sélecteur réglages** : accessible aussi depuis la page Réglages comme valeur par
  défaut persistante.

`flutter analyze` : 0 erreur, 0 warning (2 infos dans les fichiers l10n générés,
tolérées per AGENTS.md §8).

### 3.41 Déchargement LLM après inactivité (branche `feature/llm-unload-timer`)

Timer dans `DictationNotifier` : après chaque inférence, un compte à rebours
déclenche `llm.unload()` ; le rechargement est transparent au prochain appel.
En PR vers `master`.

| Fichier | Rôle |
|---------|------|
| `dictation/presentation/providers/dictation_notifier.dart` | `_scheduleUnload` / `_cancelUnload` / `_doUnload` ; timer annulé sur `start()`, `_loadLlm`, dispose ; resetté en fin de chaque inférence (succès et erreur) |
| `settings/presentation/pages/settings_page.dart` | Ajout de `0` (Jamais) dans `kUnloadMinuteOptions` ; label spécifique dans le `SegmentedButton` |
| `l10n/app_fr.arb` + `app_en.arb` | Clé `settingsUnloadNever` |

Décisions :

- **`minutes == 0` = jamais décharger** : `_scheduleUnload` retourne sans créer
  de timer quand `inactivityUnloadMinutes <= 0`.
- **Rechargement transparent** : `_llmPath` et `_llmLoading` sont remis à `null`
  dans `_doUnload` ; le prochain `_ensureLlm` recharge comme au premier appel.
- **Annulation sur `start()`** : si l'utilisateur redémarre une dictée avant
  l'expiration, le timer est annulé immédiatement pour éviter un déchargement
  pendant la capture.

`flutter analyze` : 0 erreur, 0 warning.

---

## 4. Prochaines étapes (ordre recommandé)

1. **Sprint 1.2 — couche IA et modèles** (en cours)
   - [x] `crypto` + `LocalModelManagerDataSource` (chemins, tailles, SHA-256)
   - [x] `DioModelDownloader` : reprise `.part` / `Range`, vérification finale
   - [x] `AiModelRepositoryImpl` + `aiModelRepositoryProvider`
   - [x] `DeviceCapabilityProbe` (seuils du POC) + `detectedTierProvider`
   - [x] `onboarding_providers.dart` (`OnboardingStatus` + orchestration)
   - [x] ajouter `sherpa_onnx`, `flutter_edge_ai_litertlm` (`llamadart` restant)
   - [x] implémenter `SherpaAsrDataSource`, `EdgeAiLlmDataSource`
   - [x] orchestrer le pipeline (`Dictation`) et poser l'écran de dictée
2. **Sprint 1.3 → 1.6** :
   - [x] coquille à onglets (`AppShell`) et écran de dictée
   - [x] parcours de premier lancement et garde de routeur
   - [ ] écrans historique / dictionnaire, réglages, release interne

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
- **Stockage local** : préférences partagées uniquement, clés `StorageKey` réduites
  aux besoins réels ; le routage vers un coffre chiffré reviendra avec le mode cloud.
- **Modèles IA** : catalogue unique dans `core/constants/model_catalog.dart` ;
  `AiModelConfig.language` est un code ISO, pas `DictationLanguage`, pour éviter
  le cycle `ai` ↔ `dictation`.
- **Progression de téléchargement** : exposée en `Stream<AiModelStatus>` par
  `AiModelRepository`, jamais via un callback dans le domaine.
- **Accès aux réglages** : `settings` est la configuration transversale ; toute
  feature peut lire `settingsProvider` / `currentSettingsProvider`, et `settings`
  n'importe jamais la `presentation/` d'une autre feature (§4.5).
- **Racine des modèles** : `<dossier de support privé>/models`, résolue dans
  `main()` et injectée via `modelsRootProvider` (comme Isar), car `getModelPath`
  est synchrone.
- **`getModelPath`** : fichier pour un bundle unique, dossier pour un modèle
  multi-fichiers — le format attendu diffère entre LiteRT-LM et Sherpa-ONNX.
- **Espace libre** : inconnu (`-1`) tant qu'aucun canal natif `StatFs` n'est écrit ;
  les appelants doivent ignorer la vérification dans ce cas.
- **Téléchargement vérifié** : un fichier sans empreinte SHA-256 ou sans URL est
  refusé, et le `.part` n'est renommé qu'après validation ; l'annulation produit
  une `ModelDownloadCancelledError`, distincte d'un échec réseau.
- **Statut sans hachage** : `statusOf` ne vérifie que présence et taille ; le
  SHA-256 n'est recalculé qu'à l'installation (`prepare`), sinon chaque
  affichage hacherait près d'un gigabyte.
- **Préparation sérialisée** : deux `prepare` simultanés pour un même modèle
  s'enchaînent, le second trouve le modèle installé par le premier.
- **Palier matériel** : lu depuis `/proc/meminfo` (`MemTotal`), sans
  `device_info_plus` ; seuils du POC à 8 Go et 12 Go, mémoire illisible → Tier 1.
- **Vulkan** : `supportsVulkan` renvoie `false` faute d'API Dart fiable ; le
  pipeline LLM utilise OpenCL, une sonde native viendra si un runtime l'exige.
- **Composition inter-features** : un provider peut lire les providers d'une autre
  feature (`onboarding` → `aiModelRepositoryProvider`) ; seules les pages et les
  widgets restent cloisonnés par feature.
- **Onboarding en `Notifier`** : `start()` explicite plutôt qu'un `AsyncNotifier`
  dont le `build()` lancerait le téléchargement dès la première lecture ; la
  progression est agrégée sur les octets de tout le palier.
- **Navigation principale** : quatre onglets (Dictée, Historique, Dictionnaire,
  Réglages) sous `StatefulShellRoute.indexedStack`, chacun avec sa propre pile ;
  la racine redirige vers la dictée et l'onboarding s'y branche au premier
  lancement.
- **Garde d'onboarding** : `router()` prend un callback `onboardingRequired`
  asynchrone plutôt que de lire les réglages lui-même ; `appRouterProvider` y
  branche `settingsProvider`, ce qui garde `core/` indépendant des features et
  laisse les tests de routeur piloter la garde sans base locale.
- **Préchargement des modèles** : l'ASR se charge à l'ouverture de l'écran de
  dictée (`preload()`), le LLM en tâche de fond juste après ; un échec de
  préchargement laisse l'écran inactif et c'est `start()` qui signale l'erreur.
- **Ressources désignées par nom** : toute ressource Android utilisée par son nom
  depuis Dart (icône de notification, son…) doit être listée dans
  `res/raw/keep.xml`, sinon le shrinker AGP 9 la supprime des builds release.
- **Téléchargement en arrière-plan** : un service Android `dataSync` natif garde
  le processus vivant pendant la préparation des modèles ; Dart reste maître du
  téléchargement, et un refus du service ne l'interrompt jamais.

### Points restants

| Sujet | Détail |
|-------|--------|
| `docs/` ignoré par Git | Le dossier `docs/` est exclu par `.gitignore`, donc les specs ne sont pas versionnées. |
| Dépendances IA | `crypto` et `dio` sont ajoutés ; restent `sherpa_onnx`, `flutter_edge_ai_litertlm`, `llamadart`, `record`, `permission_handler`. `device_info_plus` n'est pas nécessaire : la RAM vient de `/proc/meminfo`. |
| Espace libre | `getAvailableStorageMb` renvoie `-1` : le canal natif `StatFs` reste à écrire (TODO Phase 1). |
| Tests Isar réels | Les mappers sont testés ; les tests CRUD sur une base Isar en mémoire restent à ajouter (binaire natif requis). |
| Catalogue incomplet | `kWhisperBaseFr` / `kWhisperSmallFr` sont des archives `.tar.bz2` sans empreinte (extraction à définir), `kQwen25Int8` n'a pas encore d'URL, `kMiniLMEmbedding` attend la Phase 2. Aucun n'est téléchargé au premier lancement. |
| Accès aux réglages | Résolu : §4.5 autorise toute feature à lire les providers de `settings/presentation` (`settingsProvider`, `currentSettingsProvider`), qui reste la configuration transversale. |
| l10n | 2 infos de dépréciation Flutter subsistent dans les fichiers générés ; elles ne bloquent pas le build. |

---

## 6. Convention pour ajouter une collection Isar

1. Créer le modèle annoté dans `features/<feature>/data/models/`.
2. Ajouter le fichier au barrel `models/index.dart`.
3. Enregistrer son `*Schema` dans `kIsarSchemas`
   (`lib/shared/data/sources/isar_database.dart`).
4. Lancer `dart run build_runner build`.
5. Exposer le modèle via un datasource + repository, puis un provider Riverpod.
6. Ne jamais importer `presentation/` d'une autre feature.
