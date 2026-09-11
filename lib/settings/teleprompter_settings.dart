import 'package:shared_preferences/shared_preferences.dart';

import '../language/teleprompter_script_language_defaults.dart';

// ============================================================================
// TeleprompterSettings
// ============================================================================
//
// Purpose:
//   Provides persistent application settings.
//
//   Teleprompter scripts may optionally declare their own language. When they
//   do not, defaultTeleprompterScriptLanguageTag supplies the language to use.
//
// ============================================================================
class TeleprompterSettings {
  static const String _defaultTeleprompterScriptLanguageKey =
      'default_teleprompter_script_language';

  final SharedPreferencesAsync _preferences;

  TeleprompterSettings({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  // ==========================================================================
  // getDefaultTeleprompterScriptLanguageTag
  // ==========================================================================
  //
  // Purpose:
  //   Returns the user's default teleprompter-script language.
  //
  //   A fresh installation defaults to English.
  //
  // ==========================================================================
  Future<String> getDefaultTeleprompterScriptLanguageTag() async {
    return await _preferences.getString(
          _defaultTeleprompterScriptLanguageKey,
        ) ??
        TeleprompterScriptLanguageDefaults.initialDefaultLanguageTag;
  }

  // ==========================================================================
  // setDefaultTeleprompterScriptLanguageTag
  // ==========================================================================
  //
  // Purpose:
  //   Persists the user's preferred default teleprompter-script language.
  //
  // ==========================================================================
  Future<void> setDefaultTeleprompterScriptLanguageTag(
    String teleprompterScriptLanguageTag,
  ) async {
    final normalizedTeleprompterScriptLanguageTag =
        teleprompterScriptLanguageTag.trim();

    if (normalizedTeleprompterScriptLanguageTag.isEmpty) {
      throw ArgumentError.value(
        teleprompterScriptLanguageTag,
        'teleprompterScriptLanguageTag',
        'Teleprompter-script language must not be empty.',
      );
    }

    await _preferences.setString(
      _defaultTeleprompterScriptLanguageKey,
      normalizedTeleprompterScriptLanguageTag,
    );
  }
}
