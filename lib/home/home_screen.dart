import 'package:flutter/material.dart';

import '../models/teleprompter_document.dart';
import '../scripts/teleprompter_script_tab.dart';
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
  const HomeScreen({super.key});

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

  int _selectedTabIndex = _teleprompterScriptTabIndex;

  TeleprompterDocument? _selectedTeleprompterScriptDocument;

  String? _selectedTeleprompterScriptLanguageTag;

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
    setState(() {
      _selectedTabIndex = tabIndex;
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
                'No teleprompter script selected',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'Choose a teleprompter script before starting the teleprompter.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  _selectTab(_teleprompterScriptTabIndex);
                },
                icon: const Icon(Icons.folder_open),
                label: const Text('Choose Script'),
              ),
            ],
          ),
        ),
      );
    }

    return TeleprompterSessionView(
      key: ValueKey<TeleprompterDocument>(teleprompterScriptDocument),
      teleprompterScriptDocument: teleprompterScriptDocument,
      teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the main application shell with Script and Teleprompter tabs.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auto Teleprompter')),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Script',
          ),
          NavigationDestination(
            icon: Icon(Icons.slideshow_outlined),
            selectedIcon: Icon(Icons.slideshow),
            label: 'Teleprompter',
          ),
        ],
      ),
    );
  }
}
