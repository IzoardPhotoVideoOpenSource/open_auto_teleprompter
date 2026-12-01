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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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

  /// Application title.
  ///
  /// In en, this message translates to:
  /// **'Open Auto Teleprompter'**
  String get appTitle;

  /// Tooltip for the Settings button.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @noTeleprompterScriptSelected.
  ///
  /// In en, this message translates to:
  /// **'No teleprompter script selected'**
  String get noTeleprompterScriptSelected;

  /// No description provided for @chooseTeleprompterScriptBeforeStarting.
  ///
  /// In en, this message translates to:
  /// **'Choose a teleprompter script before starting the teleprompter.'**
  String get chooseTeleprompterScriptBeforeStarting;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Open Auto Teleprompter'**
  String get aboutTitle;

  /// No description provided for @projectLicenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Free and open-source software licensed under GPL-3.0-or-later.'**
  String get projectLicenceDescription;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @thirdPartyAcknowledgements.
  ///
  /// In en, this message translates to:
  /// **'Third-party acknowledgements'**
  String get thirdPartyAcknowledgements;

  /// No description provided for @unableToLoadAcknowledgements.
  ///
  /// In en, this message translates to:
  /// **'Unable to load third-party acknowledgements.'**
  String get unableToLoadAcknowledgements;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @applicationSettingsSection.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get applicationSettingsSection;

  /// No description provided for @applicationLanguageExplanation.
  ///
  /// In en, this message translates to:
  /// **'Choose the language used for menus, buttons, settings, and messages.'**
  String get applicationLanguageExplanation;

  /// No description provided for @applicationLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Application language'**
  String get applicationLanguageLabel;

  /// No description provided for @applicationLanguageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get applicationLanguageSystemDefault;

  /// No description provided for @applicationLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get applicationLanguageEnglish;

  /// No description provided for @applicationLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get applicationLanguageFrench;

  /// No description provided for @unableToSaveApplicationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the application language.'**
  String get unableToSaveApplicationLanguage;

  /// No description provided for @teleprompterScriptsSettingsSection.
  ///
  /// In en, this message translates to:
  /// **'Teleprompter Scripts'**
  String get teleprompterScriptsSettingsSection;

  /// No description provided for @defaultScriptLanguageExplanation.
  ///
  /// In en, this message translates to:
  /// **'Choose the language to use when a teleprompter script does not specify its own language.'**
  String get defaultScriptLanguageExplanation;

  /// No description provided for @defaultTeleprompterScriptLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Default teleprompter script language'**
  String get defaultTeleprompterScriptLanguageLabel;

  /// No description provided for @declaredLanguageOverridesDefault.
  ///
  /// In en, this message translates to:
  /// **'A language explicitly declared by a teleprompter script always takes precedence over this default.'**
  String get declaredLanguageOverridesDefault;

  /// No description provided for @unableToLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'Unable to load settings.'**
  String get unableToLoadSettings;

  /// No description provided for @unableToSaveDefaultScriptLanguage.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the default teleprompter script language.'**
  String get unableToSaveDefaultScriptLanguage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @openScriptButton.
  ///
  /// In en, this message translates to:
  /// **'Open Script'**
  String get openScriptButton;

  /// No description provided for @selectedScriptContainsNoSpokenText.
  ///
  /// In en, this message translates to:
  /// **'The selected teleprompter script contains no spoken text.'**
  String get selectedScriptContainsNoSpokenText;

  /// No description provided for @unableToLoadSelectedScript.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the selected teleprompter script.'**
  String get unableToLoadSelectedScript;

  /// No description provided for @teleprompterScriptLanguageEnglishUnitedKingdom.
  ///
  /// In en, this message translates to:
  /// **'English (UK)'**
  String get teleprompterScriptLanguageEnglishUnitedKingdom;

  /// No description provided for @teleprompterScriptLanguageFrenchFrance.
  ///
  /// In en, this message translates to:
  /// **'French (France)'**
  String get teleprompterScriptLanguageFrenchFrance;

  /// No description provided for @downloadingSpeechModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading speech resources…'**
  String get downloadingSpeechModel;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting...'**
  String get starting;

  /// No description provided for @presentationListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get presentationListening;

  /// No description provided for @presentationSpeechDetected.
  ///
  /// In en, this message translates to:
  /// **'Speech detected'**
  String get presentationSpeechDetected;

  /// No description provided for @presentationPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get presentationPaused;

  /// No description provided for @presentationNoAudio.
  ///
  /// In en, this message translates to:
  /// **'No audio'**
  String get presentationNoAudio;

  /// No description provided for @presentationError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get presentationError;

  /// No description provided for @unsupportedSpeechLanguage.
  ///
  /// In en, this message translates to:
  /// **'The selected speech language is not supported.'**
  String get unsupportedSpeechLanguage;

  /// No description provided for @speechModelNetworkError.
  ///
  /// In en, this message translates to:
  /// **'The speech model could not be downloaded because of a network error.'**
  String get speechModelNetworkError;

  /// No description provided for @speechModelServerError.
  ///
  /// In en, this message translates to:
  /// **'The speech model server returned an error.'**
  String get speechModelServerError;

  /// No description provided for @speechModelMetadataError.
  ///
  /// In en, this message translates to:
  /// **'The speech model metadata could not be verified.'**
  String get speechModelMetadataError;

  /// No description provided for @speechModelIntegrityError.
  ///
  /// In en, this message translates to:
  /// **'The downloaded speech model failed its integrity check.'**
  String get speechModelIntegrityError;

  /// No description provided for @speechModelInstallError.
  ///
  /// In en, this message translates to:
  /// **'The speech model could not be installed.'**
  String get speechModelInstallError;

  /// No description provided for @speechModelInternalDownloadError.
  ///
  /// In en, this message translates to:
  /// **'An internal error occurred while downloading the speech model.'**
  String get speechModelInternalDownloadError;

  /// No description provided for @microphonePermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required for voice-controlled prompting.'**
  String get microphonePermissionRequired;

  /// No description provided for @microphoneCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'The microphone could not be started.'**
  String get microphoneCouldNotStart;

  /// No description provided for @speechRecognizerCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'The speech recognizer could not be started.'**
  String get speechRecognizerCouldNotStart;

  /// No description provided for @internalSpeechRecognitionError.
  ///
  /// In en, this message translates to:
  /// **'An internal speech-recognition error occurred.'**
  String get internalSpeechRecognitionError;

  /// No description provided for @speechModelDownloadExplanation.
  ///
  /// In en, this message translates to:
  /// **'We need to download some speech models.'**
  String get speechModelDownloadExplanation;

  /// No description provided for @downloadSpeechModelButton.
  ///
  /// In en, this message translates to:
  /// **'Download Speech Models'**
  String get downloadSpeechModelButton;

  /// No description provided for @teleprompterProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Teleprompter position'**
  String get teleprompterProgressLabel;

  /// No description provided for @applicationMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get applicationMenuTitle;

  /// No description provided for @displayControlsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Display settings'**
  String get displayControlsTooltip;

  /// Current teleprompter font size.
  ///
  /// In en, this message translates to:
  /// **'Font size: {size}'**
  String fontSizeControlLabel(int size);

  /// Current teleprompter text width as a percentage of display width.
  ///
  /// In en, this message translates to:
  /// **'Text width: {percent}%'**
  String textWidthControlLabel(int percent);

  /// Opacity of the transparent overlay reading background.
  ///
  /// In en, this message translates to:
  /// **'Overlay background opacity: {percent}%'**
  String overlayBackgroundOpacityLabel(int percent);

  /// No description provided for @startOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start transparent overlay'**
  String get startOverlayTooltip;

  /// No description provided for @hideOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide teleprompter'**
  String get hideOverlayTooltip;

  /// No description provided for @returnToNormalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Return to normal presentation'**
  String get returnToNormalTooltip;

  /// No description provided for @mirrorTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Mirror text'**
  String get mirrorTextLabel;

  /// No description provided for @mirrorTextExplanation.
  ///
  /// In en, this message translates to:
  /// **'Flip the teleprompter text horizontally for a reflective teleprompter.'**
  String get mirrorTextExplanation;

  /// No description provided for @currentWordIndicatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Show current word'**
  String get currentWordIndicatorLabel;

  /// No description provided for @currentWordIndicatorExplanation.
  ///
  /// In en, this message translates to:
  /// **'Underline the recognizer’s current word with a subtle marker.'**
  String get currentWordIndicatorExplanation;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Auto Teleprompter Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Open Auto Teleprompter needs some permissions to be able to operate.'**
  String get permissionsIntroduction;

  /// No description provided for @permissionMicrophoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone access'**
  String get permissionMicrophoneTitle;

  /// No description provided for @permissionMicrophoneExplanation.
  ///
  /// In en, this message translates to:
  /// **'Allows Open Auto Teleprompter to hear what you\'re saying so it can follow along.'**
  String get permissionMicrophoneExplanation;

  /// No description provided for @permissionOverlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get permissionOverlayTitle;

  /// No description provided for @permissionOverlayExplanation.
  ///
  /// In en, this message translates to:
  /// **'Allows you to see a camera app through your text, so you can frame the shot while you\'re speaking.'**
  String get permissionOverlayExplanation;

  /// No description provided for @permissionNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotificationsTitle;

  /// No description provided for @permissionNotificationsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Allows Open Auto Teleprompter to let you know if something goes wrong.'**
  String get permissionNotificationsExplanation;

  /// No description provided for @permissionInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'Internet access'**
  String get permissionInternetTitle;

  /// No description provided for @permissionInternetExplanation.
  ///
  /// In en, this message translates to:
  /// **'Allows speech models to be downloaded so that all processing is local, and you can record while offline.'**
  String get permissionInternetExplanation;

  /// No description provided for @permissionsClosing.
  ///
  /// In en, this message translates to:
  /// **'You can review all the permissions through your device\'s Settings.'**
  String get permissionsClosing;

  /// No description provided for @permissionsSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsSettingsLabel;

  /// No description provided for @permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permissionGranted;

  /// No description provided for @permissionNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get permissionNotGranted;

  /// No description provided for @permissionAllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionAllowButton;

  /// No description provided for @permissionOpenSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Open device settings'**
  String get permissionOpenSettingsButton;

  /// No description provided for @permissionsContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permissionsContinueButton;

  /// No description provided for @permissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'All required permissions must be granted to continue.'**
  String get permissionsRequired;

  /// No description provided for @permissionsUnableToCheck.
  ///
  /// In en, this message translates to:
  /// **'Unable to check permissions.'**
  String get permissionsUnableToCheck;

  /// No description provided for @permissionsRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get permissionsRetryButton;

  /// No description provided for @permissionOverlayRequired.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps permission is required. Review permissions in Settings.'**
  String get permissionOverlayRequired;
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
