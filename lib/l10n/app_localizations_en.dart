// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Auto Teleprompter';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get scriptTabLabel => 'Script';

  @override
  String get teleprompterTabLabel => 'Teleprompter';

  @override
  String get noTeleprompterScriptSelected => 'No teleprompter script selected';

  @override
  String get chooseTeleprompterScriptBeforeStarting =>
      'Choose a teleprompter script before starting the teleprompter.';

  @override
  String get chooseScriptButton => 'Choose Script';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get applicationSettingsSection => 'Application';

  @override
  String get applicationLanguageExplanation =>
      'Choose the language used for menus, buttons, settings, and messages.';

  @override
  String get applicationLanguageLabel => 'Application language';

  @override
  String get applicationLanguageSystemDefault => 'System default';

  @override
  String get applicationLanguageEnglish => 'English';

  @override
  String get applicationLanguageFrench => 'Français';

  @override
  String get unableToSaveApplicationLanguage =>
      'Unable to save the application language.';

  @override
  String get teleprompterScriptsSettingsSection => 'Teleprompter Scripts';

  @override
  String get defaultScriptLanguageExplanation =>
      'Choose the language to use when a teleprompter script does not specify its own language.';

  @override
  String get defaultTeleprompterScriptLanguageLabel =>
      'Default teleprompter script language';

  @override
  String get declaredLanguageOverridesDefault =>
      'A language explicitly declared by a teleprompter script always takes precedence over this default.';

  @override
  String get unableToLoadSettings => 'Unable to load settings.';

  @override
  String get unableToSaveDefaultScriptLanguage =>
      'Unable to save the default teleprompter script language.';

  @override
  String get chooseTeleprompterScript => 'Choose a teleprompter script';

  @override
  String get teleprompterScriptReady => 'Teleprompter script ready';

  @override
  String spokenWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spoken words',
      one: '1 spoken word',
    );
    return '$_temp0';
  }

  @override
  String scriptLanguage(String language) {
    return 'Language: $language';
  }

  @override
  String scriptLanguageDefault(String language) {
    return 'Language: $language (default)';
  }

  @override
  String get loading => 'Loading...';

  @override
  String get chooseAnotherScriptButton => 'Choose Another Script';

  @override
  String get openScriptButton => 'Open Script';

  @override
  String get selectedScriptContainsNoSpokenText =>
      'The selected teleprompter script contains no spoken text.';

  @override
  String get unableToLoadSelectedScript =>
      'Unable to load the selected teleprompter script.';

  @override
  String get teleprompterScriptLanguageEnglishUnitedKingdom => 'English (UK)';

  @override
  String get speechModelRequired => 'Speech model required.';

  @override
  String get downloadingSpeechModel => 'Downloading speech resources…';

  @override
  String get ready => 'Ready.';

  @override
  String get starting => 'Starting...';

  @override
  String get listening => 'Listening...';

  @override
  String get unsupportedSpeechLanguage =>
      'The selected speech language is not supported.';

  @override
  String get speechModelNetworkError =>
      'The speech model could not be downloaded because of a network error.';

  @override
  String get speechModelServerError =>
      'The speech model server returned an error.';

  @override
  String get speechModelMetadataError =>
      'The speech model metadata could not be verified.';

  @override
  String get speechModelIntegrityError =>
      'The downloaded speech model failed its integrity check.';

  @override
  String get speechModelInstallError =>
      'The speech model could not be installed.';

  @override
  String get speechModelInternalDownloadError =>
      'An internal error occurred while downloading the speech model.';

  @override
  String get microphonePermissionRequired =>
      'Microphone permission is required for voice-controlled prompting.';

  @override
  String get microphoneCouldNotStart => 'The microphone could not be started.';

  @override
  String get speechRecognizerCouldNotStart =>
      'The speech recognizer could not be started.';

  @override
  String get internalSpeechRecognitionError =>
      'An internal speech-recognition error occurred.';

  @override
  String get speechModelDownloadExplanation =>
      'Speech recognition and voice activity detection models must be downloaded before voice-controlled prompting can be used. Once installed, they work offline.';

  @override
  String get downloadSpeechModelButton => 'Download Speech Models';

  @override
  String get startButton => 'Start';

  @override
  String get stopButton => 'Stop';

  @override
  String get resumeButton => 'Resume';

  @override
  String get jumpToStartTooltip => 'Jump to start';

  @override
  String get jumpToEndTooltip => 'Jump to end';

  @override
  String get teleprompterProgressLabel => 'Teleprompter position';

  @override
  String get displayControlsTooltip => 'Display settings';

  @override
  String fontSizeControlLabel(int size) {
    return 'Font size: $size';
  }

  @override
  String textWidthControlLabel(int percent) {
    return 'Text width: $percent%';
  }

  @override
  String get mirrorTextLabel => 'Mirror text';

  @override
  String get mirrorTextExplanation =>
      'Flip the teleprompter text horizontally for a reflective teleprompter.';

  @override
  String get currentWordIndicatorLabel => 'Show current word';

  @override
  String get currentWordIndicatorExplanation =>
      'Underline the recognizer’s current word with a subtle marker.';

  @override
  String get advancedSettingsTitle => 'Advanced';

  @override
  String get modelSourcesWarning =>
      'Change download locations only if the defaults are unavailable. Use trusted HTTPS mirrors containing the identical model files; downloaded files are checked against fixed SHA-256 hashes.';

  @override
  String get asrModelSourceLabel =>
      'Speech recognition model directory (HTTPS)';

  @override
  String get vadModelSourceLabel => 'Silero VAD model file (HTTPS)';

  @override
  String get saveModelSources => 'Save model sources';

  @override
  String get restoreModelSourceDefaults => 'Restore defaults';

  @override
  String get modelSourceSaved =>
      'Model sources saved. Future downloads will use these locations.';

  @override
  String get modelSourceDefaultsRestored => 'Default model sources restored.';

  @override
  String get modelSourceSaveFailed => 'Unable to save model download sources.';
}
