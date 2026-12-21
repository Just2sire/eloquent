// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Eloquent';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonNetworkError => 'No connection. Check your internet.';

  @override
  String get commonOfflineBanner => 'Offline — showing cached data';

  @override
  String get commonOr => 'Or';

  @override
  String get commonSeeMore => 'See more';

  @override
  String get commonInfo => 'Info';

  @override
  String commonDateTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingSkipTooltip => 'Skip the introduction';

  @override
  String get onboardingNextTooltip => 'Go to next step';

  @override
  String get onboardingFinishTooltip => 'Finish and get started';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingTitle1 => 'Photograph your lesson';

  @override
  String get onboardingDescription1 =>
      'Snap a photo of your notebook or import your PDF. Eloquent extracts the text, even without internet.';

  @override
  String get onboardingTitle2 => 'Actually understand it';

  @override
  String get onboardingDescription2 =>
      'A structured summary, flashcards and a quiz generated from your own document — not from pre-made content.';

  @override
  String get onboardingTitle3 => 'Progress at your own pace';

  @override
  String get onboardingDescription3 =>
      'Once the model is downloaded, Eloquent works without internet. Revise wherever you are, whenever you want.';

  @override
  String onboardingProgressLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String onboardingNotificationTitle(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get onboardingNotificationBody =>
      'Your first summary is waiting — import a document to get started.';

  @override
  String get splashTagline => 'Your AI revision assistant';

  @override
  String get modelDownloadTitle => 'Local AI model';

  @override
  String get modelDownloadSubtitle =>
      'The model runs on your phone, even without internet.';

  @override
  String modelDownloadSizeLabel(String size) {
    return 'Size: $size';
  }

  @override
  String modelDownloadSizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String modelDownloadSizeGigabytes(String size) {
    return '$size GB';
  }

  @override
  String get modelDownloadAction => 'Download';

  @override
  String get modelDownloadResumeAction => 'Resume';

  @override
  String get modelDownloadPauseAction => 'Pause';

  @override
  String modelDownloadProgressLabel(int percent) {
    return '$percent% downloaded';
  }

  @override
  String get modelDownloadReadyTitle => 'Model ready';

  @override
  String get modelDownloadReadySubtitle => 'You can revise offline right now.';

  @override
  String get modelDownloadErrorTitle => 'The download failed';

  @override
  String get modelDownloadSkipAction => 'Later';

  @override
  String get modelDownloadContinueAction => 'Continue';

  @override
  String get modelDownloadStorageHint =>
      'The model takes up space on your phone. Make sure you have room left.';

  @override
  String get modelDownloadDeleteAction => 'Delete the model';

  @override
  String get modelDownloadOfflineNotice =>
      'Without the model, Eloquent will run in connected mode.';

  @override
  String get routerErrorTitle => 'This screen does not exist yet.';

  @override
  String get routerErrorAppBarTitle => 'Navigation error';

  @override
  String get routerErrorSubtitle => 'Come back later, or return to home.';

  @override
  String routerSoon(String title) {
    return '$title — coming soon.';
  }

  @override
  String get routerComingSoon => 'Screen under development';

  @override
  String get dictationTitle => 'Dictation';

  @override
  String get dictationIdleTitle => 'Ready to dictate';

  @override
  String get dictationIdleSubtitle =>
      'Tap the microphone and speak. The transcript stays on your phone.';

  @override
  String get dictationStartAction => 'Start dictation';

  @override
  String get dictationStopAction => 'Stop dictation';

  @override
  String get dictationPreparingLabel => 'Preparing the local engine…';

  @override
  String get dictationPreparingHint =>
      'The first launch loads the model: a few seconds is enough.';

  @override
  String get dictationRecordingLabel => 'Listening…';

  @override
  String get dictationRecordingPlaceholder =>
      'Speak, the text will appear here.';

  @override
  String get dictationCleaningLabel => 'Cleaning the text…';

  @override
  String get dictationCleaningHint =>
      'The local model fixes punctuation and removes filler words.';

  @override
  String get dictationLiveTranscription => 'Live transcription';

  @override
  String get dictationCleaningStatsHint =>
      'Calculating stats for this session…';

  @override
  String get dictationShowDiff => 'Show changes';

  @override
  String get dictationHideDiff => 'Hide changes';

  @override
  String get dictationReadyTitle => 'Transcript ready';

  @override
  String dictationWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
      zero: 'No words',
    );
    return '$_temp0';
  }

  @override
  String dictationDurationLabel(int seconds) {
    return '${seconds}s';
  }

  @override
  String dictationWpmLabel(String wpm) {
    return '$wpm words/min';
  }

  @override
  String get dictationTransformTitle => 'Transform';

  @override
  String get dictationTransformFormal => 'Formal';

  @override
  String get dictationTransformSummary => 'Key points';

  @override
  String get dictationTransformShort => 'Shorten';

  @override
  String get dictationTransformLong => 'Expand';

  @override
  String get dictationTransformBullets => 'List';

  @override
  String get dictationTransformTranslate => 'Translate';

  @override
  String get dictationTransformCommand => 'Command';

  @override
  String get dictationProfileQuickNote => 'Quick note';

  @override
  String get dictationProfileEmail => 'Email';

  @override
  String get dictationProfileMeeting => 'Meeting';

  @override
  String get dictationProfileFormalLetter => 'Formal letter';

  @override
  String get settingsProfileLabel => 'Dictation profile';

  @override
  String get settingsProfileBody =>
      'Adapts text cleanup to the context of your dictation.';

  @override
  String get dictationTransformingLabel => 'Transforming…';

  @override
  String get dictationCopyAction => 'Copy';

  @override
  String get dictationCopiedMessage => 'Text copied';

  @override
  String get dictationNewAction => 'New dictation';

  @override
  String get dictationRunCommandAction => 'Run as command';

  @override
  String get dictationCommandLabel => 'Running command…';

  @override
  String get dictationCommandHint =>
      'The local model is interpreting your command.';

  @override
  String get dictationErrorTitle => 'The dictation stopped';

  @override
  String get dictationErrorMicrophone =>
      'Microphone unavailable. Allow the microphone in the Android settings, then try again.';

  @override
  String get dictationErrorModel =>
      'The recognition model is unavailable. Finish the download, then try again.';

  @override
  String get dictationErrorGeneric =>
      'Something went wrong during the dictation. Try again.';

  @override
  String get navDictation => 'Dictation';

  @override
  String get navHistory => 'History';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get navSettings => 'Settings';

  @override
  String get onboardingTitle => 'Welcome';

  @override
  String get onboardingWelcomeTitle => 'Your dictation stays on your phone';

  @override
  String get onboardingWelcomeBody =>
      'Eloquent transcribes your voice and cleans the text right on the device. No audio is sent to a server.';

  @override
  String get onboardingStartAction => 'Get started';

  @override
  String get onboardingLanguageTitle => 'Dictation language';

  @override
  String get onboardingLanguageBody =>
      'Pick the language you will dictate in most often. You can change it later in the settings.';

  @override
  String get onboardingLanguageFr => 'Français';

  @override
  String get onboardingLanguageEn => 'English';

  @override
  String get onboardingContinueAction => 'Continue';

  @override
  String get onboardingStrategyTitle => 'Choose your engine';

  @override
  String get onboardingStrategyBody =>
      'How Eloquent transcribes and cleans your dictation.';

  @override
  String get onboardingStrategyDualTitle => 'Two dedicated models';

  @override
  String get onboardingStrategyDualBody =>
      'Real-time recognition then cleanup. Light and reliable.';

  @override
  String get onboardingStrategySingleTitle => 'One versatile model';

  @override
  String get onboardingStrategySingleBody =>
      'Gemma 4 handles transcription and cleanup. Heavier, for devices with at least 8 GB.';

  @override
  String get onboardingStrategyRecommended => 'Recommended';

  @override
  String get onboardingStrategyAdvanced => 'Advanced';

  @override
  String get onboardingStrategySingleUnavailable =>
      'This device does not have enough memory for the versatile model.';

  @override
  String get onboardingStrategyMemoryTight =>
      'Memory is just enough: slowdowns are possible.';

  @override
  String get onboardingStrategyMemoryInsufficient =>
      'Not enough available memory for this model.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionDictation => 'Dictation';

  @override
  String get settingsLanguageLabel => 'Dictation language';

  @override
  String get settingsAutoCleanLabel => 'Automatic cleanup';

  @override
  String get settingsAutoCleanBody =>
      'Fixes punctuation and removes fillers after dictation.';

  @override
  String get settingsSectionEngine => 'Engine';

  @override
  String get settingsEngineSingleNote =>
      'The versatile model must be installed to be used for dictation.';

  @override
  String get settingsSectionAdvanced => 'Advanced';

  @override
  String get settingsUnloadLabel => 'Unload the model after';

  @override
  String get settingsUnloadBody => 'Frees memory after a period of inactivity.';

  @override
  String settingsUnloadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsUnloadNever => 'Never';

  @override
  String get settingsResetAction => 'Reset settings';

  @override
  String get settingsResetConfirmBody =>
      'Restore all settings to their defaults?';

  @override
  String get settingsResetDoneMessage => 'Settings reset';

  @override
  String get dictionarySubtitle =>
      'Add names or jargon you use often to improve accuracy.';

  @override
  String get dictionaryAddHint => 'e.g. \"LoRA\"';

  @override
  String get dictionaryAddAction => 'Add the word';

  @override
  String get dictionaryEmptyTitle => 'No words yet';

  @override
  String get dictionaryEmptyBody =>
      'Added words help recognition transcribe your terms better.';

  @override
  String get dictionaryDeletedMessage => 'Word deleted';

  @override
  String get dictionaryErrorBody => 'Couldn\'t load the dictionary.';

  @override
  String get dictionaryTabAll => 'All words';

  @override
  String get dictionaryTabCollections => 'Collections';

  @override
  String get dictionaryUncategorized => 'Uncategorized';

  @override
  String get dictionaryCategoryTitle => 'Category';

  @override
  String get dictionaryCategoryNone => 'No category';

  @override
  String get dictionaryCategoryNewHint => 'New category';

  @override
  String get dictionaryCategoryCreate => 'Create';

  @override
  String get dictionaryCollectionsEmpty =>
      'No collections yet. Tap a word to give it a category.';

  @override
  String get onboardingModelsTitle => 'Local models';

  @override
  String get onboardingModelsBody =>
      'Two models are needed: speech recognition and text cleaning. They are downloaded once, then the app works offline.';

  @override
  String get onboardingTier1 => 'Light configuration (under 8 GB of RAM)';

  @override
  String get onboardingTier2 => 'Balanced configuration (8 to 12 GB of RAM)';

  @override
  String get onboardingTier3 => 'Full configuration (12 GB or more)';

  @override
  String get onboardingSizeMegabytes => 'MB';

  @override
  String get onboardingSizeGigabytes => 'GB';

  @override
  String onboardingModelsSize(String size) {
    return 'Total size: $size';
  }

  @override
  String get onboardingDownloadAction => 'Download the models';

  @override
  String get onboardingRetryAction => 'Try again';

  @override
  String get onboardingDetectingTier => 'Detecting your device…';

  @override
  String onboardingDownloadingModel(int index, int count) {
    return 'Model $index of $count';
  }

  @override
  String onboardingDownloadProgress(int percent) {
    return '$percent%';
  }

  @override
  String onboardingDownloadedBytes(String downloaded, String total) {
    return '$downloaded of $total';
  }

  @override
  String get onboardingReadyTitle => 'All set';

  @override
  String get onboardingReadyBody => 'You can dictate offline right now.';

  @override
  String get onboardingReadyAction => 'Start dictating';

  @override
  String get onboardingErrorBody =>
      'The download failed. Check your connection and try again.';

  @override
  String get downloadNotificationTitle => 'Downloading models';

  @override
  String downloadNotificationBody(String model, int percent) {
    return '$model · $percent%';
  }

  @override
  String get downloadChannelName => 'Downloads';

  @override
  String get downloadChannelDescription => 'Model download progress';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmptyTitle => 'No dictation yet';

  @override
  String get historyEmptyBody =>
      'Your transcripts will appear here after your first dictation.';

  @override
  String get historyErrorBody => 'The history could not be loaded.';

  @override
  String get historyDeleteAction => 'Delete';

  @override
  String get historyDeleteConfirmBody =>
      'This session will be permanently deleted.';

  @override
  String get historyDeletedMessage => 'Session deleted';

  @override
  String get historyDetailTitle => 'Session';

  @override
  String get historyCleanedTitle => 'Cleaned text';

  @override
  String get historyRawTitle => 'Raw text';

  @override
  String get historyNotFoundBody => 'This session no longer exists.';

  @override
  String get historySearchHint => 'Search history…';

  @override
  String historySearchNoResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get historyTagsLabel => 'Tags';

  @override
  String get historyAddTagHint => 'New tag';

  @override
  String get historyAddTagAction => 'Add';

  @override
  String get historyTagRemoved => 'Tag removed';

  @override
  String get historyExportAction => 'Export';

  @override
  String get historyExportSheetTitle => 'Export session';

  @override
  String get historyExportShareTxt => 'Share as .txt';

  @override
  String get historyExportShareMarkdown => 'Share as .md';

  @override
  String get historyExportCopyMarkdown => 'Copy as Markdown';

  @override
  String get historyExportSharedMessage => 'Session shared';

  @override
  String get historyPostTreatmentsTitle => 'Post-treatments';

  @override
  String historyPostTransformResultLabel(String type) {
    return 'Result — $type';
  }

  @override
  String get historyTransformCopied => 'Result copied';
}
