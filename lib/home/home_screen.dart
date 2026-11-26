import 'package:material_ui/material_ui.dart';

import '../language/teleprompter_script_language_resolver.dart';
import '../l10n/app_localizations.dart';
import '../models/teleprompter_document.dart';
import '../models/teleprompter_script_selection.dart';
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

  final GlobalKey<TeleprompterScriptTabState> _teleprompterScriptPickerKey =
      GlobalKey<TeleprompterScriptTabState>();

  int _selectedTabIndex = _teleprompterScriptTabIndex;

  TeleprompterScriptSelection _teleprompterScriptSelection =
      const NoTeleprompterScriptSelected();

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
      _teleprompterScriptSelection = SelectedTeleprompterScript(
        teleprompterScriptDocument: teleprompterScriptDocument,
        teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
      );
      _selectedTabIndex = _teleprompterTabIndex;
    });
  }

  // ==========================================================================
  // _selectTab
  // ==========================================================================
  //
  // Purpose:
  //   Opens the script chooser or returns to the presentation.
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

  // Direct native picker access for the presentation menu. Cancelling leaves
  // the current script and paused controls untouched.
  void _chooseAnotherTeleprompterScript() {
    _teleprompterScriptPickerKey.currentState?.chooseTeleprompterScript();
  }

  void _showTeleprompterScriptLoadError(String message) {
    if (!mounted || _selectedTabIndex != _teleprompterTabIndex) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
    final selection = _teleprompterScriptSelection;

    if (selection case SelectedTeleprompterScript(
      :final teleprompterScriptDocument,
      :final teleprompterScriptLanguageTag,
    )) {
      return TeleprompterSessionView(
        key: ValueKey<(TeleprompterDocument, String)>((
          teleprompterScriptDocument,
          teleprompterScriptLanguageTag,
        )),
        teleprompterScriptDocument: teleprompterScriptDocument,
        teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
        onChangeTeleprompterScript: _chooseAnotherTeleprompterScript,
        onOpenSettings: _openSettings,
      );
    }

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

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the presenting surface and a temporary script chooser.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final hasSelectedTeleprompterScript =
        _teleprompterScriptSelection is SelectedTeleprompterScript;
    final choosingTeleprompterScript =
        _selectedTabIndex == _teleprompterScriptTabIndex;

    return Scaffold(
      // The session paints its own opaque or translucent reading background.
      backgroundColor:
          hasSelectedTeleprompterScript && !choosingTeleprompterScript
          ? Colors.transparent
          : null,
      // With a script selected, the paused overlay is the operational UI.
      // Only the temporary script chooser uses the application app bar.
      appBar: choosingTeleprompterScript
          ? AppBar(
              title: Text(AppLocalizations.of(context).appTitle),
              leading: hasSelectedTeleprompterScript
                  ? IconButton(
                      onPressed: () => _selectTab(_teleprompterTabIndex),
                      tooltip: AppLocalizations.of(context)
                          .teleprompterTabLabel,
                      icon: const Icon(Icons.arrow_back),
                    )
                  : null,
              actions: [
                IconButton(
                  onPressed: _openSettings,
                  tooltip: AppLocalizations.of(context).settingsTooltip,
                  icon: const Icon(Icons.settings),
                ),
              ],
            )
          : null,
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [
          TeleprompterScriptTab(
            key: _teleprompterScriptPickerKey,
            teleprompterScriptSelection: _teleprompterScriptSelection,
            onTeleprompterScriptSelected: _handleTeleprompterScriptSelected,
            onTeleprompterScriptLoadError: _showTeleprompterScriptLoadError,
          ),
          _buildTeleprompterTab(),
        ],
      ),
    );
  }
}
