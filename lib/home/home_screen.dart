import 'package:flutter/material.dart';

import '../language/teleprompter_script_language_resolver.dart';
import '../l10n/app_localizations.dart';
import '../models/teleprompter_document.dart';
import '../scripts/teleprompter_script_tab.dart';
import '../settings/application_settings.dart';
import '../settings/settings_screen.dart';
import '../settings/teleprompter_settings.dart';
import '../teleprompter/teleprompter_session_view.dart';

// ============================================================================
// HomeScreen
// ============================================================================
//
// Purpose:
//   Provides the application's primary navigation and owns the current
//   teleprompter-script selection.
//
//   The selected TeleprompterDocument and its resolved language are shared
//   between the Script and Teleprompter tabs.
//
//   An IndexedStack keeps the active teleprompter session mounted while the
//   user moves between tabs.
//
// ============================================================================
class HomeScreen extends StatefulWidget {
  final ApplicationLocalePreference applicationLocalePreference;

  final ValueChanged<ApplicationLocalePreference>
  onApplicationLocalePreferenceChanged;

  const HomeScreen({
    super.key,
    required this.applicationLocalePreference,
    required this.onApplicationLocalePreferenceChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ============================================================================
// _HomeScreenState
// ============================================================================
//
// Purpose:
//   Owns application-shell state for the currently selected teleprompter
//   script and primary tab selection.
//
// ============================================================================
class _HomeScreenState extends State<HomeScreen> {
  static const int _teleprompterScriptTabIndex = 0;

  static const int _teleprompterTabIndex = 1;

  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();

  int _selectedTabIndex = _teleprompterScriptTabIndex;

  TeleprompterDocument? _selectedTeleprompterScriptDocument;

  String? _selectedTeleprompterScriptLanguageTag;

  bool _teleprompterRunning = false;

  // ==========================================================================
  // _handleTeleprompterScriptSelected
  // ==========================================================================
  //
  // Purpose:
  //   Stores a newly selected teleprompter script and its already-resolved
  //   language.
  //
  //   HomeScreen deliberately owns these values so script selection and the
  //   teleprompter session remain separate UI responsibilities.
  //
  // ==========================================================================
  void _handleTeleprompterScriptSelected(
    TeleprompterDocument teleprompterScriptDocument,
    String teleprompterScriptLanguageTag,
  ) {
    setState(() {
      _selectedTeleprompterScriptDocument = teleprompterScriptDocument;

      _selectedTeleprompterScriptLanguageTag = teleprompterScriptLanguageTag;
    });
  }

  // ==========================================================================
  // _selectTab
  // ==========================================================================
  //
  // Purpose:
  //   Changes the currently visible primary application tab.
  //
  // ==========================================================================
  void _selectTab(int tabIndex) {
    if (tabIndex != _teleprompterScriptTabIndex &&
        tabIndex != _teleprompterTabIndex) {
      return;
    }

    setState(() {
      _selectedTabIndex = tabIndex;
    });
  }

  // ==========================================================================
  // _handleTeleprompterRunningChanged
  // ==========================================================================
  //
  // Purpose:
  //   Enters or leaves the immersive teleprompter presentation state.
  //
  //   While recognition is running, the app bar and bottom navigation are
  //   removed so the teleprompter can use the full display. Pausing restores
  //   the normal application shell.
  //
  // ==========================================================================
  void _handleTeleprompterRunningChanged(bool running) {
    if (_teleprompterRunning == running) {
      return;
    }

    setState(() {
      _teleprompterRunning = running;
    });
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
    final teleprompterScriptDocument = _selectedTeleprompterScriptDocument;

    if (teleprompterScriptDocument == null) {
      return;
    }

    final defaultTeleprompterScriptLanguageTag = await _teleprompterSettings
        .getDefaultTeleprompterScriptLanguageTag();

    final teleprompterScriptLanguageTag =
        TeleprompterScriptLanguageResolver.resolveLanguageTag(
          teleprompterScriptDocument: teleprompterScriptDocument,
          defaultTeleprompterScriptLanguageTag:
              defaultTeleprompterScriptLanguageTag,
        );

    if (!mounted ||
        teleprompterScriptLanguageTag ==
            _selectedTeleprompterScriptLanguageTag) {
      return;
    }

    setState(() {
      _selectedTeleprompterScriptLanguageTag = teleprompterScriptLanguageTag;
    });
  }

  // ==========================================================================
  // _buildTeleprompterTab
  // ==========================================================================
  //
  // Purpose:
  //   Builds either the active teleprompter session or a helpful empty state
  //   when no teleprompter script has yet been selected.
  //
  // ==========================================================================
  Widget _buildTeleprompterTab() {
    final teleprompterScriptDocument = _selectedTeleprompterScriptDocument;

    final teleprompterScriptLanguageTag =
        _selectedTeleprompterScriptLanguageTag;

    if (teleprompterScriptDocument == null ||
        teleprompterScriptLanguageTag == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.slideshow_outlined, size: 72),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context).noTeleprompterScriptSelected,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)
                    .chooseTeleprompterScriptBeforeStarting,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  _selectTab(_teleprompterScriptTabIndex);
                },
                icon: const Icon(Icons.folder_open),
                label: Text(AppLocalizations.of(context).chooseScriptButton),
              ),
            ],
          ),
        ),
      );
    }

    return TeleprompterSessionView(
      key: ValueKey<(TeleprompterDocument, String)>((
        teleprompterScriptDocument,
        teleprompterScriptLanguageTag,
      )),
      teleprompterScriptDocument: teleprompterScriptDocument,
      teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
      onRunningChanged: _handleTeleprompterRunningChanged,
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the main application shell with Script and Teleprompter tabs plus
  //   access to application settings.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _teleprompterRunning
          ? null
          : AppBar(
              title: Text(AppLocalizations.of(context).appTitle),
              actions: [
                IconButton(
                  onPressed: _openSettings,
                  tooltip: AppLocalizations.of(context).settingsTooltip,
                  icon: const Icon(Icons.settings),
                ),
              ],
            ),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [
          TeleprompterScriptTab(
            selectedTeleprompterScriptDocument:
                _selectedTeleprompterScriptDocument,
            selectedTeleprompterScriptLanguageTag:
                _selectedTeleprompterScriptLanguageTag,
            onTeleprompterScriptSelected: _handleTeleprompterScriptSelected,
          ),
          _buildTeleprompterTab(),
        ],
      ),
      bottomNavigationBar: _teleprompterRunning
          ? null
          : NavigationBar(
              selectedIndex: _selectedTabIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.description_outlined),
                  selectedIcon: Icon(Icons.description),
                  label: AppLocalizations.of(context).scriptTabLabel,
                ),
                NavigationDestination(
                  icon: Icon(Icons.slideshow_outlined),
                  selectedIcon: Icon(Icons.slideshow),
                  label: AppLocalizations.of(context).teleprompterTabLabel,
                ),
              ],
            ),
    );
  }
}
