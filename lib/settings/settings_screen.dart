import 'package:flutter/material.dart';

import '../language/teleprompter_script_language.dart';
import 'teleprompter_settings.dart';

// ============================================================================
// SettingsScreen
// ============================================================================
//
// Purpose:
//   Provides user-facing application settings.
//
//   The first setting is the default teleprompter-script language. This
//   language is used only when a teleprompter script does not explicitly
//   declare its own language.
//
//   Speech-model details remain hidden from the user. The available language
//   choices are defined by TeleprompterScriptLanguages.
//
// ============================================================================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// ============================================================================
// _SettingsScreenState
// ============================================================================
//
// Purpose:
//   Loads and persists application settings.
//
// ============================================================================
class _SettingsScreenState extends State<SettingsScreen> {
  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();

  bool _loading = true;

  bool _saving = false;

  String? _defaultTeleprompterScriptLanguageTag;

  String _errorMessage = '';

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Begins loading persisted settings when the screen is created.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _loadSettings();
  }

  // ==========================================================================
  // _loadSettings
  // ==========================================================================
  //
  // Purpose:
  //   Loads the persisted default teleprompter-script language.
  //
  // ==========================================================================
  Future<void> _loadSettings() async {
    try {
      final defaultTeleprompterScriptLanguageTag = await _teleprompterSettings
          .getDefaultTeleprompterScriptLanguageTag();

      if (!mounted) {
        return;
      }

      setState(() {
        _defaultTeleprompterScriptLanguageTag =
            defaultTeleprompterScriptLanguageTag;

        _loading = false;

        _errorMessage = '';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;

        _errorMessage = 'Unable to load settings.';
      });
    }
  }

  // ==========================================================================
  // _setDefaultTeleprompterScriptLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Persists a new default teleprompter-script language immediately.
  //
  //   The application shell re-reads this setting when SettingsScreen closes,
  //   so a currently selected teleprompter script which relies on the default
  //   language can update its speech session.
  //
  // ==========================================================================
  Future<void> _setDefaultTeleprompterScriptLanguage(
    String teleprompterScriptLanguageTag,
  ) async {
    if (_saving ||
        teleprompterScriptLanguageTag ==
            _defaultTeleprompterScriptLanguageTag) {
      return;
    }

    setState(() {
      _saving = true;

      _errorMessage = '';
    });

    try {
      await _teleprompterSettings.setDefaultTeleprompterScriptLanguageTag(
        teleprompterScriptLanguageTag,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _defaultTeleprompterScriptLanguageTag = teleprompterScriptLanguageTag;

        _saving = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;

        _errorMessage =
            'Unable to save the default teleprompter script language.';
      });
    }
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the application settings screen.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Teleprompter Scripts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose the language to use when a teleprompter script does not specify its own language.',
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  initialValue: _defaultTeleprompterScriptLanguageTag,
                  decoration: const InputDecoration(
                    labelText: 'Default teleprompter script language',
                    border: OutlineInputBorder(),
                  ),
                  items: TeleprompterScriptLanguages
                      .supportedTeleprompterScriptLanguages
                      .map((teleprompterScriptLanguage) {
                        return DropdownMenuItem<String>(
                          value: teleprompterScriptLanguage.languageTag,
                          child: Text(teleprompterScriptLanguage.displayName),
                        );
                      })
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (teleprompterScriptLanguageTag) {
                          if (teleprompterScriptLanguageTag == null) {
                            return;
                          }

                          _setDefaultTeleprompterScriptLanguage(
                            teleprompterScriptLanguageTag,
                          );
                        },
                ),
                if (_saving) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 12),
                const Text(
                  'A language explicitly declared by a teleprompter script always takes precedence over this default.',
                ),
                if (_errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    _errorMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
