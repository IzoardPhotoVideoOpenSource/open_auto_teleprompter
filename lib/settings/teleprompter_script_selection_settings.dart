import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// TeleprompterScriptSelectionSettings
// ============================================================================
//
// Purpose:
//   Persists user-interface state associated with selecting teleprompter
//   scripts.
//
//   The last directory is stored separately from the teleprompter script
//   itself. It is used only as the starting location for future desktop file
//   picker dialogs.
//
// ============================================================================
class TeleprompterScriptSelectionSettings {
  static const String _lastTeleprompterScriptDirectoryKey =
      'last_teleprompter_script_directory';

  final SharedPreferencesAsync _preferences;

  TeleprompterScriptSelectionSettings({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  // ==========================================================================
  // getLastTeleprompterScriptDirectory
  // ==========================================================================
  //
  // Purpose:
  //   Returns the last directory from which the user successfully selected a
  //   teleprompter script.
  //
  //   Null means that no previous directory has been stored.
  //
  // ==========================================================================
  Future<String?> getLastTeleprompterScriptDirectory() async {
    final directoryPath = await _preferences.getString(
      _lastTeleprompterScriptDirectoryKey,
    );

    if (directoryPath == null || directoryPath.trim().isEmpty) {
      return null;
    }

    return directoryPath;
  }

  // ==========================================================================
  // setLastTeleprompterScriptDirectory
  // ==========================================================================
  //
  // Purpose:
  //   Persists the directory containing a successfully selected teleprompter
  //   script.
  //
  // ==========================================================================
  Future<void> setLastTeleprompterScriptDirectory(String directoryPath) async {
    if (directoryPath.trim().isEmpty) {
      return;
    }

    await _preferences.setString(
      _lastTeleprompterScriptDirectoryKey,
      directoryPath,
    );
  }
}
