import 'package:flutter/material.dart';

import '../language/teleprompter_script_language_resolver.dart';
import '../settings/teleprompter_settings.dart';
import '../teleprompter/teleprompter_screen.dart';
import 'file_script_loader.dart';
import 'script_loader.dart';

// ============================================================================
// TeleprompterScriptSelectionScreen
// ============================================================================
//
// Purpose:
//   Provides the application's script-selection screen.
//
//   This screen knows only about the ScriptLoader abstraction. It requests a
//   complete TeleprompterDocument, resolves its effective teleprompter-script
//   language, and only then creates a new teleprompter session.
//
//   It deliberately has no knowledge of ScriptParser, file formats or the
//   mechanism used to obtain script text.
//
// ============================================================================
class TeleprompterScriptSelectionScreen extends StatefulWidget {
  const TeleprompterScriptSelectionScreen({super.key});

  @override
  State<TeleprompterScriptSelectionScreen> createState() =>
      _TeleprompterScriptSelectionScreenState();
}

// ============================================================================
// _TeleprompterScriptSelectionScreenState
// ============================================================================
//
// Purpose:
//   Manages teleprompter-script acquisition, language resolution, and
//   navigation into a teleprompter session.
//
// ============================================================================
class _TeleprompterScriptSelectionScreenState
    extends State<TeleprompterScriptSelectionScreen> {
  final ScriptLoader _teleprompterScriptLoader = FileScriptLoader();

  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();

  bool _loading = false;

  String _errorMessage = '';

  // ==========================================================================
  // _loadScript
  // ==========================================================================
  //
  // Purpose:
  //   Requests a TeleprompterDocument from the configured ScriptLoader.
  //
  //   If the user cancels selection, no navigation occurs.
  //
  //   A document containing no spoken words is rejected because there would be
  //   nothing for the speech matcher to follow.
  //
  // ==========================================================================
  Future<void> _loadScript() async {
    if (_loading) {
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = '';
    });

    try {
      final teleprompterScriptDocument = await _teleprompterScriptLoader
          .loadScript();

      if (!mounted) {
        return;
      }

      if (teleprompterScriptDocument == null) {
        setState(() {
          _loading = false;
        });

        return;
      }

      if (teleprompterScriptDocument.wordCount == 0) {
        setState(() {
          _loading = false;
          _errorMessage =
              'The selected teleprompter script contains no spoken text.';
        });

        return;
      }

      final defaultTeleprompterScriptLanguageTag = await _teleprompterSettings
          .getDefaultTeleprompterScriptLanguageTag();

      if (!mounted) {
        return;
      }

      final teleprompterScriptLanguageTag =
          TeleprompterScriptLanguageResolver.resolveLanguageTag(
            teleprompterScriptDocument: teleprompterScriptDocument,
            defaultTeleprompterScriptLanguageTag:
                defaultTeleprompterScriptLanguageTag,
          );

      setState(() {
        _loading = false;
      });

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => TeleprompterScreen(
            teleprompterScriptDocument: teleprompterScriptDocument,
            teleprompterScriptLanguageTag: teleprompterScriptLanguageTag,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _errorMessage = 'Unable to load the selected teleprompter script.';
      });
    }
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the script-selection interface.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auto Teleprompter')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.article_outlined, size: 72),
              const SizedBox(height: 24),
              Text(
                'Choose a script to begin',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _loading ? null : _loadScript,
                icon: const Icon(Icons.folder_open),
                label: Text(_loading ? 'Loading...' : 'Open Script'),
              ),
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
