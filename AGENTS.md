# AGENTS.md — Règles pour agents IA
## Projet Eloquent — Application de dictée vocale IA 100 % locale (offline-first) Android

> Ce fichier est lu par tout agent IA (Claude Code, Cursor, Copilot, OpenCode, etc.) avant de travailler sur ce projet.
> **Lire ce fichier en entier avant d'écrire la moindre ligne de code.**
>
> Il fusionne les règles propres à Eloquent et les conventions Flutter du skill
> `flutter-coding`, adaptées au code réel du dépôt. En cas de divergence, **ce
> document fait foi**.

---

## 1. Contexte et stack

**Eloquent** est une application Flutter Android de dictée vocale **100 % on-device**
(offline-first). Elle transcrit la parole en temps réel (Sherpa-ONNX + Zipformer FR),
puis nettoie le texte via un LLM local (flutter_edge_ai LiteRT-LM + modèles `.litertlm`),
sans envoyer la moindre donnée à un serveur.

- Auteur : Kossi Desiré Komla (`github.com/Just2sire`)
- **Aucun backend, aucun compte, aucune télémétrie.** Les données restent sur l'appareil.
  Le réseau ne sert qu'au téléchargement des modèles (et, en Phase 2, au mode cloud
  explicitement activé par l'utilisateur).
- Référence architecture : `docs/specs-techniques.md`
- Référence planning : `docs/plan-implementation.md`
- Référence produit : `docs/cahier-charges-eloquent.md`

| Domaine | Choix |
|---|---|
| Framework | Flutter stable / Dart `^3.14` |
| État | **Riverpod 3** (`flutter_riverpod ^3.4`, `riverpod_annotation ^4`, build_runner) |
| Navigation | `go_router` 18 |
| Persistance | **Isar** (`isar_community` 3.4) + `shared_preferences` |
| ASR | Sherpa-ONNX + Zipformer FR |
| LLM | `flutter_edge_ai_litertlm` (LiteRT-LM, GPU OpenCL) + `llamadart` (GGUF alternatif) |
| Embeddings | ONNX Runtime + MiniLM (Phase 2, chargement à la demande) |
| Notifications | `flutter_local_notifications` + `flutter_timezone` |
| i18n | ARB FR (template) + EN, `flutter gen-l10n` |
| Erreurs métier | `AppError` (sealed class, `core/errors/app_error.dart`) |
| Lint | `analysis_options.yaml` strict |

> **Pas de Supabase, pas de backend distant, pas d'authentification.** Toute
> fonctionnalité qui suppose un serveur doit d'abord être validée par l'auteur.

---

## 2. Commandes à connaître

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
dart run build_runner build

# Régénérer les traductions après modification d'un .arb
flutter gen-l10n

# Vérifier les lints
flutter analyze
```

- Plus de compilation CMake/NDK pour le LLM : `flutter_edge_ai_litertlm` utilise des
  AAR pré-compilés (LiteRT-LM + OpenCL GPU).
- `llamadart` (GGUF alternatif) est un package pub sans NDK requis.

---

## 3. Structure du projet — FDD (Feature-Driven Development)

Les features sont l'unité primaire. **Ne jamais réorganiser cette structure sans
accord explicite de l'auteur.**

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
├── l10n/              ← fichiers .arb (FR + EN) et fichiers générés
└── shared/            ← datasources, services et widgets réutilisables entre features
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

### 3.1 Où va quoi

| Ce que j'écris | Emplacement |
|---|---|
| Un nouvel écran / page | `features/<feature>/presentation/pages/` |
| Un widget utilisé par une seule feature | `features/<feature>/presentation/widgets/` |
| Un widget réutilisable entre features | `shared/presentation/widgets/<catégorie>/` |
| Un provider de feature | `features/<feature>/presentation/providers/` |
| Un provider transversal | `shared/presentation/providers/` |
| Une entité métier | `features/<feature>/domain/entities/` |
| Un modèle Isar ou JSON | `features/<feature>/data/models/` |
| Un contrat de repository | `features/<feature>/domain/repositories/` |
| Une implémentation de repository | `features/<feature>/data/repositories/` |
| Un use case | `features/<feature>/domain/usecases/` |
| Un datasource | `features/<feature>/data/datasources/` |
| Constantes, couleurs, thème | `core/` (sous-dossiers dédiés) |

**Règle de promotion :** un widget n'est promu dans `shared/` que s'il est réellement
utilisable **partout** dans l'app. Un widget utile à une seule feature reste dans sa
feature.

### 3.2 Barrel files

Un dossier qui contient plusieurs fichiers Dart expose un `index.dart` qui les exporte.
**Dès qu'un fichier est ajouté dans un dossier de ce type, l'exporter.** Les providers
de `shared/presentation/providers/` sont ré-exportés par son `index.dart`.

Un dossier qui ne contient qu'un seul fichier n'a pas besoin de barrel — l'import direct
est plus lisible.

### 3.3 Fichiers générés

`*.g.dart`, `*.freezed.dart` et `app_localizations*.dart` sont **générés** : ne jamais
les éditer à la main. Régénérer avec :

```bash
dart run build_runner build
flutter gen-l10n
```

### 3.4 Ajouter une collection Isar

1. Créer le modèle annoté dans `features/<feature>/data/models/`.
2. L'ajouter au barrel `models/index.dart`.
3. Enregistrer son `*Schema` dans `kIsarSchemas`
   (`lib/shared/data/sources/isar_database.dart`).
4. Lancer `dart run build_runner build`.
5. Exposer le modèle via un datasource + repository, puis un provider Riverpod.

La base est ouverte dans `main()` et injectée via `isarProvider` (surchargé dans
`ProviderScope`). Ne jamais ouvrir une seconde instance Isar dans une feature.

### 3.5 Code existant

`storage` et `notifications` vivent encore dans `lib/shared/`. Elles y restent jusqu'à
décision contraire. **Tout nouveau code métier** va dans `lib/features/<feature>/`.

---

## 4. Règles d'architecture

### 4.1 Datasources abstraites d'abord

Les interfaces de datasources (`asr_data_source.dart`, `llm_data_source.dart`,
`model_downloader.dart`, `model_manager_data_source.dart`, `history_local_data_source.dart`,
`dict_local_data_source.dart`…) sont les **contrats immuables** du projet.

- Elles vivent dans `data/datasources/` de leur feature, co-localisées avec leurs
  implémentations.
- Ne **jamais** modifier une interface sans demande explicite.
- Si une fonctionnalité ne rentre pas dans une interface existante, proposer une
  extension à l'auteur plutôt que modifier l'existant.

### 4.2 Riverpod — Notifier / AsyncNotifier uniquement

- Utiliser exclusivement `Notifier` et `AsyncNotifier` (Riverpod 3), annotés avec
  `@riverpod` ou `@Riverpod(keepAlive: true)`.
- **Jamais** `StateNotifier` ni `ChangeNotifier`.
- Toute la logique métier vit dans les Notifiers et les use cases — **pas dans les widgets**.
- Les widgets ne font que `ref.watch()` et `ref.read()`. Ils n'appellent jamais un service
  directement.
- `ref.watch` dans `build`, `ref.read` dans les callbacks.
- Après ajout ou modification d'un provider : `dart run build_runner build`.

### 4.3 Pas de logique dans les widgets

- Un widget reçoit des données via `ref.watch(provider)` et envoie des événements via
  `ref.read(provider.notifier).methode()`.
- Les widgets ne font jamais d'I/O, d'inférence, ni de calcul lourd.
- Les `AsyncValue` s'affichent avec `.when(data:, loading:, error:)`.
- Aucun `try/catch` dans un widget autour de logique métier.

### 4.4 Datasources = singletons via Provider

- Chaque datasource (`AsrDataSource`, `LlmDataSource`, `ModelDownloader`,
  `ModelManagerDataSource`, `HistoryLocalDataSource`, `DictLocalDataSource`…) est
  instancié une seule fois via un provider dans `presentation/providers/` de sa feature.
- Ne jamais instancier un datasource directement dans un widget ou un Notifier — toujours
  passer par `ref.read(asrDataSourceProvider)`, `ref.watch(isarProvider)`, etc.

### 4.5 Dépendances inter-features — sens unique

- `dictation` peut dépendre des entités de `ai` (`AiModelConfig`, `DeviceTier`, `AiModelStatus`).
- `onboarding` peut dépendre du repository de `ai` (`AiModelRepository`).
- `dictation` peut dépendre des repositories de `history` et `dictionary` (pour sauvegarder
  les sessions et lire les mots custom).
- **Interdit :** dépendances circulaires.
- **Autorisé :** un provider peut lire les providers d'une autre feature
  (`ref.watch(aiModelRepositoryProvider)` depuis `onboarding`, par exemple). C'est la
  composition Riverpod : le provider est le point d'injection de la feature, et le
  dupliquer ou le contourner créerait une seconde instance du même service.
- **Interdit :** l'UI d'une feature n'importe l'UI d'une autre feature — ni ses
  `pages/`, ni ses `widgets/`. Une page se contente de ses propres widgets et de
  `shared/presentation/widgets/`.
- **Exception `settings` :** `settings` porte la configuration transversale de l'app.
  Ses providers (`settingsProvider`, `currentSettingsProvider`) peuvent être lus depuis
  n'importe quelle page ou provider. En retour, `settings` n'importe **jamais** l'UI
  d'une autre feature : elle ne dépend que des domaines de `ai` et `dictation`.

### 4.6 Couche native — terrain interdit sans instruction

- `android/app/build.gradle.kts` : ne **jamais** modifier sans instruction explicite.
  `minSdk 28` est requis par `flutter_edge_ai_litertlm` — ne pas rétrograder.
- Si un bug nécessite un changement natif, **signaler** à l'auteur et attendre validation.
- Ne pas ajouter de dépendances Gradle non listées dans `specs-techniques.md`.

### 4.7 Gestion des erreurs

- Toutes les erreurs métier sont des sous-classes de `AppError` (`core/errors/app_error.dart`).
- Ne **jamais** laisser une exception non typée remonter jusqu'à l'UI.
- Chaque méthode de service qui peut échouer retourne `Future<T>` et lève une `AppError`
  explicite (`DatabaseError`, `ModelDownloadError`, `LlmInferenceError`…).
- Le datasource est la frontière de capture : il convertit les exceptions brutes
  (Isar, réseau, native) en `AppError`.
- Dans les Notifiers : attraper, convertir en `AppError`, passer à l'état d'erreur.
- Ne jamais ignorer silencieusement une erreur : tout échec est traité visiblement dans
  l'UI ou loggé.

```dart
// ✅ Correct
try {
  await _llm.load(path);
} on Exception catch (e) {
  throw LlmInferenceError(e.toString());
}

// ❌ Interdit
await _llm.load(path); // laisser exploser sans catch
```

> Les helpers `Either`/`Failure` de `shared/data/services/http_service/` sont un reliquat
> de template. Le pipeline offline utilise `AppError` ; ne pas introduire `Either` dans
> les nouvelles features locales.

---

## 5. Conventions de code Dart/Flutter

### 5.1 Lisibilité avant astuce

Le code se lit de haut en bas. Chaque nom, chaque structure doit évoquer « évidemment »
plutôt que « que fait-ce ? ».

- **Noms descriptifs.** `isUserLoggedIn` plutôt que `flag`, `fetchAvailableCourses`
  plutôt que `getData`.
- **Pas de one-liners denses.** Un ternaire imbriqué ou plus long qu'un simple booléen
  se casse en `if/else`.
- **Explicite plutôt qu'implicite.** Paramètres nommés avec des libellés clairs plutôt
  que des arguments positionnels obscurs.
- **Une responsabilité par méthode.** Si un nom contient « et », la méthode fait deux
  choses : scinde-la.

### 5.2 Nommage

| Élément | Convention | Exemple |
|---|---|---|
| Classes / Enums | PascalCase | `DictationNotifier`, `TransformType` |
| Fichiers | snake_case | `dictation_provider.dart` |
| Variables / Méthodes | camelCase | `rawText`, `startRecording()` |
| Constantes | kPascalCase | `kWhisperSmallFr`, `kTransformPrompts` |
| Providers | camelCase + suffix | `dictationProvider`, `llmServiceProvider` |
| Widgets partagés | préfixe `app_` | `app_scaffold.dart`, `app_text_form_field.dart` |
| Pages | suffixe `_page.dart` | `dictation_page.dart` |

### 5.3 Documentation

- `///` **bref** au-dessus de chaque classe publique : ce que l'élément représente ou
  fait — **jamais comment** il est implémenté.
- Documenter uniquement les paramètres publics **non évidents**.
- **Pas de doc comment sur chaque champ, getter ou constante** — c'est du bruit.
- Les blocs de logique complexe peuvent avoir un commentaire inline `//` si c'est
  vraiment non-évident.
- **Pas de TODO laissé sans ticket** — si une tâche est reportée, l'identifier :
  `// TODO(Just2sire): [Phase 2] Implémenter ...`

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

### 5.4 Imports

`dart:` → `package:` → relatives, séparés par une ligne vide, triés alphabétiquement.

- Dans `lib/`, les imports internes sont **relatifs**.
- Hors de `lib/` (tests, scripts), toujours `package:eloquent/...` — aucun chemin relatif
  vers `lib/`, ce que le lint `avoid_relative_lib_imports` interdit.
- Pas d'import wildcard (`import 'package:x/x.dart'` au niveau du dossier).

### 5.5 Widgets

1. **Jamais de fonction qui retourne un `Widget`.** Toute UI est une classe
   `StatelessWidget` ou `StatefulWidget`. Une fonction court-circuite l'identité de
   widget, provoque des rebuilds inutiles et rend le code difficile à tester.

   ```dart
   // ✗
   Widget _buildHeader(String title) => Padding(child: Text(title));

   // ✓
   /// En-tête de page affichant un titre de section avec le padding standard.
   class PageHeader extends StatelessWidget {
     const PageHeader({super.key, required this.title});

     final String title;

     @override
     Widget build(BuildContext context) =>
         Padding(padding: const EdgeInsets.all(16), child: Text(title));
   }
   ```

2. **Widgets réutilisables = agnostiques.** Ils reçoivent leurs données par constructeur,
   sans dépendance aux providers, modèles ou logique d'une feature précise.

3. **Quand extraire un widget dans son propre fichier**
   - Réutilisable entre features → `shared/presentation/widgets/`
   - Propre à une feature mais long (~100+ lignes, ou la page devient illisible) →
     `features/<feature>/presentation/widgets/`
   - Propre à une feature et court → reste dans le fichier de la page, en classe privée
     (mais toujours une classe widget, jamais une fonction)
   - En cas de doute, extraire.

4. **Catégories de `shared/presentation/widgets/`**

   | Catégorie | Contenu |
   |---|---|
   | `buttons/` | actions tactiles (`app_elevated_button.dart`, `app_outlined_button.dart`) |
   | `inputs/` | champs de formulaire (`app_text_form_field.dart`) |
   | `layouts/` | wrappers structurels (`app_scaffold.dart`) |
   | `others/` | tout le reste (`skeleton.dart`, `app_animated_switcher.dart`) |

5. **Stateless par défaut.** `StatefulWidget` uniquement pour un état local mutable qui
   n'appartient pas à un provider : contrôleurs d'animation, `TextEditingController`,
   `FocusNode`, état de validation. Si l'état est de la logique métier ou des données
   partagées, il va dans un provider Riverpod et le widget reste stateless
   (`ConsumerWidget` / `ConsumerStatefulWidget`).

6. **`const` dès que possible**, `Key` sur tout widget réutilisé, pas de `setState` inutile.

7. **Toujours `AppScaffold`, jamais `Scaffold` nu.** Les écrans utilisent `AppScaffold`
   (`shared/presentation/widgets/layouts/app_scaffold.dart`), qui centralise la zone de
   statut, les insets système, le padding, le scroll et le pull-to-refresh. Seule
   exception : le shell global à onglets, qui compose sa propre `Scaffold` pour héberger
   la barre de navigation.

### 5.6 i18n, logs, thème

- **Textes UI** : toute chaîne visible par l'utilisateur passe par `AppLocalizations`.
  Mettre à jour `app_fr.arb` **et** `app_en.arb` (le FR est le template), puis lancer
  `flutter gen-l10n`. Ne jamais rompre la parité FR/EN.
- **Logs** : passer par `Log.i/Log.d/Log.e` (`core/configs/logger.dart`), jamais `print`.
- **Erreurs** : messages en français dans l'UI, code et logs en anglais.
- **Thème** : couleurs, espacements et styles passent par `core/theme/` (`AppColors`,
  `AppSpacing`, `AppTextStyles`) — pas de couleur ou de padding en dur.
- **Aucune donnée utilisateur ne quitte l'appareil.** Pas de télémétrie, pas d'analytics
  distant, pas de backend.

### 5.7 Null safety

- Pas de `!` (bang operator) sauf si l'impossibilité de null est **prouvée localement**.
- Préférer `?.`, `??`, `if (x != null)`.
- Les modèles Isar utilisent `late` uniquement sur les champs initialisés avant tout accès.

---

## 6. Gestion des modèles IA

- Les chemins des modèles ne sont **jamais** hardcodés dans les services.
- Toujours passer par `modelManager.getModelPath(config)`.
- Les modèles ne sont jamais chargés dans le thread principal — toujours dans un `Isolate`
  ou un thread natif.
- Le chargement LLM doit mettre à jour le provider `modelStateProvider` pour que l'UI
  reflète l'état.
- Les URLs et checksums vivent uniquement dans `core/constants/model_catalog.dart`.

---

## 7. Tests

Les tests miroitent l'arborescence source sous `test/`. Pour
`lib/features/history/data/repositories/history_repository_impl.dart`, le test est
`test/features/history/data/repositories/history_repository_impl_test.dart`.

| Cible | Type de test |
|---|---|
| Use cases et repositories | unitaires — mocker la dépendance, vérifier le chemin nominal **et** le chemin d'échec |
| Providers | unitaires avec `ProviderContainer` + overrides — vérifier les états émis (loading, data, error) |
| Widgets | widget tests pour les widgets interactifs complexes (validation de formulaire, rendu conditionnel, changement d'état) |
| Datasources | unitaires s'ils contiennent une logique métier (cache, mapping). Sinon, tester le repository est plus utile |

### Style

- Structure **Arrange / Act / Assert** clairement séparée.
- Noms de tests descriptifs énonçant le scénario et le résultat attendu :
  `'should return DatabaseError when Isar write fails'`, pas `'test error case'`.
- **Une assertion par test** quand c'est possible. Plusieurs assertions restent
  acceptables si elles vérifient des aspects d'un même résultat ; sinon, scénarios séparés.
- `group()` pour organiser les tests par méthode ou par comportement.
- **Mocker les dépendances externes** — jamais de vrai appel réseau ni de vrai stockage
  en test unitaire.
- **Ne jamais générer des tests qui mockent tout jusqu'au vide.** Les tests doivent
  tester quelque chose de réel.

---

## 8. Commandes de vérification

| Action | Commande | Obligatoire |
|---|---|---|
| Analyse statique | `flutter analyze` | Oui, avant chaque commit et avant chaque PR |
| Tests | `flutter test` | Oui si `test/` contient des tests |
| Régénérer les providers | `dart run build_runner build` | Après modification d'un `@riverpod` ou d'un modèle Isar |
| Régénérer l'i18n | `flutter gen-l10n` | Après modification d'un `.arb` |
| Build Android | `flutter build apk --release --target-platform android-arm64` | Avant une release / après un changement natif |

- `flutter analyze` doit remonter **0 erreur, 0 warning**. Les infos de dépréciation
  provenant de fichiers générés (l10n Flutter) sont tolérées si elles sont documentées.
- Ne jamais contourner un lint (`// ignore:`) sans raison explicite.

---

## 9. Workflow Git — RÈGLES OBLIGATOIRES

### 9.1 Une branche par feature

- `master` = branche stable / release. **Ne pas travailler directement dessus.**
- Chaque feature, correctif ou chantier technique part d'une branche dédiée créée depuis
  `master` à jour :

  ```bash
  git checkout master
  git pull origin master
  git checkout -b feature/<nom-feature>
  ```

- Une branche = **une seule** feature. Ne pas mélanger deux sujets dans la même branche.
- Quand la feature est terminée et testée, elle est **mergée dans `master`** via une PR,
  puis la branche suivante est créée depuis `master` mis à jour.

| Type | Format | Exemple |
|---|---|---|
| Nouvelle fonctionnalité | `feature/<nom>` | `feature/settings` |
| Correctif | `fix/<nom>` | `fix/notification-tap-crash` |
| Travail technique | `chore/<nom>` | `chore/isar-foundation` |
| Refonte | `refactor/<nom>` | `refactor/theme-tokens` |

### 9.2 Commits atomiques

- Un commit = **un seul changement cohérent et vérifiable**.
- Ne jamais laisser une fonctionnalité entière non commitée en fin de session.
- Avant chaque commit :
  1. `git status` / `git diff` pour vérifier qu'aucun fichier non lié n'est inclus.
  2. `flutter analyze` ne doit signaler aucune nouvelle erreur.
  3. Ne jamais commiter de secrets (clé API, token, `.env`, keystore).
- **Interdits** : `git commit -a` (stage tout), commits sans message ou « WIP », commits
  de fichiers générés par accident (`build/`, `.dart_tool/`, `*.iml`, `.idea/`).
- Format des messages — **Conventional Commits**, en anglais, impératif, scope en
  kebab-case :

```text
feat(dictation): add real-time partial transcription
fix(isar): preserve session id when updating a transcript
refactor(history): extract session mapper
test(dictionary): cover empty word rejection
chore(deps): bump isar_community to 3.4.1
docs(agents): document feature branch workflow
```

Scopes usuels : `core`, `router`, `theme`, `storage`, `isar`, `dictation`, `history`,
`dictionary`, `settings`, `onboarding`, `ai`, `notifications`, `providers`, `widgets`,
`l10n`, `android`.

### 9.3 Fin de feature

1. **Vérifier** — `flutter analyze` (0 erreur) et `flutter test`.
2. **Commiter** tout ce qui reste (`git add` ciblé, pas `-a`).
3. **Pousser** la branche : `git push -u origin <branche>`.
4. **Créer la PR vers `master`** :

   ```bash
   gh pr create --base master --head <branche> \
     --title "feat(scope): short summary" --body "..."
   ```

   Corps de PR : contexte, ce qui change, comment tester, captures si UI.
5. **Créer la branche suivante** depuis `master` mis à jour (voir 9.1). Le nom de la
   branche suivante est choisi **avant** de commencer la feature suivante.

---

## 10. Checklist avant de soumettre du code

- [ ] `flutter analyze` passe sans warning ni erreur
- [ ] `flutter test` passe (tous les tests existants toujours verts)
- [ ] Pas de `print()` laissé dans le code (utiliser `Log`)
- [ ] Pas de TODO non explicite
- [ ] Chaque nouvelle classe a son commentaire bref
- [ ] Chaque élément d'UI est une **classe widget** — aucune fonction qui retourne un `Widget`
- [ ] Les widgets réutilisables sont agnostiques et vivent dans `shared/presentation/widgets/`
- [ ] Les widgets longs propres à une feature vivent dans `features/<feature>/presentation/widgets/`
- [ ] Chaque fichier est placé dans la bonne couche et le bon dossier
- [ ] Les barrels `index.dart` sont mis à jour dès qu'un fichier est ajouté
- [ ] Un provider ou un modèle Isar créé/modifié → `build_runner` relancé
- [ ] Un `.arb` modifié → `flutter gen-l10n` relancé et parité FR/EN intacte
- [ ] Textes UI via `AppLocalizations`
- [ ] Aucun package ajouté sans être dans `pubspec.yaml` **ET** dans `specs-techniques.md`
- [ ] Aucune donnée utilisateur envoyée à un serveur
- [ ] Si du code natif a été touché : `flutter clean && flutter build apk` passe
- [ ] Commits atomiques en Conventional Commits, branche dédiée, PR vers `master`
- [ ] `PROGRESS.md` mis à jour

---

## 11. Ce qu'il ne faut JAMAIS faire

| ❌ Interdit | Raison |
|---|---|
| Ajouter un package pub.dev non listé dans `specs-techniques.md` | Toute dépendance doit être validée (taille `.so`, licence, compatibilité Android) |
| Modifier une interface abstraite de service | Casser le contrat casse toutes les implémentations |
| Mettre de la logique métier dans un widget | Viole l'architecture Riverpod |
| Hardcoder une URL de modèle ou un checksum hors de `model_catalog.dart` | Duplication, maintenance impossible |
| Lancer une inférence sur le main thread | ANR garanti (Application Not Responding) |
| Utiliser `BuildContext` dans un Notifier | Anti-pattern Riverpod |
| Supprimer des membres existants d'une classe sans demande | L'auteur a ses raisons — toujours demander |
| Générer des tests qui mockent tout jusqu'au vide | Les tests doivent tester quelque chose de réel |
| Écrire des commentaires `///` sur chaque champ | Style explicitement refusé par l'auteur |
| Renommer des fichiers ou dossiers sans accord | Casse les imports dans tout le projet |
| Ajouter une abstraction non demandée | YAGNI — ne pas sur-engineerer |
| Introduire un backend, une authentification ou une télémétrie | Eloquent est offline-first |
| Commiter directement sur `master` | Le travail passe par une branche de feature et une PR |
| Commiter `build/`, `.dart_tool/`, `.idea/`, `*.iml` | Artefacts locaux |

---

## 12. Gestion de l'ambiguïté

Quand une tâche est ambiguë ou qu'une décision technique n'est pas clairement documentée :

1. **Consulter d'abord** `specs-techniques.md` → `plan-implementation.md` →
   `cahier-charges-eloquent.md` dans cet ordre.
2. Si la réponse n'est pas là, **ne pas improviser sur une décision irréversible**
   (architecture, natif, schéma DB).
3. **Signaler clairement** : « Je ne trouve pas de spécification pour X. Voici deux
   options : A ou B. Laquelle choisir ? »
4. Pour les décisions réversibles et mineures (nom d'une variable, ordre d'un import),
   décider et documenter en commentaire.

---

## 13. Notes spécifiques par phase

| Phase | Priorité agent | Notes |
|---|---|---|
| **Phase 0 (POC)** | Rapidité > propreté | Code exploratoire acceptable, dans des dossiers `poc_*/` séparés |
| **Phase 1 (MVP)** | Respect strict de l'architecture | Chaque fichier dans son bon dossier, interfaces respectées |
| **Phase 2+** | Évolution contrôlée | Toute nouvelle feature part d'une issue/ticket — pas de code spontané |

---

*Dernière mise à jour : 22 novembre 2026 — Just2sire*
