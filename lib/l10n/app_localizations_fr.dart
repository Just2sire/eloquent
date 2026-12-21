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

  @override
  String get dictationTitle => 'Dictée';

  @override
  String get dictationIdleTitle => 'Prêt à dicter';

  @override
  String get dictationIdleSubtitle =>
      'Appuie sur le micro et parle. La transcription reste sur ton téléphone.';

  @override
  String get dictationStartAction => 'Démarrer la dictée';

  @override
  String get dictationStopAction => 'Arrêter la dictée';

  @override
  String get dictationPreparingLabel => 'Préparation du moteur local…';

  @override
  String get dictationPreparingHint =>
      'Le premier lancement charge le modèle : quelques secondes suffisent.';

  @override
  String get dictationRecordingLabel => 'Écoute en cours…';

  @override
  String get dictationRecordingPlaceholder => 'Parle, le texte apparaîtra ici.';

  @override
  String get dictationCleaningLabel => 'Nettoyage du texte…';

  @override
  String get dictationCleaningHint =>
      'Le modèle local corrige la ponctuation et retire les hésitations.';

  @override
  String get dictationLiveTranscription => 'Transcription live';

  @override
  String get dictationCleaningStatsHint =>
      'Calcul des statistiques de la session…';

  @override
  String get dictationShowDiff => 'Voir les modifications';

  @override
  String get dictationHideDiff => 'Masquer les modifications';

  @override
  String get dictationReadyTitle => 'Transcription prête';

  @override
  String dictationWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots',
      one: '1 mot',
      zero: 'Aucun mot',
    );
    return '$_temp0';
  }

  @override
  String dictationDurationLabel(int seconds) {
    return '$seconds s';
  }

  @override
  String dictationWpmLabel(String wpm) {
    return '$wpm mots/min';
  }

  @override
  String get dictationTransformTitle => 'Transformer';

  @override
  String get dictationTransformFormal => 'Formel';

  @override
  String get dictationTransformSummary => 'Points clés';

  @override
  String get dictationTransformShort => 'Raccourcir';

  @override
  String get dictationTransformLong => 'Développer';

  @override
  String get dictationTransformBullets => 'Liste';

  @override
  String get dictationTransformTranslate => 'Traduire';

  @override
  String get dictationTransformCommand => 'Commande';

  @override
  String get dictationProfileQuickNote => 'Note rapide';

  @override
  String get dictationProfileEmail => 'Email';

  @override
  String get dictationProfileMeeting => 'Réunion';

  @override
  String get dictationProfileFormalLetter => 'Lettre formelle';

  @override
  String get settingsProfileLabel => 'Profil de dictée';

  @override
  String get settingsProfileBody =>
      'Adapte le nettoyage du texte au contexte de ta dictée.';

  @override
  String get dictationTransformingLabel => 'Transformation en cours…';

  @override
  String get dictationCopyAction => 'Copier';

  @override
  String get dictationCopiedMessage => 'Texte copié';

  @override
  String get dictationNewAction => 'Nouvelle dictée';

  @override
  String get dictationRunCommandAction => 'Exécuter comme commande';

  @override
  String get dictationCommandLabel => 'Exécution de la commande…';

  @override
  String get dictationCommandHint => 'Le modèle local interprète ta commande.';

  @override
  String get dictationErrorTitle => 'La dictée s\'est arrêtée';

  @override
  String get dictationErrorMicrophone =>
      'Micro inaccessible. Autorise le microphone dans les réglages Android, puis réessaie.';

  @override
  String get dictationErrorModel =>
      'Le modèle de reconnaissance n\'est pas disponible. Termine le téléchargement puis réessaie.';

  @override
  String get dictationErrorGeneric =>
      'Une erreur est survenue pendant la dictée. Réessaie.';

  @override
  String get navDictation => 'Dictée';

  @override
  String get navHistory => 'Historique';

  @override
  String get navDictionary => 'Dictionnaire';

  @override
  String get navSettings => 'Réglages';

  @override
  String get onboardingTitle => 'Bienvenue';

  @override
  String get onboardingWelcomeTitle => 'Ta dictée reste sur ton téléphone';

  @override
  String get onboardingWelcomeBody =>
      'Eloquent transcrit ta voix et nettoie le texte directement sur l\'appareil. Aucun audio n\'est envoyé à un serveur.';

  @override
  String get onboardingStartAction => 'Commencer';

  @override
  String get onboardingLanguageTitle => 'Langue de dictée';

  @override
  String get onboardingLanguageBody =>
      'Choisis la langue que tu dicteras le plus souvent. Tu pourras la changer dans les réglages.';

  @override
  String get onboardingLanguageFr => 'Français';

  @override
  String get onboardingLanguageEn => 'English';

  @override
  String get onboardingContinueAction => 'Continuer';

  @override
  String get onboardingStrategyTitle => 'Choix du moteur';

  @override
  String get onboardingStrategyBody =>
      'Comment Eloquent transcrit et nettoie ta dictée.';

  @override
  String get onboardingStrategyDualTitle => 'Deux modèles dédiés';

  @override
  String get onboardingStrategyDualBody =>
      'Reconnaissance en temps réel puis nettoyage. Léger et fiable.';

  @override
  String get onboardingStrategySingleTitle => 'Un modèle polyvalent';

  @override
  String get onboardingStrategySingleBody =>
      'Gemma 4 assure la transcription et le nettoyage. Plus lourd, pour les appareils d\'au moins 8 Go.';

  @override
  String get onboardingStrategyRecommended => 'Recommandé';

  @override
  String get onboardingStrategyAdvanced => 'Avancé';

  @override
  String get onboardingStrategySingleUnavailable =>
      'Cet appareil n\'a pas assez de mémoire pour le modèle polyvalent.';

  @override
  String get onboardingStrategyMemoryTight =>
      'Mémoire juste suffisante : des ralentissements sont possibles.';

  @override
  String get onboardingStrategyMemoryInsufficient =>
      'Mémoire disponible insuffisante pour ce modèle.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSectionDictation => 'Dictée';

  @override
  String get settingsLanguageLabel => 'Langue de dictée';

  @override
  String get settingsAutoCleanLabel => 'Nettoyage automatique';

  @override
  String get settingsAutoCleanBody =>
      'Corrige la ponctuation et retire les hésitations après la dictée.';

  @override
  String get settingsSectionEngine => 'Moteur';

  @override
  String get settingsEngineSingleNote =>
      'Le modèle polyvalent doit être installé pour être utilisé en dictée.';

  @override
  String get settingsSectionAdvanced => 'Avancé';

  @override
  String get settingsUnloadLabel => 'Décharger le modèle après';

  @override
  String get settingsUnloadBody =>
      'Libère la mémoire après une période d\'inactivité.';

  @override
  String settingsUnloadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsUnloadNever => 'Jamais';

  @override
  String get settingsResetAction => 'Réinitialiser les réglages';

  @override
  String get settingsResetConfirmBody =>
      'Rétablir tous les réglages par défaut ?';

  @override
  String get settingsResetDoneMessage => 'Réglages réinitialisés';

  @override
  String get dictionarySubtitle =>
      'Ajoute des noms ou du jargon que tu utilises souvent pour améliorer la précision.';

  @override
  String get dictionaryAddHint => 'ex. « LoRA »';

  @override
  String get dictionaryAddAction => 'Ajouter le mot';

  @override
  String get dictionaryEmptyTitle => 'Aucun mot pour l\'instant';

  @override
  String get dictionaryEmptyBody =>
      'Les mots ajoutés aident la reconnaissance à mieux transcrire tes termes.';

  @override
  String get dictionaryDeletedMessage => 'Mot supprimé';

  @override
  String get dictionaryErrorBody => 'Impossible de charger le dictionnaire.';

  @override
  String get dictionaryTabAll => 'Tous les mots';

  @override
  String get dictionaryTabCollections => 'Collections';

  @override
  String get dictionaryUncategorized => 'Sans catégorie';

  @override
  String get dictionaryCategoryTitle => 'Catégorie';

  @override
  String get dictionaryCategoryNone => 'Aucune catégorie';

  @override
  String get dictionaryCategoryNewHint => 'Nouvelle catégorie';

  @override
  String get dictionaryCategoryCreate => 'Créer';

  @override
  String get dictionaryCollectionsEmpty =>
      'Aucune collection. Touche un mot pour lui donner une catégorie.';

  @override
  String get onboardingModelsTitle => 'Modèles locaux';

  @override
  String get onboardingModelsBody =>
      'Deux modèles sont nécessaires : la reconnaissance vocale et le nettoyage du texte. Ils sont téléchargés une seule fois, puis l\'app fonctionne hors-ligne.';

  @override
  String get onboardingTier1 => 'Configuration légère (moins de 8 Go de RAM)';

  @override
  String get onboardingTier2 => 'Configuration équilibrée (8 à 12 Go de RAM)';

  @override
  String get onboardingTier3 => 'Configuration complète (12 Go ou plus)';

  @override
  String get onboardingSizeMegabytes => 'Mo';

  @override
  String get onboardingSizeGigabytes => 'Go';

  @override
  String onboardingModelsSize(String size) {
    return 'Taille totale : $size';
  }

  @override
  String get onboardingDownloadAction => 'Télécharger les modèles';

  @override
  String get onboardingRetryAction => 'Réessayer';

  @override
  String get onboardingDetectingTier => 'Détection de ton appareil…';

  @override
  String onboardingDownloadingModel(int index, int count) {
    return 'Modèle $index sur $count';
  }

  @override
  String onboardingDownloadProgress(int percent) {
    return '$percent %';
  }

  @override
  String onboardingDownloadedBytes(String downloaded, String total) {
    return '$downloaded sur $total';
  }

  @override
  String get onboardingReadyTitle => 'Tout est prêt';

  @override
  String get onboardingReadyBody => 'Tu peux dicter hors-ligne dès maintenant.';

  @override
  String get onboardingReadyAction => 'Commencer à dicter';

  @override
  String get onboardingErrorBody =>
      'Le téléchargement a échoué. Vérifie ta connexion et réessaie.';

  @override
  String get downloadNotificationTitle => 'Téléchargement des modèles';

  @override
  String downloadNotificationBody(String model, int percent) {
    return '$model · $percent %';
  }

  @override
  String get downloadChannelName => 'Téléchargements';

  @override
  String get downloadChannelDescription =>
      'Progression du téléchargement des modèles';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyEmptyTitle => 'Aucune dictée enregistrée';

  @override
  String get historyEmptyBody =>
      'Tes transcriptions apparaîtront ici après ta première dictée.';

  @override
  String get historyErrorBody => 'Impossible de charger l\'historique.';

  @override
  String get historyDeleteAction => 'Supprimer';

  @override
  String get historyDeleteConfirmBody =>
      'Cette session sera définitivement supprimée.';

  @override
  String get historyDeletedMessage => 'Session supprimée';

  @override
  String get historyDetailTitle => 'Session';

  @override
  String get historyCleanedTitle => 'Texte nettoyé';

  @override
  String get historyRawTitle => 'Texte brut';

  @override
  String get historyNotFoundBody => 'Cette session n\'existe plus.';

  @override
  String get historySearchHint => 'Rechercher dans l\'historique…';

  @override
  String historySearchNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get historyTagsLabel => 'Étiquettes';

  @override
  String get historyAddTagHint => 'Nouvelle étiquette';

  @override
  String get historyAddTagAction => 'Ajouter';

  @override
  String get historyTagRemoved => 'Étiquette supprimée';

  @override
  String get historyExportAction => 'Exporter';

  @override
  String get historyExportSheetTitle => 'Exporter la session';

  @override
  String get historyExportShareTxt => 'Partager en .txt';

  @override
  String get historyExportShareMarkdown => 'Partager en .md';

  @override
  String get historyExportCopyMarkdown => 'Copier en Markdown';

  @override
  String get historyExportSharedMessage => 'Session partagée';

  @override
  String get historyPostTreatmentsTitle => 'Post-traitements';

  @override
  String historyPostTransformResultLabel(String type) {
    return 'Résultat — $type';
  }

  @override
  String get historyTransformCopied => 'Résultat copié';
}
