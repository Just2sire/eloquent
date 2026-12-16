# Eloquent

> **Application de dictée vocale IA 100 % on-device (offline-first) pour Android.**  
> Transcrivez la parole en temps réel et sublimez votre texte grâce à un LLM local — aucun octet ne quitte votre appareil.

---

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20(API%2028+)-3DDC84?logo=android&logoColor=white)](https://android.com)
[![Architecture](https://img.shields.io/badge/Architecture-FDD%20%7C%20Clean-orange)](#architecture)
[![Privacy](https://img.shields.io/badge/Privacy-100%25%20On--Device-success)](#confidentialité--offline-first)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## À propos d'Eloquent

Inspiré de l'initiative *Google AI Edge Eloquent* (réservée à iOS et macOS), **Eloquent** apporte sur Android une solution moderne de dictée vocale intelligente fonctionnant en totale autonomie.

Les solutions de dictée classiques transcrivent littéralement la parole brute, incluant hésitations, répétitions (« euh », faux départs) et absence de ponctuation naturelle. Eloquent associe la reconnaissance vocale en streaming (ASR) à la puissance d'un petit modèle de langage (LLM) exécuté directement sur le CPU/GPU de votre smartphone pour restituer l'intention exacte du locuteur dans un texte propre, structuré et prêt à l'emploi.

### Zéro cloud, zéro compromis

- **100 % hors-ligne** : aucune transcription n'est envoyée à des serveurs distants.
- **Respect absolu de la vie privée** : pas de compte obligatoire, pas de télémétrie, pas de traçage.
- **Réseau uniquement pour les modèles** : la connexion Internet ne sert qu'au téléchargement initial des modèles IA (ou au mode cloud optionnel s'il est explicitement activé par l'utilisateur).

---

## Fonctionnalités

### Dictée vocale

- **Transcription temps réel en continu** : reconnaissance vocale streaming via Sherpa-ONNX et Zipformer (français et anglais).
- **Nettoyage automatique par LLM local** : suppression des tics de langage (« euh », « hum »), correction des accords, ponctuation et mise en forme intelligente, via LiteRT-LM accéléré OpenCL GPU.
- **4 profils de dictée** : contextualisez le nettoyage avant d'enregistrer.
  - **Note rapide** — transcription fidèle et allégée.
  - **Email** — ton professionnel, mise en forme email.
  - **Réunion** — structuration des points discutés.
  - **Lettre formelle** — registre soutenu et structure épistolaire.

### Transformations de texte

6 outils applicables à la volée sur le texte nettoyé, aussi bien en fin de dictée que sur n'importe quelle session de l'historique :

| Transformation | Description |
|---|---|
| Formel | Registre soigné et professionnel |
| Résumé | Condensé clair des propos |
| Plus court | Version condensée |
| Plus long | Développement plus détaillé |
| Points clés | Synthèse en liste à puces |
| Traduire | FR → EN ou EN → FR selon la langue de la session |

Le résultat s'affiche avec un diff mot-à-mot (ajouts en vert, suppressions barrées en rouge) pour comparer avant/après en un coup d'œil.

### Historique des sessions

- **Titres automatiques** : le LLM génère un titre court (5-7 mots) en arrière-plan après chaque dictée.
- **Tags libres** : étiquetez vos sessions pour les retrouver facilement.
- **Recherche full-text** : filtrage en mémoire sur le titre, le texte brut, le texte nettoyé et les tags.
- **Post-traitements** : relancez n'importe laquelle des 6 transformations sur une session passée, depuis son écran de détail.
- **Export multi-format** : partagez via la feuille de partage Android en `.txt` ou `.md`, ou copiez le Markdown dans le presse-papier.

### Dictionnaire personnalisé

- Ajout de mots métier, acronymes et noms propres injectés contextuellement dans le prompt de nettoyage.
- **Catégories & collections** : organisez vos mots par catégorie, naviguez entre la liste plate et la vue groupée par collection.

### Gestion intelligente des ressources

- **Adaptation matérielle automatique (tiering)** : détection de la RAM et des capacités GPU pour charger le modèle optimal.
- **Préchargement anticipé** : les modèles ASR et LLM se chargent dès l'ouverture de l'écran de dictée pour un premier appui instantané.
- **Téléchargement en arrière-plan** : un service Android maintient le téléchargement des modèles même lorsque l'application est en arrière-plan.
- **Déchargement automatique après inactivité** : le LLM libère sa mémoire (~2 Go RAM) après N minutes sans usage (1, 5, 10 min ou jamais) ; rechargement transparent au prochain appel.

---

## Stack technique

| Composant | Technologie | Rôle |
|---|---|---|
| **Framework** | Flutter stable (Dart `^3.14`) | UI multiplateforme |
| **Gestion d'état** | Riverpod 3 (`flutter_riverpod`, `riverpod_annotation`) | Notifiers immuables, injection de dépendances |
| **Navigation** | `go_router` 18 | Routage déclaratif typé |
| **Base de données** | `isar_community` 3.4 | Stockage NoSQL on-device (sessions, dictionnaire) |
| **ASR** | `sherpa_onnx` + Zipformer FR/EN | Transcription audio streaming on-device |
| **LLM** | `flutter_edge_ai_litertlm` (LiteRT-LM, GPU OpenCL) | Inférence locale accélérée |
| **LLM alternatif** | `llamadart` | Inférence GGUF CPU (fallback) |
| **Préférences** | `shared_preferences` | Réglages persistants (JSON) |
| **Partage** | `share_plus` | Export via la feuille de partage Android |
| **Internationalisation** | `flutter_localizations` + ARB (FR/EN) | Support bilingue complet |

---

## Architecture

Eloquent repose sur une architecture **Feature-Driven Development (FDD)** couplée aux principes de la **Clean Architecture**.

```
lib/
├── core/              # Configurations globales : thème, constantes, erreurs, routes, utils
├── features/
│   ├── ai/            # Infrastructure IA : détection hardware, téléchargement & gestion modèles
│   ├── dictation/     # Cœur : capture micro, streaming ASR, pipeline LLM, transformations
│   ├── dictionary/    # CRUD dictionnaire personnalisé avec catégories (Isar)
│   ├── history/       # Historique des sessions, détail, post-traitements, export (Isar)
│   ├── onboarding/    # Premier lancement et téléchargement guidé des modèles
│   └── settings/      # Préférences utilisateur persistées
├── l10n/              # Fichiers ARB (FR source + EN) et fichiers générés
└── shared/            # Composants, layouts, services et providers transversaux
```

Chaque feature applique la séparation en couches :

- `data/` — datasources (abstractions et implémentations co-localisées), modèles Isar, repositories.
- `domain/` — entités pures, enums, interfaces de repositories, use cases.
- `presentation/` — Notifiers Riverpod, pages et widgets dédiés.

---

## Prérequis matériels

| Critère | Valeur |
|---|---|
| OS | Android 9.0 (API 28) minimum |
| Architecture | `arm64-v8a` (64-bit) |
| RAM minimale | 4 Go (ASR + LLM quantifié) |
| RAM recommandée | 8 Go+ (ASR streaming complet + accélération OpenCL GPU) |

---

## Démarrage

### 1. Cloner le dépôt

```bash
git clone https://github.com/Just2sire/eloquent.git
cd eloquent
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Générer le code (Riverpod + Isar)

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Générer les traductions

```bash
flutter gen-l10n
```

---

## Commandes utiles

```bash
# Lancer en debug sur un device connecté
flutter run

# Tests unitaires
flutter test

# Analyse statique
flutter analyze

# Build APK release (arm64)
flutter build apk --release --target-platform android-arm64

# Build APK split par ABI
flutter build apk --release --split-per-abi
```

Les APK générés se trouvent dans `build/app/outputs/flutter-apk/`.

---

## Confidentialité & offline-first

Eloquent a été conçu dès le premier jour selon le paradigme **Privacy by Design** :

1. **Traitement 100 % local** : votre voix et vos textes ne transitent par aucun serveur externe.
2. **Stockage isolé** : vos données restent dans le bac à sable applicatif de votre smartphone via Isar.
3. **Contrôle absolu** : exportez ou supprimez vos transcriptions et dictionnaires à tout moment.

---

## Auteur & contributions

Conçu et développé par **Kossi Desiré Komla** ([@Just2sire](https://github.com/Just2sire)).

Les contributions, suggestions et retours d'expérience sont les bienvenus via les [Issues](https://github.com/Just2sire/eloquent/issues) ou les [Pull Requests](https://github.com/Just2sire/eloquent/pulls).

---

## Licence

Ce projet est distribué sous licence MIT. Consultez le fichier [LICENSE](LICENSE) pour plus d'informations.
