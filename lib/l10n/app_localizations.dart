// ignore_for_file: deprecated_member_use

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
  /// **'Fianou'**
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
  /// **'Prends ton cahier en photo ou importe ton PDF. Fianou en extrait le texte, même sans internet.'**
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
  /// **'Une fois le modèle téléchargé, Fianou fonctionne sans internet. Tu révises où tu veux, quand tu veux.'**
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
  /// **'Sans le modèle, Fianou fonctionnera en mode connecté.'**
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
