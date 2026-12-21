import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'Eloquent'**
  String get appName;

  /// Libellé du bouton de validation générique
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Libellé du bouton d'annulation
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// Libellé du bouton de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// Libellé du bouton de nouvelle tentative
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// Libellé du bouton de sauvegarde
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// Libellé du bouton de fermeture
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// Libellé du bouton de navigation vers l'étape suivante
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get commonNext;

  /// Libellé du bouton de retour
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// Message affiché pendant le chargement
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// Message d'erreur générique
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get commonError;

  /// Message d'erreur réseau
  ///
  /// In fr, this message translates to:
  /// **'Connexion indisponible. Vérifie ta connexion internet.'**
  String get commonNetworkError;

  /// Bandeau affiché en haut d'un écran quand l'appareil est hors-ligne
  ///
  /// In fr, this message translates to:
  /// **'Hors-ligne — affichage des données en cache'**
  String get commonOfflineBanner;

  /// Séparateur générique entre deux options (ex: entre formulaire et OAuth)
  ///
  /// In fr, this message translates to:
  /// **'Ou'**
  String get commonOr;

  /// Bouton générique affichant la liste complète (ex: tous les sujets du catalogue)
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get commonSeeMore;

  /// Titre générique d'une carte d'information ou de rappel
  ///
  /// In fr, this message translates to:
  /// **'Info'**
  String get commonInfo;

  /// Assemblage d'une date et d'une heure déjà formatées (ex: carte d'historique)
  ///
  /// In fr, this message translates to:
  /// **'{date} à {time}'**
  String commonDateTime(String date, String time);

  /// Bouton pour ignorer l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// Tooltip / libellé d'accessibilité du bouton Passer
  ///
  /// In fr, this message translates to:
  /// **'Ignorer l\'introduction'**
  String get onboardingSkipTooltip;

  /// Tooltip / libellé d'accessibilité du bouton Suivant
  ///
  /// In fr, this message translates to:
  /// **'Aller à l\'étape suivante'**
  String get onboardingNextTooltip;

  /// Tooltip / libellé d'accessibilité du bouton Commencer (dernier slide)
  ///
  /// In fr, this message translates to:
  /// **'Terminer et commencer'**
  String get onboardingFinishTooltip;

  /// Bouton de fin d'onboarding (dernier slide)
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingGetStarted;

  /// Titre du slide 1 — importer n'importe quel document
  ///
  /// In fr, this message translates to:
  /// **'Photographie ton cours'**
  String get onboardingTitle1;

  /// Description du slide 1 — acquisition du document et extraction du texte
  ///
  /// In fr, this message translates to:
  /// **'Prends ton cahier en photo ou importe ton PDF. Eloquent en extrait le texte, même sans internet.'**
  String get onboardingDescription1;

  /// Titre du slide 2 — résumé, flashcards et quiz personnalisés
  ///
  /// In fr, this message translates to:
  /// **'Comprends vraiment'**
  String get onboardingTitle2;

  /// Description du slide 2 — résumé, flashcards et quiz générés depuis le document de l'élève
  ///
  /// In fr, this message translates to:
  /// **'Un résumé structuré, des flashcards et un quiz générés à partir de ton propre document — pas d\'un contenu tout fait.'**
  String get onboardingDescription2;

  /// Titre du slide 3 — fonctionnement hors-ligne
  ///
  /// In fr, this message translates to:
  /// **'Progresse à ton rythme'**
  String get onboardingTitle3;

  /// Description du slide 3 — fonctionnement hors-ligne après téléchargement du modèle
  ///
  /// In fr, this message translates to:
  /// **'Une fois le modèle téléchargé, Eloquent fonctionne sans internet. Tu révises où tu veux, quand tu veux.'**
  String get onboardingDescription3;

  /// Libellé d'accessibilité de l'indicateur de progression de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String onboardingProgressLabel(int current, int total);

  /// Titre de la notification affichée à la fin de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur {appName}'**
  String onboardingNotificationTitle(String appName);

  /// Corps de la notification de fin d'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Ton premier résumé t\'attend — importe un document pour commencer.'**
  String get onboardingNotificationBody;

  /// Accroche affichée sur l'écran de démarrage
  ///
  /// In fr, this message translates to:
  /// **'Ton assistant de révision IA'**
  String get splashTagline;

  /// Titre de l'écran de téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Modèle IA local'**
  String get modelDownloadTitle;

  /// Sous-titre de l'écran de téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Le modèle fonctionne sur ton téléphone, même sans internet.'**
  String get modelDownloadSubtitle;

  /// Taille du modèle IA, formatée (ex: 600 Mo)
  ///
  /// In fr, this message translates to:
  /// **'Taille : {size}'**
  String modelDownloadSizeLabel(String size);

  /// Taille du modèle IA exprimée en mégaoctets
  ///
  /// In fr, this message translates to:
  /// **'{size} Mo'**
  String modelDownloadSizeMegabytes(String size);

  /// Taille du modèle IA exprimée en gigaoctets
  ///
  /// In fr, this message translates to:
  /// **'{size} Go'**
  String modelDownloadSizeGigabytes(String size);

  /// Bouton de lancement du téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get modelDownloadAction;

  /// Bouton de reprise d'un téléchargement interrompu
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get modelDownloadResumeAction;

  /// Bouton d'interruption du téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get modelDownloadPauseAction;

  /// Avancement du téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'{percent} % téléchargé'**
  String modelDownloadProgressLabel(int percent);

  /// Titre affiché quand le modèle IA est entièrement téléchargé
  ///
  /// In fr, this message translates to:
  /// **'Modèle prêt'**
  String get modelDownloadReadyTitle;

  /// Sous-titre affiché quand le modèle IA est prêt
  ///
  /// In fr, this message translates to:
  /// **'Tu peux réviser hors-ligne dès maintenant.'**
  String get modelDownloadReadySubtitle;

  /// Titre affiché quand le téléchargement du modèle IA échoue
  ///
  /// In fr, this message translates to:
  /// **'Le téléchargement a échoué'**
  String get modelDownloadErrorTitle;

  /// Bouton pour reporter le téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get modelDownloadSkipAction;

  /// Bouton de validation de l'écran de téléchargement du modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get modelDownloadContinueAction;

  /// Avertissement sur l'espace de stockage nécessaire au modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Le modèle occupe de l\'espace sur ton téléphone. Vérifie qu\'il te reste de la place.'**
  String get modelDownloadStorageHint;

  /// Bouton de suppression du modèle IA téléchargé
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le modèle'**
  String get modelDownloadDeleteAction;

  /// Rappel que l'application reste utilisable sans le modèle IA
  ///
  /// In fr, this message translates to:
  /// **'Sans le modèle, Eloquent fonctionnera en mode connecté.'**
  String get modelDownloadOfflineNotice;

  /// Titre de la page d'erreur de routing
  ///
  /// In fr, this message translates to:
  /// **'Cet écran n\'existe pas encore.'**
  String get routerErrorTitle;

  /// Titre de la barre d'application de la page d'erreur de routing
  ///
  /// In fr, this message translates to:
  /// **'Erreur de navigation'**
  String get routerErrorAppBarTitle;

  /// Sous-titre de la page d'erreur de routing
  ///
  /// In fr, this message translates to:
  /// **'Reviens plus tard, ou reprends depuis l\'accueil.'**
  String get routerErrorSubtitle;

  /// Libellé générique pour un écran bientôt disponible
  ///
  /// In fr, this message translates to:
  /// **'{title} — bientôt.'**
  String routerSoon(String title);

  /// Badge affiché sur les écrans placeholder non encore implémentés
  ///
  /// In fr, this message translates to:
  /// **'Écran en cours de développement'**
  String get routerComingSoon;

  /// Titre de la barre d'application de l'écran de dictée
  ///
  /// In fr, this message translates to:
  /// **'Dictée'**
  String get dictationTitle;

  /// Titre affiché quand aucune dictée n'est en cours
  ///
  /// In fr, this message translates to:
  /// **'Prêt à dicter'**
  String get dictationIdleTitle;

  /// Explication affichée au repos, sous le titre
  ///
  /// In fr, this message translates to:
  /// **'Appuie sur le micro et parle. La transcription reste sur ton téléphone.'**
  String get dictationIdleSubtitle;

  /// Libellé du bouton et de l'action d'accessibilité pour démarrer la capture
  ///
  /// In fr, this message translates to:
  /// **'Démarrer la dictée'**
  String get dictationStartAction;

  /// Libellé du bouton et de l'action d'accessibilité pour arrêter la capture
  ///
  /// In fr, this message translates to:
  /// **'Arrêter la dictée'**
  String get dictationStopAction;

  /// Message affiché pendant le chargement des modèles
  ///
  /// In fr, this message translates to:
  /// **'Préparation du moteur local…'**
  String get dictationPreparingLabel;

  /// Précision affichée sous le message de préparation
  ///
  /// In fr, this message translates to:
  /// **'Le premier lancement charge le modèle : quelques secondes suffisent.'**
  String get dictationPreparingHint;

  /// Statut affiché pendant la capture micro
  ///
  /// In fr, this message translates to:
  /// **'Écoute en cours…'**
  String get dictationRecordingLabel;

  /// Invite affichée dans la zone de texte tant que rien n'est transcrit
  ///
  /// In fr, this message translates to:
  /// **'Parle, le texte apparaîtra ici.'**
  String get dictationRecordingPlaceholder;

  /// Statut affiché pendant le nettoyage par le modèle local
  ///
  /// In fr, this message translates to:
  /// **'Nettoyage du texte…'**
  String get dictationCleaningLabel;

  /// Précision affichée sous le message de nettoyage
  ///
  /// In fr, this message translates to:
  /// **'Le modèle local corrige la ponctuation et retire les hésitations.'**
  String get dictationCleaningHint;

  /// Titre de la carte de transcription en direct pendant la capture
  ///
  /// In fr, this message translates to:
  /// **'Transcription live'**
  String get dictationLiveTranscription;

  /// Message secondaire affiché pendant le nettoyage
  ///
  /// In fr, this message translates to:
  /// **'Calcul des statistiques de la session…'**
  String get dictationCleaningStatsHint;

  /// Bouton affichant le diff entre le texte brut et le texte nettoyé
  ///
  /// In fr, this message translates to:
  /// **'Voir les modifications'**
  String get dictationShowDiff;

  /// Bouton masquant le diff pour revenir au texte propre
  ///
  /// In fr, this message translates to:
  /// **'Masquer les modifications'**
  String get dictationHideDiff;

  /// Titre affiché quand la dictée est terminée
  ///
  /// In fr, this message translates to:
  /// **'Transcription prête'**
  String get dictationReadyTitle;

  /// Nombre de mots de la transcription
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun mot} =1{1 mot} other{{count} mots}}'**
  String dictationWordCount(int count);

  /// Durée de la dictée en secondes
  ///
  /// In fr, this message translates to:
  /// **'{seconds} s'**
  String dictationDurationLabel(int seconds);

  /// Débit de dictée en mots par minute, déjà arrondi
  ///
  /// In fr, this message translates to:
  /// **'{wpm} mots/min'**
  String dictationWpmLabel(String wpm);

  /// Titre du groupe d'outils de transformation
  ///
  /// In fr, this message translates to:
  /// **'Transformer'**
  String get dictationTransformTitle;

  /// Outil de transformation : registre formel
  ///
  /// In fr, this message translates to:
  /// **'Formel'**
  String get dictationTransformFormal;

  /// Outil de transformation : liste des points clés
  ///
  /// In fr, this message translates to:
  /// **'Points clés'**
  String get dictationTransformSummary;

  /// Outil de transformation : résumé court
  ///
  /// In fr, this message translates to:
  /// **'Raccourcir'**
  String get dictationTransformShort;

  /// Outil de transformation : texte développé
  ///
  /// In fr, this message translates to:
  /// **'Développer'**
  String get dictationTransformLong;

  /// Outil de transformation : liste à puces
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get dictationTransformBullets;

  /// Outil de transformation : traduction dans l'autre langue
  ///
  /// In fr, this message translates to:
  /// **'Traduire'**
  String get dictationTransformTranslate;

  /// Libellé affiché quand le résultat vient d'une commande vocale (tool calling)
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get dictationTransformCommand;

  /// Profil de dictée : note rapide sans mise en forme particulière
  ///
  /// In fr, this message translates to:
  /// **'Note rapide'**
  String get dictationProfileQuickNote;

  /// Profil de dictée : email professionnel
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get dictationProfileEmail;

  /// Profil de dictée : compte-rendu de réunion
  ///
  /// In fr, this message translates to:
  /// **'Réunion'**
  String get dictationProfileMeeting;

  /// Profil de dictée : lettre formelle
  ///
  /// In fr, this message translates to:
  /// **'Lettre formelle'**
  String get dictationProfileFormalLetter;

  /// Libellé de la section de choix du profil de dictée
  ///
  /// In fr, this message translates to:
  /// **'Profil de dictée'**
  String get settingsProfileLabel;

  /// Explication du profil de dictée
  ///
  /// In fr, this message translates to:
  /// **'Adapte le nettoyage du texte au contexte de ta dictée.'**
  String get settingsProfileBody;

  /// Message affiché pendant l'application d'un outil de transformation
  ///
  /// In fr, this message translates to:
  /// **'Transformation en cours…'**
  String get dictationTransformingLabel;

  /// Bouton copiant le texte dans le presse-papiers
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get dictationCopyAction;

  /// Confirmation affichée après la copie du texte
  ///
  /// In fr, this message translates to:
  /// **'Texte copié'**
  String get dictationCopiedMessage;

  /// Bouton ramenant l'écran à l'état inactif
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle dictée'**
  String get dictationNewAction;

  /// Bouton déclenchant l'interprétation du texte comme une commande vocale via tool calling
  ///
  /// In fr, this message translates to:
  /// **'Exécuter comme commande'**
  String get dictationRunCommandAction;

  /// Message affiché pendant l'exécution d'une commande vocale
  ///
  /// In fr, this message translates to:
  /// **'Exécution de la commande…'**
  String get dictationCommandLabel;

  /// Précision affichée sous le message de commande
  ///
  /// In fr, this message translates to:
  /// **'Le modèle local interprète ta commande.'**
  String get dictationCommandHint;

  /// Titre affiché quand une étape du pipeline échoue
  ///
  /// In fr, this message translates to:
  /// **'La dictée s\'est arrêtée'**
  String get dictationErrorTitle;

  /// Erreur affichée quand la permission micro est refusée
  ///
  /// In fr, this message translates to:
  /// **'Micro inaccessible. Autorise le microphone dans les réglages Android, puis réessaie.'**
  String get dictationErrorMicrophone;

  /// Erreur affichée quand le modèle ASR est absent ou illisible
  ///
  /// In fr, this message translates to:
  /// **'Le modèle de reconnaissance n\'est pas disponible. Termine le téléchargement puis réessaie.'**
  String get dictationErrorModel;

  /// Erreur affichée pour tout autre échec du pipeline
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue pendant la dictée. Réessaie.'**
  String get dictationErrorGeneric;

  /// Onglet de l'écran de dictée
  ///
  /// In fr, this message translates to:
  /// **'Dictée'**
  String get navDictation;

  /// Onglet des sessions enregistrées
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// Onglet du vocabulaire personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Dictionnaire'**
  String get navDictionary;

  /// Onglet des réglages de l'application
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// Titre de la barre d'application de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get onboardingTitle;

  /// Titre de l'étape d'accueil de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Ta dictée reste sur ton téléphone'**
  String get onboardingWelcomeTitle;

  /// Explication offline-first de l'étape d'accueil
  ///
  /// In fr, this message translates to:
  /// **'Eloquent transcrit ta voix et nettoie le texte directement sur l\'appareil. Aucun audio n\'est envoyé à un serveur.'**
  String get onboardingWelcomeBody;

  /// Bouton de la première étape de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStartAction;

  /// Titre de l'étape de choix de langue
  ///
  /// In fr, this message translates to:
  /// **'Langue de dictée'**
  String get onboardingLanguageTitle;

  /// Explication de l'étape de choix de langue
  ///
  /// In fr, this message translates to:
  /// **'Choisis la langue que tu dicteras le plus souvent. Tu pourras la changer dans les réglages.'**
  String get onboardingLanguageBody;

  /// Choix de la langue française, affiché dans sa propre langue
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get onboardingLanguageFr;

  /// Choix de la langue anglaise, affiché dans sa propre langue
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get onboardingLanguageEn;

  /// Bouton de validation d'une étape de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get onboardingContinueAction;

  /// Titre de l'étape de choix de la stratégie de modèles
  ///
  /// In fr, this message translates to:
  /// **'Choix du moteur'**
  String get onboardingStrategyTitle;

  /// Sous-titre de l'étape de choix du moteur
  ///
  /// In fr, this message translates to:
  /// **'Comment Eloquent transcrit et nettoie ta dictée.'**
  String get onboardingStrategyBody;

  /// Titre de l'option dual (ASR + LLM séparés)
  ///
  /// In fr, this message translates to:
  /// **'Deux modèles dédiés'**
  String get onboardingStrategyDualTitle;

  /// Description de l'option dual
  ///
  /// In fr, this message translates to:
  /// **'Reconnaissance en temps réel puis nettoyage. Léger et fiable.'**
  String get onboardingStrategyDualBody;

  /// Titre de l'option single (modèle multimodal)
  ///
  /// In fr, this message translates to:
  /// **'Un modèle polyvalent'**
  String get onboardingStrategySingleTitle;

  /// Description de l'option single
  ///
  /// In fr, this message translates to:
  /// **'Gemma 4 assure la transcription et le nettoyage. Plus lourd, pour les appareils d\'au moins 8 Go.'**
  String get onboardingStrategySingleBody;

  /// Badge de l'option recommandée
  ///
  /// In fr, this message translates to:
  /// **'Recommandé'**
  String get onboardingStrategyRecommended;

  /// Badge de l'option avancée
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get onboardingStrategyAdvanced;

  /// Message quand le palier ne permet pas le mode single
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil n\'a pas assez de mémoire pour le modèle polyvalent.'**
  String get onboardingStrategySingleUnavailable;

  /// Avertissement quand la RAM est juste suffisante
  ///
  /// In fr, this message translates to:
  /// **'Mémoire juste suffisante : des ralentissements sont possibles.'**
  String get onboardingStrategyMemoryTight;

  /// Avertissement quand la RAM disponible est insuffisante
  ///
  /// In fr, this message translates to:
  /// **'Mémoire disponible insuffisante pour ce modèle.'**
  String get onboardingStrategyMemoryInsufficient;

  /// Titre de l'écran des réglages
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// Titre de la section dictée
  ///
  /// In fr, this message translates to:
  /// **'Dictée'**
  String get settingsSectionDictation;

  /// Libellé du choix de langue de dictée
  ///
  /// In fr, this message translates to:
  /// **'Langue de dictée'**
  String get settingsLanguageLabel;

  /// Libellé de l'interrupteur de nettoyage automatique
  ///
  /// In fr, this message translates to:
  /// **'Nettoyage automatique'**
  String get settingsAutoCleanLabel;

  /// Explication du nettoyage automatique
  ///
  /// In fr, this message translates to:
  /// **'Corrige la ponctuation et retire les hésitations après la dictée.'**
  String get settingsAutoCleanBody;

  /// Titre de la section moteur / stratégie de modèles
  ///
  /// In fr, this message translates to:
  /// **'Moteur'**
  String get settingsSectionEngine;

  /// Note affichée quand le mode single est choisi dans les réglages
  ///
  /// In fr, this message translates to:
  /// **'Le modèle polyvalent doit être installé pour être utilisé en dictée.'**
  String get settingsEngineSingleNote;

  /// Titre de la section avancée
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get settingsSectionAdvanced;

  /// Libellé du délai de déchargement du modèle
  ///
  /// In fr, this message translates to:
  /// **'Décharger le modèle après'**
  String get settingsUnloadLabel;

  /// Explication du délai de déchargement
  ///
  /// In fr, this message translates to:
  /// **'Libère la mémoire après une période d\'inactivité.'**
  String get settingsUnloadBody;

  /// Option de délai en minutes
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String settingsUnloadMinutes(int minutes);

  /// Option pour ne jamais décharger automatiquement le LLM
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get settingsUnloadNever;

  /// Bouton de réinitialisation des réglages
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser les réglages'**
  String get settingsResetAction;

  /// Confirmation de réinitialisation
  ///
  /// In fr, this message translates to:
  /// **'Rétablir tous les réglages par défaut ?'**
  String get settingsResetConfirmBody;

  /// Confirmation après réinitialisation
  ///
  /// In fr, this message translates to:
  /// **'Réglages réinitialisés'**
  String get settingsResetDoneMessage;

  /// Sous-titre de l'écran du dictionnaire personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Ajoute des noms ou du jargon que tu utilises souvent pour améliorer la précision.'**
  String get dictionarySubtitle;

  /// Invite du champ d'ajout d'un mot
  ///
  /// In fr, this message translates to:
  /// **'ex. « LoRA »'**
  String get dictionaryAddHint;

  /// Libellé d'accessibilité du bouton d'ajout
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le mot'**
  String get dictionaryAddAction;

  /// Titre affiché quand le dictionnaire est vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun mot pour l\'instant'**
  String get dictionaryEmptyTitle;

  /// Explication affichée quand le dictionnaire est vide
  ///
  /// In fr, this message translates to:
  /// **'Les mots ajoutés aident la reconnaissance à mieux transcrire tes termes.'**
  String get dictionaryEmptyBody;

  /// Confirmation après suppression d'un mot
  ///
  /// In fr, this message translates to:
  /// **'Mot supprimé'**
  String get dictionaryDeletedMessage;

  /// Erreur de chargement du dictionnaire
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le dictionnaire.'**
  String get dictionaryErrorBody;

  /// Onglet listant tous les mots
  ///
  /// In fr, this message translates to:
  /// **'Tous les mots'**
  String get dictionaryTabAll;

  /// Onglet groupant les mots par catégorie
  ///
  /// In fr, this message translates to:
  /// **'Collections'**
  String get dictionaryTabCollections;

  /// Groupe des mots sans catégorie
  ///
  /// In fr, this message translates to:
  /// **'Sans catégorie'**
  String get dictionaryUncategorized;

  /// Titre de la feuille de choix de catégorie
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get dictionaryCategoryTitle;

  /// Option retirant la catégorie d'un mot
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie'**
  String get dictionaryCategoryNone;

  /// Invite de création d'une catégorie
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle catégorie'**
  String get dictionaryCategoryNewHint;

  /// Bouton de création d'une catégorie
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get dictionaryCategoryCreate;

  /// Message de l'onglet Collections vide
  ///
  /// In fr, this message translates to:
  /// **'Aucune collection. Touche un mot pour lui donner une catégorie.'**
  String get dictionaryCollectionsEmpty;

  /// Titre de l'étape de téléchargement des modèles
  ///
  /// In fr, this message translates to:
  /// **'Modèles locaux'**
  String get onboardingModelsTitle;

  /// Explication des modèles nécessaires au fonctionnement hors-ligne
  ///
  /// In fr, this message translates to:
  /// **'Deux modèles sont nécessaires : la reconnaissance vocale et le nettoyage du texte. Ils sont téléchargés une seule fois, puis l\'app fonctionne hors-ligne.'**
  String get onboardingModelsBody;

  /// Libellé du palier matériel 1
  ///
  /// In fr, this message translates to:
  /// **'Configuration légère (moins de 8 Go de RAM)'**
  String get onboardingTier1;

  /// Libellé du palier matériel 2
  ///
  /// In fr, this message translates to:
  /// **'Configuration équilibrée (8 à 12 Go de RAM)'**
  String get onboardingTier2;

  /// Libellé du palier matériel 3
  ///
  /// In fr, this message translates to:
  /// **'Configuration complète (12 Go ou plus)'**
  String get onboardingTier3;

  /// Unité de taille des modèles, en mégaoctets
  ///
  /// In fr, this message translates to:
  /// **'Mo'**
  String get onboardingSizeMegabytes;

  /// Unité de taille des modèles, en gigaoctets
  ///
  /// In fr, this message translates to:
  /// **'Go'**
  String get onboardingSizeGigabytes;

  /// Taille cumulée des modèles à télécharger
  ///
  /// In fr, this message translates to:
  /// **'Taille totale : {size}'**
  String onboardingModelsSize(String size);

  /// Bouton de lancement du téléchargement des modèles
  ///
  /// In fr, this message translates to:
  /// **'Télécharger les modèles'**
  String get onboardingDownloadAction;

  /// Bouton relançant un téléchargement interrompu
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get onboardingRetryAction;

  /// Message affiché pendant la lecture du palier matériel
  ///
  /// In fr, this message translates to:
  /// **'Détection de ton appareil…'**
  String get onboardingDetectingTier;

  /// Rang du modèle en cours de téléchargement
  ///
  /// In fr, this message translates to:
  /// **'Modèle {index} sur {count}'**
  String onboardingDownloadingModel(int index, int count);

  /// Pourcentage téléchargé de l'ensemble des modèles
  ///
  /// In fr, this message translates to:
  /// **'{percent} %'**
  String onboardingDownloadProgress(int percent);

  /// Octets téléchargés sur le total, déjà formatés
  ///
  /// In fr, this message translates to:
  /// **'{downloaded} sur {total}'**
  String onboardingDownloadedBytes(String downloaded, String total);

  /// Titre affiché quand les modèles sont installés
  ///
  /// In fr, this message translates to:
  /// **'Tout est prêt'**
  String get onboardingReadyTitle;

  /// Message affiché quand les modèles sont installés
  ///
  /// In fr, this message translates to:
  /// **'Tu peux dicter hors-ligne dès maintenant.'**
  String get onboardingReadyBody;

  /// Bouton ouvrant la dictée à la fin de l'onboarding
  ///
  /// In fr, this message translates to:
  /// **'Commencer à dicter'**
  String get onboardingReadyAction;

  /// Message d'échec du téléchargement des modèles
  ///
  /// In fr, this message translates to:
  /// **'Le téléchargement a échoué. Vérifie ta connexion et réessaie.'**
  String get onboardingErrorBody;

  /// Titre de la notification de téléchargement en arrière-plan
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement des modèles'**
  String get downloadNotificationTitle;

  /// Corps de la notification : modèle courant et progression globale
  ///
  /// In fr, this message translates to:
  /// **'{model} · {percent} %'**
  String downloadNotificationBody(String model, int percent);

  /// Nom du canal Android des téléchargements
  ///
  /// In fr, this message translates to:
  /// **'Téléchargements'**
  String get downloadChannelName;

  /// Description du canal Android des téléchargements
  ///
  /// In fr, this message translates to:
  /// **'Progression du téléchargement des modèles'**
  String get downloadChannelDescription;

  /// Titre de la barre d'application de l'historique
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historyTitle;

  /// Titre de l'historique vide
  ///
  /// In fr, this message translates to:
  /// **'Aucune dictée enregistrée'**
  String get historyEmptyTitle;

  /// Explication de l'historique vide
  ///
  /// In fr, this message translates to:
  /// **'Tes transcriptions apparaîtront ici après ta première dictée.'**
  String get historyEmptyBody;

  /// Message d'échec du chargement de l'historique
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger l\'historique.'**
  String get historyErrorBody;

  /// Action de suppression d'une session
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get historyDeleteAction;

  /// Confirmation avant la suppression d'une session
  ///
  /// In fr, this message translates to:
  /// **'Cette session sera définitivement supprimée.'**
  String get historyDeleteConfirmBody;

  /// Confirmation affichée après la suppression d'une session
  ///
  /// In fr, this message translates to:
  /// **'Session supprimée'**
  String get historyDeletedMessage;

  /// Titre de la page de détail d'une session
  ///
  /// In fr, this message translates to:
  /// **'Session'**
  String get historyDetailTitle;

  /// Étiquette du texte nettoyé
  ///
  /// In fr, this message translates to:
  /// **'Texte nettoyé'**
  String get historyCleanedTitle;

  /// Étiquette de la transcription brute
  ///
  /// In fr, this message translates to:
  /// **'Texte brut'**
  String get historyRawTitle;

  /// Message affiché quand la session demandée est introuvable
  ///
  /// In fr, this message translates to:
  /// **'Cette session n\'existe plus.'**
  String get historyNotFoundBody;

  /// Invite de la barre de recherche de l'historique
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans l\'historique…'**
  String get historySearchHint;

  /// Message quand la recherche ne renvoie aucune session
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat pour « {query} »'**
  String historySearchNoResults(String query);

  /// Libellé de la section des étiquettes dans le détail d'une session
  ///
  /// In fr, this message translates to:
  /// **'Étiquettes'**
  String get historyTagsLabel;

  /// Invite du champ d'ajout d'étiquette
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle étiquette'**
  String get historyAddTagHint;

  /// Bouton d'ajout d'une étiquette
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get historyAddTagAction;

  /// Confirmation après suppression d'une étiquette
  ///
  /// In fr, this message translates to:
  /// **'Étiquette supprimée'**
  String get historyTagRemoved;

  /// Bouton ouvrant la feuille d'export d'une session
  ///
  /// In fr, this message translates to:
  /// **'Exporter'**
  String get historyExportAction;

  /// Titre de la feuille modale d'export
  ///
  /// In fr, this message translates to:
  /// **'Exporter la session'**
  String get historyExportSheetTitle;

  /// Option d'export : partager le texte nettoyé comme fichier .txt
  ///
  /// In fr, this message translates to:
  /// **'Partager en .txt'**
  String get historyExportShareTxt;

  /// Option d'export : partager en Markdown (.md)
  ///
  /// In fr, this message translates to:
  /// **'Partager en .md'**
  String get historyExportShareMarkdown;

  /// Option d'export : copier le contenu formaté en Markdown dans le presse-papiers
  ///
  /// In fr, this message translates to:
  /// **'Copier en Markdown'**
  String get historyExportCopyMarkdown;

  /// Confirmation affichée après le partage d'une session
  ///
  /// In fr, this message translates to:
  /// **'Session partagée'**
  String get historyExportSharedMessage;

  /// Titre de la section de post-traitements dans le détail d'une session
  ///
  /// In fr, this message translates to:
  /// **'Post-traitements'**
  String get historyPostTreatmentsTitle;

  /// Étiquette du résultat de post-traitement, avec le nom de l'outil utilisé
  ///
  /// In fr, this message translates to:
  /// **'Résultat — {type}'**
  String historyPostTransformResultLabel(String type);

  /// Confirmation affichée après la copie du résultat de post-traitement
  ///
  /// In fr, this message translates to:
  /// **'Résultat copié'**
  String get historyTransformCopied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
