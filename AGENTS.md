# AGENTS.md — Règles pour agents IA
## Projet Eloquent — Application de dictée vocale IA 100 % locale (offline-first) Android 

> Ce fichier est lu par tout agent IA (Claude Code, Cursor, Copilot, etc.) avant de travailler sur ce projet.  
> **Lire ce fichier en entier avant d'écrire la moindre ligne de code.**

---

## Contexte du projet

**Eloquent** est une application Flutter Android de dictée vocale **100 % on-device** (offline-first).  
Elle transcrit la parole en temps réel (Sherpa-ONNX + Zipformer FR), puis nettoie le texte via un LLM local (flutter_edge_ai LiteRT-LM + modèles `.litertlm`), sans envoyer la moindre donnée à un serveur.

- Auteur : Kossi Desiré Komla (`github.com/Just2sire`)
- Stack : Flutter / Dart · Riverpod 2 · Isar · Sherpa-ONNX · flutter_edge_ai (LiteRT-LM) · llamadart (GGUF alt.) · ONNX Runtime
- Référence architecture : `specs-techniques.md`
- Référence planning : `plan-implementation.md`
- Référence produit : `cahier-charges-eloquent-android.md`

---

## Commandes à connaître

```bash
# Lancer l'app en debug sur un device connecté
flutter run

# Build APK release (arm64 uniquement — le device cible)
flutter build apk --release --target-platform android-arm64

# Tests unitaires
flutter test

# Tests d'intégration (device connecté requis)
flutter test integration_test/

# Génération de code (Riverpod + Isar)
dart run build_runner build --delete-conflicting-outputs

# Vérifier les lints
flutter analyze

# Note : plus de compilation CMake/NDK pour le LLM.
# flutter_edge_ai_litertlm utilise des AAR pré-compilés (LiteRT-LM + OpenCL GPU).
# llamadart (GGUF alternatif) est également un package pub sans NDK requis.
```

---

## Structure des dossiers — ce qui ne bouge pas

Architecture **FDD (Feature-Driven Development)** — les features sont l'unité primaire.

```
lib/
├── core/              ← config app-wide : constantes, erreurs, extensions, routing, theme, utils
├── features/
│   ├── ai/            ← infrastructure IA : capability probe, model manager, downloader
│   ├── dictation/     ← pipeline cœur : ASR datasource, LLM datasource, prompts, use cases
│   ├── history/       ← CRUD sessions de transcription (Isar)
│   ├── dictionary/    ← CRUD dictionnaire personnalisé (Isar)
│   ├── onboarding/    ← premier lancement, orchestration téléchargement modèles
│   └── settings/      ← AppSettings (tier, langue, cloud mode…)
├── l10n/              ← fichiers .arb (FR + EN)
└── shared/            ← datasources et widgets réutilisables entre features
```

Chaque feature suit invariablement cette structure interne :

```
[feature]/
├── data/
│   ├── datasources/   ← interface abstraite + implémentation(s) co-localisées
│   ├── models/        ← modèles de données annotés (Isar @collection, JSON…)
│   ├── repositories/  ← implémentations des repository interfaces
│   └── services/      ← services internes à la feature (ex: prompts.dart)
├── domain/
│   ├── entities/      ← entités pures (sans annotations framework)
│   ├── enums/         ← enums du domaine
│   ├── repositories/  ← interfaces abstraites des repositories
│   └── usecases/      ← use cases (optionnel, selon complexité)
└── presentation/
    ├── pages/         ← écrans (un fichier = un écran)
    ├── providers/     ← Riverpod Notifiers + providers (.dart + .g.dart)
    └── widgets/       ← widgets spécifiques à cette feature
```

**Ne jamais réorganiser cette structure sans accord explicite de l'auteur.**

---

## Règles d'architecture

### 1. Datasources abstraites d'abord

Les interfaces de datasources (`asr_data_source.dart`, `llm_data_source.dart`, `model_downloader.dart`, `model_manager_data_source.dart`) sont les **contrats immuables** du projet.  
- Elles vivent dans `data/datasources/` de leur feature respective, co-localisées avec leurs implémentations.
- Ne **jamais** modifier une interface sans demande explicite.
- Si une fonctionnalité ne rentre pas dans une interface existante, proposer une extension à l'auteur plutôt que modifier l'existant.

### 2. Riverpod — toujours Notifier/AsyncNotifier

- Utiliser exclusivement `Notifier` et `AsyncNotifier` (Riverpod 2). **Jamais** `StateNotifier` ou `ChangeNotifier`.
- Toute la logique métier vit dans les Notifiers — **pas dans les widgets**.
- Les widgets ne font que `ref.watch()` et `ref.read()`. Ils n'appellent jamais un service directement.

### 3. Pas de logique dans les widgets

- Un widget reçoit des données via `ref.watch(provider)` et envoie des événements via `ref.read(provider.notifier).methode()`.
- Les widgets ne font jamais d'I/O, d'inférence, ni de calcul lourd.
- Les `AsyncValue` s'affichent avec `.when(data:, loading:, error:)`.

### 4. Datasources = singletons via Provider

- Chaque datasource (AsrDataSource, LlmDataSource, ModelDownloader, ModelManagerDataSource…) est instancié une seule fois via un `Provider` dans `presentation/providers/` de sa feature.
- Ne jamais instancier un datasource directement dans un widget ou un Notifier — toujours passer par `ref.read(asrDataSourceProvider)`.

### 5. Dépendances inter-features — sens unique

- `dictation` peut dépendre des entités de `ai` (AiModelConfig, DeviceTier, AiModelStatus).
- `onboarding` peut dépendre du repository de `ai` (AiModelRepository).
- `dictation` peut dépendre des repositories de `history` et `dictionary` (pour sauvegarder les sessions et lire les mots custom).
- **Interdit :** dépendances circulaires. `presentation/` d'une feature ne doit **jamais** importer `presentation/` d'une autre feature.

### 6. Couche native — terrain interdit sans instruction

- `android/app/build.gradle` : ne **jamais** modifier sans instruction explicite (minSdkVersion 28 requis par `flutter_edge_ai_litertlm` — ne pas rétrograder).
- Si un bug nécessite un changement natif, **signaler** à l'auteur et attendre validation.
- Ne pas ajouter de dépendances Gradle non listées dans `specs-techniques.md`.

---

## Conventions de code Dart/Flutter

### Nommage

| Élément | Convention | Exemple |
|---------|-----------|---------|
| Classes / Enums | PascalCase | `DictationNotifier`, `TransformType` |
| Fichiers | snake_case | `dictation_provider.dart` |
| Variables / Méthodes | camelCase | `rawText`, `startRecording()` |
| Constantes | kPascalCase | `kWhisperSmallFr`, `kTransformPrompts` |
| Providers | camelCase + suffix | `dictationProvider`, `llmServiceProvider` |

### Commentaires

- **Un seul commentaire bref au-dessus de chaque classe** (ce qu'elle fait en une ligne).
- **Pas de doc comment (`///`) sur chaque champ, getter ou constante** — c'est du bruit.
- Les blocs de logique complexe peuvent avoir un commentaire inline `//` si c'est vraiment non-évident.
- **Pas de TODO laissé sans ticket** — si une tâche est reportée, l'identifier explicitement : `// TODO(Just2sire): [Phase 2] Implémenter ...`

```dart
// ✅ Correct
/// Nettoie la transcription brute via LiteRT-LM local.
class EdgeAiLlmDataSource implements LlmDataSource { ... }

// ❌ Interdit
/// The raw text before cleaning.
/// This field holds the raw string from ASR.
/// It is never null after recording stops.
final String rawText;
```

### Gestion des erreurs

- Toutes les erreurs métier sont des sous-classes de `AppError` (sealed class dans `lib/core/errors/app_error.dart`).
- Ne **jamais** laisser une exception non typée remonter jusqu'à l'UI.
- Chaque méthode de service qui peut échouer retourne `Future<T>` et lève une `AppError` explicite.
- Dans les Notifiers : attraper, convertir en `AppError`, passer à l'état `DictationError`.

```dart
// ✅ Correct
try {
  await _llm.load(path);
} on Exception catch (e) {
  throw LLMInferenceError(e.toString());
}

// ❌ Interdit
await _llm.load(path); // laisser exploser sans catch
```

### Null safety

- Pas de `!` (bang operator) sauf si l'impossibilité de null est **prouvée localement**.
- Préférer `?.`, `??`, `if (x != null)`.
- Les modèles Isar utilisent `late` uniquement sur les champs initialisés avant tout accès.

### Imports

- Ordre : dart:*, package:flutter/*, packages externes, imports internes.
- Pas d'import wildcard (`import 'package:x/x.dart'` au niveau du dossier).
- Utiliser des imports relatifs pour le code interne du projet.

---

## Gestion des modèles IA

- Les chemins des modèles ne sont **jamais** hardcodés dans les services.
- Toujours passer par `modelManager.getModelPath(config)`.
- Les modèles ne sont jamais chargés dans le thread principal — toujours dans un `Isolate` ou un thread natif.
- Le chargement LLM doit mettre à jour le provider `modelStateProvider` pour que l'UI reflète l'état.

---

## Ce qu'il ne faut JAMAIS faire

| ❌ Interdit | Raison |
|------------|--------|
| Ajouter un package pub.dev non listé dans `specs-techniques.md` | Toute dépendance doit être validée (taille .so, licence, compatibilité Android) |
| Modifier une interface abstraite de service | Casser le contrat casse toutes les implémentations |
| Mettre de la logique métier dans un widget | Viole l'architecture Riverpod |
| Hardcoder une URL de modèle ou un checksum hors de `model_catalog.dart` | Duplication, maintenance impossible |
| Lancer une inférence sur le main thread | ANR garanti (Application Not Responding) |
| Utiliser `BuildContext` dans un Notifier | Anti-pattern Riverpod |
| Supprimer des membres existants d'une classe sans demande | L'auteur a ses raisons — toujours demander |
| Générer des tests qui mocke tout jusqu'au vide | Les tests doivent tester quelque chose de réel |
| Écrire des commentaires `/// doc` sur chaque champ | Style explicitement refusé par l'auteur |
| Renommer des fichiers ou dossiers sans accord | Casse les imports dans tout le projet |
| Ajouter une abstraction non demandée | YAGNI — ne pas sur-engineerer |

---

## Gestion de l'ambiguïté

Quand une tâche est ambiguë ou qu'une décision technique n'est pas clairement documentée :

1. **Consulter d'abord** `specs-techniques.md` → `plan-implementation.md` → `cahier-charges-eloquent-android.md` dans cet ordre.
2. Si la réponse n'est pas là, **ne pas improviser sur une décision irréversible** (architecture, native, schéma DB).
3. **Signaler clairement** : "Je ne trouve pas de spécification pour X. Voici deux options : A ou B. Laquelle choisir ?"
4. Pour les décisions réversibles et mineures (nom d'une variable, ordre d'un import), décider et documenter en commentaire.

---

## Checklist avant de soumettre du code

- [ ] `flutter analyze` passe sans warning ni erreur
- [ ] `flutter test` passe (tous les tests existants toujours verts)
- [ ] Pas de `print()` laissé dans le code (utiliser un logger ou supprimer)
- [ ] Pas de TODO non explicite
- [ ] Chaque nouvelle classe a son commentaire bref
- [ ] Aucun package ajouté sans être dans `pubspec.yaml` ET dans `specs-techniques.md`
- [ ] Si du code natif a été touché : `flutter clean && flutter build apk` passe

---

## Notes spécifiques par phase

| Phase | Priorité agent | Notes |
|-------|---------------|-------|
| **Phase 0 (POC)** | Rapidité > propreté | Du code exploratoire est acceptable, dans des dossiers `poc_*/` séparés |
| **Phase 1 (MVP)** | Respect strict de l'architecture | Chaque fichier dans son bon dossier, interfaces respectées |
| **Phase 2+** | Évolution contrôlée | Toute nouvelle feature part d'une issue/ticket — pas de code spontané |

---

*Dernière mise à jour : 20 novembre 2026 — Just2sire*