# 🎙️ Eloquent

> **Application de dictée vocale IA 100 % on-device (offline-first) pour Android.**  
> Transcrivez la parole en temps réel et sublimez votre texte grâce à un LLM local, sans qu'aucun octet ne quitte votre appareil.

---

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20(API%2028+)-3DDC84?logo=android&logoColor=white)](https://android.com)
[![Architecture](https://img.shields.io/badge/Architecture-FDD%20%7C%20Clean-orange)](#-architecture-du-projet)
[![Privacy](https://img.shields.io/badge/Privacy-100%25%20On--Device-success)](#-confidentialit%C3%A9--offline-first)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## 🌟 À propos d'Eloquent

Inspiré de l'initiative *Google AI Edge Eloquent* (réservée à iOS et macOS), **Eloquent** apporte sur Android une solution moderne de dictée vocale intelligente fonctionnant en totale autonomie.

Les solutions de dictée classiques transcrivent littéralement la parole brute, incluant hésitations, répétitions (« euh », faux départs) et absence de ponctuation naturelle. Eloquent associe la reconnaissance vocale en streaming (ASR) à la puissance d'un petit modèle de langage (LLM) exécuté directement sur le CPU/GPU de votre smartphone pour restituer l'intention exacte du locuteur dans un texte propre, structuré et prêt à l'emploi.

### 🛡️ Zéro Cloud, Zéro Compromis
- **100 % hors-ligne** : Aucune transcription n'est envoyée à des serveurs distants.
- **Respect absolu de la vie privée** : Pas de compte obligatoire, pas de télémétrie, pas de traçage.
- **Réseau uniquement pour les modèles** : La connexion Internet ne sert qu'au téléchargement initial des modèles IA (ou au mode cloud optionnel s'il est explicitement activé).

---

## ✨ Fonctionnalités clés

- ⚡ **Transcription temps réel en continu (ASR)** : Reconnaissance vocale streaming ultra-réactive via Sherpa-ONNX et Zipformer (français et anglais).
- 🧠 **Nettoyage automatique par LLM local** : Suppression des tics de langage (« euh », « hum »), correction des accords, ponctuation et mise en forme intelligente.
- 🔄 **Modes de transformation de texte** :
  - **Nettoyage standard** : Correction fluide sans dénaturer le style d'origine.
  - **Points clés (Bullets)** : Synthèse sous forme de liste à puces actionnable.
  - **Professionnel / Formel** : Ton soigné adapté aux emails et rapports.
  - **Résumé** : Condensé clair et direct des propos dictés.
- 📋 **Copie et partage instantanés** : Copie automatique dans le presse-papier dès la fin du traitement.
- 📚 **Dictionnaire personnalisé** : Enrichissement du vocabulaire métier, acronymes, noms propres et jargon technique injectés contextuellement.
- 🗂️ **Historique local complet** : Sauvegarde locale haute performance des sessions avec Isar Database (recherche, tri, réutilisation).
- ⚙️ **Adaptation matérielle automatique (Tiering)** : Détection de la RAM et des capacités d'accélération (Vulkan / OpenCL GPU) pour charger le modèle optimal.

---

## 🏗️ Stack Technique & Architecture

Eloquent repose sur une architecture **Feature-Driven Development (FDD)** couplée aux principes de la **Clean Architecture**, assurant modularité, testabilité et évolutivité.

### Technologies employées

| Composant | Technologie / Librairie | Rôle |
|---|---|---|
| **Framework** | Flutter stable (Dart `^3.14`) | UI multiplateforme haute performance |
| **Gestion d'état** | Riverpod 3 (`flutter_riverpod`, `riverpod_annotation`) | Notifiers immuables, DI et compilation avec `build_runner` |
| **Navigation** | `go_router` 18 | Routage déclaratif et typé |
| **Base de données** | `isar_community` (Isar 3.4) | Stockage NoSQL on-device ultra-rapide |
| **ASR (Reconnaissance vocale)** | `sherpa_onnx` (Zipformer FR/EN) | Transcription audio streaming on-device |
| **LLM (Traitement de texte)** | `flutter_edge_ai_litertlm` (LiteRT-LM) | Inférence locale accélérée OpenCL GPU |
| **Alternative LLM (Fallback)** | `llamadart` | Inférence GGUF CPU pure |
| **Internationalisation** | `flutter_localizations`, ARB (FR/EN) | Support bilingue natif |
| **Icônes & Typographies** | `lucide_icons_flutter`, Poppins, Plus Jakarta Sans | Expérience visuelle moderne et soignée |

---

## 📐 Architecture du Projet

```
lib/
├── core/                  # Configurations globales (thème, constantes, erreurs, routes, utils)
│   ├── constants/         # Catalogue des modèles et clés d'état
│   ├── errors/            # Classes scellées AppError
│   ├── routing/           # Configuration GoRouter
│   └── theme/             # Design Tokens (AppColors, AppSpacing, AppTextStyles, AppTheme)
│
├── features/              # Modules fonctionnels indépendants (FDD)
│   ├── ai/                # Infrastructure IA (détection hardware, téléchargement & gestion des modèles)
│   ├── dictation/         # Cœur : capture micro, streaming ASR, pipeline LLM, transformation
│   ├── dictionary/        # CRUD et gestion du dictionnaire personnalisé (Isar)
│   ├── history/           # Historique des transcriptions et détail des sessions (Isar)
│   ├── onboarding/        # Première configuration et téléchargement guidé des modèles
│   └── settings/          # Préférences utilisateur (langue, modèle sélectionné, options)
│
├── l10n/                  # Fichiers de localisation ARB (FR source + EN)
└── shared/                # Composants, layouts et services transversaux partagés
```

Chaque feature applique la séparation en couches :
- `data/` : Datasources (abstractions et implémentations co-localisées), modèles Isar, repositories.
- `domain/` : Entités pures, énumérations, interfaces de repositories et cas d'usage (`usecases`).
- `presentation/` : Notifiers Riverpod, pages et widgets dédiés.

---

## 📱 Prérequis Matériels & Compatibilité

- **Système d'exploitation** : Android 9.0 (API 28) minimum (requis par LiteRT-LM).
- **Architecture processeur** : `arm64-v8a` (appareils 64-bit).
- **Mémoire vive (RAM)** :
  - **Minimum recommandé** : 4 Go de RAM (Tier 1 : ASR léger + LLM quantifié CPU).
  - **Recommandé** : 6 à 8 Go de RAM (Tier 2/3 : ASR streaming complet + accélération GPU OpenCL).

---

## 🚀 Démarrage & Installation

### 1. Cloner le dépôt
```bash
git clone https://github.com/Just2sire/eloquent.git
cd eloquent
```

### 2. Installer les dépendances
```bash
flutter pub get
```

### 3. Génération du code (Riverpod & Isar)
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Génération des fichiers de traduction
```bash
flutter gen-l10n
```

---

## 🔨 Commandes Utiles

### Lancer l'application en mode debug
```bash
flutter run
```

### Exécuter les tests unitaires
```bash
flutter test
```

### Analyse statique du code (linter)
```bash
flutter analyze
```

### Compiler les APKs de production (Release)

Pour optimiser la taille du fichier téléchargé selon l'architecture du processeur :

```bash
# Générer un APK distinct par ABI (armeabi-v7a, arm64-v8a, x86_64)
flutter build apk --release --split-per-abi

# Ou cibler spécifiquement les appareils 64-bit modernes (arm64-v8a)
flutter build apk --release --target-platform android-arm64
```

Les APK générés se trouvent dans `build/app/outputs/flutter-apk/`.

---

## 🔒 Confidentialité & Offline-First

Eloquent a été conçu dès le premier jour selon le paradigme **Privacy by Design** :
1. **Traitement 100 % local** : Votre voix et vos textes ne transitent par aucun serveur externe.
2. **Stockage isolé** : Vos données restent dans le bac à sable applicatif de votre smartphone via Isar Database.
3. **Contrôle absolu** : Vous pouvez exporter ou supprimer vos transcriptions et dictionnaires à tout moment.

---

## 👥 Auteur & Contributions

Conçu et développé par **Kossi Desiré Komla** ([@Just2sire](https://github.com/Just2sire)).

Les contributions, suggestions et retours d'expérience sont les bienvenus via les [Issues](https://github.com/Just2sire/eloquent/issues) ou les [Pull Requests](https://github.com/Just2sire/eloquent/pulls).

---

## 📄 Licence

Ce projet est distribué sous licence MIT. Consultez le fichier [LICENSE](LICENSE) pour plus d'informations.
