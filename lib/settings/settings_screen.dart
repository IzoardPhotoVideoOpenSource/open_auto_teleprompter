import 'package:flutter/material.dart';

import '../language/teleprompter_script_language.dart';
import '../language/teleprompter_script_language_localizations.dart';
import '../l10n/app_localizations.dart';
import '../speech/teleprompter_model_sources.dart';
import 'application_settings.dart';
import 'teleprompter_settings.dart';
import '../widgets/teleprompter_section_heading.dart';

// ============================================================================
// SettingsScreen
// ============================================================================
//
// Purpose:
//   Provides user-facing application settings.
//
//   Application-interface language and teleprompter-script language are
//   separate settings because they describe different things:
//
//     * Application language controls menus, labels, buttons, and messages.
//     * Default teleprompter-script language controls speech recognition when
//       the loaded teleprompter script does not declare its own language.
//
// ============================================================================
class SettingsScreen extends StatefulWidget {
  final ApplicationLocalePreference applicationLocalePreference;

  final ValueChanged<ApplicationLocalePreference>
  onApplicationLocalePreferenceChanged;

  const SettingsScreen({
    super.key,
    required this.applicationLocalePreference,
    required this.onApplicationLocalePreferenceChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// ============================================================================
// _SettingsScreenState
// ============================================================================
//
// Purpose:
//   Loads and persists user-facing application settings.
//
// ============================================================================
class _SettingsScreenState extends State<SettingsScreen> {
  final ApplicationSettings _applicationSettings = ApplicationSettings();

  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();

  final TeleprompterModelSourceSettings _modelSourceSettings =
      TeleprompterModelSourceSettings();
  final TextEditingController _asrSourceController = TextEditingController();
  final TextEditingController _vadSourceController = TextEditingController();

  bool _loading = true;

  bool _saving = false;

  late ApplicationLocalePreference _applicationLocalePreference;

  String? _defaultTeleprompterScriptLanguageTag;

  String _errorMessage = '';

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Initializes the already-loaded application locale preference and begins
  //   loading the remaining persisted settings.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _applicationLocalePreference = widget.applicationLocalePreference;

    _loadSettings();
  }

  // ==========================================================================
  // _loadSettings
  // ==========================================================================
  //
  // Purpose:
  //   Loads the persisted default teleprompter-script language.
  //
  //   The application-locale preference has already been loaded before
  //   runApp() and is supplied by the root application.
  //
  // ==========================================================================
  @override
  void dispose() {
    _asrSourceController.dispose();
    _vadSourceController.dispose();
    super.dispose();
  }

  Future<void> _saveModelSources() async {
    if (_saving) return;
    final localizations = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorMessage = '';
    });
    try {
      await _modelSourceSettings.save(
        TeleprompterModelSources(
          asrBaseUrl: _asrSourceController.text,
          vadUrl: _vadSourceController.text,
        ),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localizations.modelSourceSaved)));
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = localizations.modelSourceSaveFailed;
      });
    }
  }

  Future<void> _restoreModelSources() async {
    if (_saving) return;
    final localizations = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorMessage = '';
    });
    try {
      await _modelSourceSettings.restoreDefaults();
      if (!mounted) return;
      _asrSourceController.text = TeleprompterModelSources.defaultAsrBaseUrl;
      _vadSourceController.text = TeleprompterModelSources.defaultVadUrl;
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.modelSourceDefaultsRestored)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = localizations.modelSourceSaveFailed;
      });
    }
  }

  Future<void> _loadSettings() async {
    try {
      final defaultTeleprompterScriptLanguageTag = await _teleprompterSettings
          .getDefaultTeleprompterScriptLanguageTag();
      final modelSources = await _modelSourceSettings.load();

      if (!mounted) {
        return;
      }

      _asrSourceController.text = modelSources.asrBaseUrl;
      _vadSourceController.text = modelSources.vadUrl;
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

        _errorMessage = AppLocalizations.of(context).unableToLoadSettings;
      });
    }
  }

  // ==========================================================================
  // _setApplicationLocalePreference
  // ==========================================================================
  //
  // Purpose:
  //   Persists and immediately applies a new application-interface language
  //   preference.
  //
  //   The callback reaches the root AutoTeleprompterApp, which rebuilds
  //   MaterialApp with the new locale. This changes UI language only.
  //
  // ==========================================================================
  Future<void> _setApplicationLocalePreference(
    ApplicationLocalePreference applicationLocalePreference,
  ) async {
    if (_saving ||
        applicationLocalePreference == _applicationLocalePreference) {
      return;
    }

    setState(() {
      _saving = true;

      _errorMessage = '';
    });

    try {
      await _applicationSettings.setApplicationLocalePreference(
        applicationLocalePreference,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _applicationLocalePreference = applicationLocalePreference;

        _saving = false;
      });

      widget.onApplicationLocalePreferenceChanged(applicationLocalePreference);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;

        _errorMessage = AppLocalizations.of(context)
            .unableToSaveApplicationLanguage;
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

        _errorMessage = AppLocalizations.of(context)
            .unableToSaveDefaultScriptLanguage;
      });
    }
  }

  // ==========================================================================
  // _applicationLanguageLabel
  // ==========================================================================
  //
  // Purpose:
  //   Returns the localized label for an application-locale preference.
  //
  //   Explicit language choices use their native names so they remain easy to
  //   identify even when the current UI language is unfamiliar to the user.
  //
  // ==========================================================================
  String _applicationLanguageLabel(
    ApplicationLocalePreference applicationLocalePreference,
  ) {
    final localizations = AppLocalizations.of(context);

    switch (applicationLocalePreference) {
      case ApplicationLocalePreference.systemDefault:
        return localizations.applicationLanguageSystemDefault;

      case ApplicationLocalePreference.english:
        return localizations.applicationLanguageEnglish;

      case ApplicationLocalePreference.french:
        return localizations.applicationLanguageFrench;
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
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settingsTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                TeleprompterSectionHeading(
                  icon: Icons.settings_outlined,
                  title: localizations.applicationSettingsSection,
                ),
                const SizedBox(height: 8),
                Text(localizations.applicationLanguageExplanation),
                const SizedBox(height: 24),
                DropdownButtonFormField<ApplicationLocalePreference>(
                  initialValue: _applicationLocalePreference,
                  decoration: InputDecoration(
                    labelText: localizations.applicationLanguageLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: ApplicationLocalePreference.values.map((
                    applicationLocalePreference,
                  ) {
                    return DropdownMenuItem<ApplicationLocalePreference>(
                      value: applicationLocalePreference,
                      child: Text(
                        _applicationLanguageLabel(applicationLocalePreference),
                      ),
                    );
                  }).toList(),
                  onChanged: _saving
                      ? null
                      : (applicationLocalePreference) {
                          if (applicationLocalePreference == null) {
                            return;
                          }

                          _setApplicationLocalePreference(
                            applicationLocalePreference,
                          );
                        },
                ),
                const SizedBox(height: 36),
                TeleprompterSectionHeading(
                  icon: Icons.description_outlined,
                  title: localizations.teleprompterScriptsSettingsSection,
                ),
                const SizedBox(height: 8),
                Text(localizations.defaultScriptLanguageExplanation),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  initialValue: _defaultTeleprompterScriptLanguageTag,
                  decoration: InputDecoration(
                    labelText:
                        localizations.defaultTeleprompterScriptLanguageLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: TeleprompterScriptLanguages
                      .supportedTeleprompterScriptLanguages
                      .map((teleprompterScriptLanguage) {
                        return DropdownMenuItem<String>(
                          value: teleprompterScriptLanguage.languageTag,
                          child: Text(
                            TeleprompterScriptLanguageLocalizations.displayNameForLanguageTag(
                              context,
                              teleprompterScriptLanguage.languageTag,
                            ),
                          ),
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
                const SizedBox(height: 28),
                ExpansionTile(
                  initiallyExpanded: false,
                  title: Text(localizations.advancedSettingsTitle),
                  leading: const Icon(Icons.tune),
                  childrenPadding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    Text(localizations.modelSourcesWarning),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _asrSourceController,
                      enabled: !_saving,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: localizations.asrModelSourceLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _vadSourceController,
                      enabled: !_saving,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: localizations.vadModelSourceLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      children: [
                        FilledButton(
                          onPressed: _saving ? null : _saveModelSources,
                          child: Text(localizations.saveModelSources),
                        ),
                        OutlinedButton(
                          onPressed: _saving ? null : _restoreModelSources,
                          child: Text(localizations.restoreModelSourceDefaults),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_saving) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 12),
                Text(localizations.declaredLanguageOverridesDefault),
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
