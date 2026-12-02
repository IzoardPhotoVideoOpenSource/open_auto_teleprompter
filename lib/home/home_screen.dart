import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../language/teleprompter_script_language_resolver.dart';
import '../l10n/app_localizations.dart';
import '../models/teleprompter_document.dart';
import '../models/teleprompter_script_selection.dart';
import '../scripts/file_script_loader.dart';
import '../scripts/script_loader.dart';
import '../settings/teleprompter_display_settings.dart';
import '../widgets/application_navigation_menu.dart';
import '../settings/application_settings.dart';
import '../settings/settings_screen.dart';
import '../settings/teleprompter_settings.dart';
import '../teleprompter/teleprompter_session_view.dart';

/// Owns script selection, application navigation and display preferences.
class HomeScreen extends StatefulWidget {
  final ApplicationLocalePreference applicationLocalePreference;

  final ValueChanged<ApplicationLocalePreference>
  onApplicationLocalePreferenceChanged;

  final TeleprompterDisplayPreferences initialDisplayPreferences;
  final ScriptLoader? scriptLoader;

  const HomeScreen({
    super.key,
    required this.applicationLocalePreference,
    this.initialDisplayPreferences = const TeleprompterDisplayPreferences(),
    this.scriptLoader,
    required this.onApplicationLocalePreferenceChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();
  final TeleprompterDisplaySettings _displaySettings =
      TeleprompterDisplaySettings();
  late final ScriptLoader _scriptLoader =
      widget.scriptLoader ?? FileScriptLoader();
  late TeleprompterDisplayPreferences _displayPreferences =
      widget.initialDisplayPreferences;
  Future<void> _pendingSave = Future<void>.value();
  TeleprompterScriptSelection _teleprompterScriptSelection =
      const NoTeleprompterScriptSelected();
  bool _emptyMenuVisible = false;
  bool _overlaySupported = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_loadOverlayCapability());
    }
  }

  Future<void> _loadOverlayCapability() async {
    try {
      final capabilities = await const MethodChannel(
        'com.izoardphoto.openautoteleprompter/overlay',
      ).invokeMapMethod<String, bool>('capabilities');
      if (mounted) {
        setState(() => _overlaySupported = capabilities?['overlay'] == true);
      }
    } on PlatformException {
      // Unsupported or unavailable native host: keep the conventional UI.
    } on MissingPluginException {
      // No native host on this platform.
    }
  }

  bool _loading = false;
  String _loadError = '';

  void _updateDisplayPreferences(TeleprompterDisplayPreferences preferences) {
    setState(() => _displayPreferences = preferences);
  }

  void _saveDisplayPreferences() {
    final preferences = _displayPreferences;
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _displaySettings.save(preferences);
      } catch (_) {
        // Keep the current in-memory preferences if persistence fails.
      }
    });
  }

  Future<void> _chooseAnotherTeleprompterScript() async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _loadError = '';
    });
    try {
      final document = await _scriptLoader.loadScript();
      if (!mounted || document == null) {
        return;
      }
      if (document.wordCount == 0) {
        _showTeleprompterScriptLoadError(
          AppLocalizations.of(context).selectedScriptContainsNoSpokenText,
        );
        return;
      }
      final defaultLanguage = await _teleprompterSettings
          .getDefaultTeleprompterScriptLanguageTag();
      if (!mounted) {
        return;
      }
      final language = TeleprompterScriptLanguageResolver.resolveLanguageTag(
        teleprompterScriptDocument: document,
        defaultTeleprompterScriptLanguageTag: defaultLanguage,
      );
      setState(() {
        _teleprompterScriptSelection = SelectedTeleprompterScript(
          teleprompterScriptDocument: document,
          teleprompterScriptLanguageTag: language,
        );
        _emptyMenuVisible = false;
      });
    } catch (_) {
      if (mounted) {
        _showTeleprompterScriptLoadError(
          AppLocalizations.of(context).unableToLoadSelectedScript,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showTeleprompterScriptLoadError(String message) {
    setState(() => _loadError = message);
    if (_teleprompterScriptSelection is SelectedTeleprompterScript) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // ==========================================================================
  // _openSettings
  // ==========================================================================
  //
  // Purpose:
  //   Opens application settings and then refreshes the effective language of
  //   the currently selected teleprompter script.
  //
  //   Scripts which declare their own language remain unchanged. Scripts which
  //   rely on the user's default language adopt the newly selected default.
  //
  // ==========================================================================
  Future<void> _openSettings() async {
    if (_loading) {
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(
          applicationLocalePreference: widget.applicationLocalePreference,
          onApplicationLocalePreferenceChanged:
              widget.onApplicationLocalePreferenceChanged,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    await _refreshSelectedTeleprompterScriptLanguage();
  }

  // ==========================================================================
  // _refreshSelectedTeleprompterScriptLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Re-resolves the effective language of the selected teleprompter script
  //   using the current default teleprompter-script language setting.
  //
  //   Updating the resolved language changes the key of
  //   TeleprompterSessionView, causing a new speech session to be constructed
  //   only when the effective language actually changes.
  //
  // ==========================================================================
  Future<void> _refreshSelectedTeleprompterScriptLanguage() async {
    final selection = _teleprompterScriptSelection;

    if (selection is! SelectedTeleprompterScript) {
      return;
    }

    final defaultTeleprompterScriptLanguageTag = await _teleprompterSettings
        .getDefaultTeleprompterScriptLanguageTag();

    final teleprompterScriptLanguageTag =
        TeleprompterScriptLanguageResolver.resolveLanguageTag(
          teleprompterScriptDocument: selection.teleprompterScriptDocument,
          defaultTeleprompterScriptLanguageTag:
              defaultTeleprompterScriptLanguageTag,
        );

    if (!mounted ||
        !identical(_teleprompterScriptSelection, selection) ||
        teleprompterScriptLanguageTag ==
            selection.teleprompterScriptLanguageTag) {
      return;
    }

    setState(() {
      _teleprompterScriptSelection = selection.withLanguageTag(
        teleprompterScriptLanguageTag,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final selection = _teleprompterScriptSelection;
    final strings = AppLocalizations.of(context);
    if (selection case SelectedTeleprompterScript(
      :final teleprompterScriptDocument,
      :final teleprompterScriptLanguageTag,
    )) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: TeleprompterSessionView(
          key: ValueKey<(TeleprompterDocument, String)>((
            teleprompterScriptDocument,
            teleprompterScriptLanguageTag,
          )),
          teleprompterScriptDocument: teleprompterScriptDocument,
          teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
          onChangeTeleprompterScript: _chooseAnotherTeleprompterScript,
          onOpenSettings: _openSettings,
          displayPreferences: _displayPreferences,
          onDisplayPreferencesChanged: _updateDisplayPreferences,
          onSaveDisplayPreferences: _saveDisplayPreferences,
        ),
      );
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const Key('home-menu-button'),
                      tooltip: MaterialLocalizations.of(context)
                          .openAppDrawerTooltip,
                      onPressed: _loading
                          ? null
                          : () {
                              setState(() => _emptyMenuVisible = true);
                            },
                      icon: const Icon(Icons.menu),
                    ),
                    Expanded(child: Text(strings.appTitle)),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.slideshow_outlined, size: 72),
                          const SizedBox(height: 24),
                          Text(
                            strings.noTeleprompterScriptSelected,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            strings.chooseTeleprompterScriptBeforeStarting,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: _loading
                                ? null
                                : _chooseAnotherTeleprompterScript,
                            icon: const Icon(Icons.folder_open),
                            label: Text(
                              _loading
                                  ? strings.loading
                                  : strings.openScriptButton,
                            ),
                          ),
                          if (_loadError.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              _loadError,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_emptyMenuVisible)
            ApplicationNavigationMenu(
              preferences: _displayPreferences,
              showOverlayOpacity: _overlaySupported,
              menuLabel: strings.applicationMenuTitle,
              displayLabel: strings.displayControlsTooltip,
              loadScriptLabel: strings.openScriptButton,
              canDismiss: !_loading,
              statusMessage: _loading ? strings.loading : '',
              errorMessage: _loadError,
              onDismiss: () => setState(() => _emptyMenuVisible = false),
              onLoadScript: _chooseAnotherTeleprompterScript,
              onOpenSettings: _openSettings,
              onPreferencesChanged: _updateDisplayPreferences,
              onSavePreferences: _saveDisplayPreferences,
            ),
        ],
      ),
    );
  }
}
