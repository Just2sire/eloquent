// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Eloquent';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonError => 'Une erreur est survenue';

  @override
  String get commonNetworkError =>
      'Connexion indisponible. Vérifie ta connexion internet.';

  @override
  String get commonOfflineBanner =>
      'Hors-ligne — affichage des données en cache';

  @override
  String get commonOr => 'Ou';

  @override
  String get commonSeeMore => 'Voir plus';

  @override
  String get commonInfo => 'Info';

  @override
  String commonDateTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingSkipTooltip => 'Ignorer l\'introduction';

  @override
  String get onboardingNextTooltip => 'Aller à l\'étape suivante';

  @override
  String get onboardingFinishTooltip => 'Terminer et commencer';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String get onboardingTitle1 => 'Photographie ton cours';

  @override
  String get onboardingDescription1 =>
      'Prends ton cahier en photo ou importe ton PDF. Eloquent en extrait le texte, même sans internet.';

  @override
  String get onboardingTitle2 => 'Comprends vraiment';

  @override
  String get onboardingDescription2 =>
      'Un résumé structuré, des flashcards et un quiz générés à partir de ton propre document — pas d\'un contenu tout fait.';

  @override
  String get onboardingTitle3 => 'Progresse à ton rythme';

  @override
  String get onboardingDescription3 =>
      'Une fois le modèle téléchargé, Eloquent fonctionne sans internet. Tu révises où tu veux, quand tu veux.';

  @override
  String onboardingProgressLabel(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String onboardingNotificationTitle(String appName) {
    return 'Bienvenue sur $appName';
  }

  @override
  String get onboardingNotificationBody =>
      'Ton premier résumé t\'attend — importe un document pour commencer.';

  @override
  String get splashTagline => 'Ton assistant de révision IA';

  @override
  String get modelDownloadTitle => 'Modèle IA local';

  @override
  String get modelDownloadSubtitle =>
      'Le modèle fonctionne sur ton téléphone, même sans internet.';

  @override
  String modelDownloadSizeLabel(String size) {
    return 'Taille : $size';
  }

  @override
  String modelDownloadSizeMegabytes(String size) {
    return '$size Mo';
  }

  @override
  String modelDownloadSizeGigabytes(String size) {
    return '$size Go';
  }

  @override
  String get modelDownloadAction => 'Télécharger';

  @override
  String get modelDownloadResumeAction => 'Reprendre';

  @override
  String get modelDownloadPauseAction => 'Pause';

  @override
  String modelDownloadProgressLabel(int percent) {
    return '$percent % téléchargé';
  }

  @override
  String get modelDownloadReadyTitle => 'Modèle prêt';

  @override
  String get modelDownloadReadySubtitle =>
      'Tu peux réviser hors-ligne dès maintenant.';

  @override
  String get modelDownloadErrorTitle => 'Le téléchargement a échoué';

  @override
  String get modelDownloadSkipAction => 'Plus tard';

  @override
  String get modelDownloadContinueAction => 'Continuer';

  @override
  String get modelDownloadStorageHint =>
      'Le modèle occupe de l\'espace sur ton téléphone. Vérifie qu\'il te reste de la place.';

  @override
  String get modelDownloadDeleteAction => 'Supprimer le modèle';

  @override
  String get modelDownloadOfflineNotice =>
      'Sans le modèle, Eloquent fonctionnera en mode connecté.';

  @override
  String get routerErrorTitle => 'Cet écran n\'existe pas encore.';

  @override
  String get routerErrorAppBarTitle => 'Erreur de navigation';

  @override
  String get routerErrorSubtitle =>
      'Reviens plus tard, ou reprends depuis l\'accueil.';

  @override
  String routerSoon(String title) {
    return '$title — bientôt.';
  }

  @override
  String get routerComingSoon => 'Écran en cours de développement';
}
