import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// ApplicationLocalePreference
// ============================================================================
//
// Purpose:
//   Describes the user's preference for the language of the application UI.
//
//   This preference is completely independent from teleprompter-script
//   language. "System default" is represented explicitly so it can be
//   persisted like any other choice.
//
// ============================================================================
enum ApplicationLocalePreference {
  systemDefault,
  english,
  french;

  // ==========================================================================
  // storageValue
  // ==========================================================================
  //
  // Purpose:
  //   Returns the stable string stored in application preferences.
  //
  // ==========================================================================
  String get storageValue {
    switch (this) {
      case ApplicationLocalePreference.systemDefault:
        return 'system';

      case ApplicationLocalePreference.english:
        return 'en';

      case ApplicationLocalePreference.french:
        return 'fr';
    }
  }

  // ==========================================================================
  // languageCode
  // ==========================================================================
  //
  // Purpose:
  //   Returns the Flutter language code for an explicit application-language
  //   override.
  //
  //   A null value means Flutter should follow the operating-system locale.
  //
  // ==========================================================================
  String? get languageCode {
    switch (this) {
      case ApplicationLocalePreference.systemDefault:
        return null;

      case ApplicationLocalePreference.english:
        return 'en';

      case ApplicationLocalePreference.french:
        return 'fr';
    }
  }

  // ==========================================================================
  // fromStorageValue
  // ==========================================================================
  //
  // Purpose:
  //   Converts persisted preference data into a supported application-locale
  //   preference.
  //
  //   Missing or unknown values safely fall back to System default.
  //
  // ==========================================================================
  static ApplicationLocalePreference fromStorageValue(String? storageValue) {
    switch (storageValue) {
      case 'en':
        return ApplicationLocalePreference.english;

      case 'fr':
        return ApplicationLocalePreference.french;

      case 'system':
      default:
        return ApplicationLocalePreference.systemDefault;
    }
  }
}

// ============================================================================
// ApplicationSettings
// ============================================================================
//
// Purpose:
//   Persists settings that belong to the application itself rather than to a
//   teleprompter script.
//
// ============================================================================
class ApplicationSettings {
  static const String _applicationLocalePreferenceKey = 'application_locale';

  final SharedPreferencesAsync _preferences;

  ApplicationSettings({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  // ==========================================================================
  // getApplicationLocalePreference
  // ==========================================================================
  //
  // Purpose:
  //   Loads the user's application-language preference.
  //
  // ==========================================================================
  Future<ApplicationLocalePreference> getApplicationLocalePreference() async {
    final storageValue = await _preferences.getString(
      _applicationLocalePreferenceKey,
    );

    return ApplicationLocalePreference.fromStorageValue(storageValue);
  }

  // ==========================================================================
  // setApplicationLocalePreference
  // ==========================================================================
  //
  // Purpose:
  //   Persists the user's application-language preference.
  //
  // ==========================================================================
  Future<void> setApplicationLocalePreference(
    ApplicationLocalePreference applicationLocalePreference,
  ) async {
    await _preferences.setString(
      _applicationLocalePreferenceKey,
      applicationLocalePreference.storageValue,
    );
  }
}
