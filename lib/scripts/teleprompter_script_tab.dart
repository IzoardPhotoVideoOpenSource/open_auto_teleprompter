import 'package:flutter/material.dart';

import '../language/teleprompter_script_language_localizations.dart';
import '../l10n/app_localizations.dart';
import '../language/teleprompter_script_language_resolver.dart';
import '../models/teleprompter_document.dart';
import '../models/teleprompter_script_selection.dart';
import '../settings/teleprompter_settings.dart';
import 'file_script_loader.dart';
import 'script_loader.dart';

// ============================================================================
// TeleprompterScriptSelectedCallback
// ============================================================================
//
// Purpose:
//   Reports a fully loaded teleprompter script and its resolved, non-null
//   language back to the application shell.
//
// ============================================================================
typedef TeleprompterScriptSelectedCallback = void Function(
  TeleprompterDocument teleprompterScriptDocument,
  String teleprompterScriptLanguageTag,
);

// ============================================================================
// TeleprompterScriptTab
// ============================================================================
//
// Purpose:
//   Provides teleprompter-script selection within the application shell.
//
//   This widget knows only about the ScriptLoader abstraction. It requests a
//   complete TeleprompterDocument, resolves its effective teleprompter-script
//   language, and reports both values to its parent.
//
//   It deliberately has no knowledge of ScriptParser, file formats, speech
//   models, or the teleprompter session.
//
// ============================================================================
class TeleprompterScriptTab extends StatefulWidget {
  final TeleprompterScriptSelection teleprompterScriptSelection;

  final TeleprompterScriptSelectedCallback onTeleprompterScriptSelected;

  const TeleprompterScriptTab({
    super.key,
    required this.teleprompterScriptSelection,
    required this.onTeleprompterScriptSelected,
  });

  @override
  State<TeleprompterScriptTab> createState() => _TeleprompterScriptTabState();
}

// ============================================================================
// _TeleprompterScriptTabState
// ============================================================================
//
// Purpose:
//   Manages teleprompter-script acquisition and language resolution.
//
// ============================================================================
class _TeleprompterScriptTabState extends State<TeleprompterScriptTab> {
  final ScriptLoader _teleprompterScriptLoader = FileScriptLoader();

  final TeleprompterSettings _teleprompterSettings = TeleprompterSettings();

  bool _loading = false;

  String _errorMessage = '';

  // ==========================================================================
  // _loadTeleprompterScript
  // ==========================================================================
  //
  // Purpose:
  //   Requests a TeleprompterDocument from the configured ScriptLoader,
  //   resolves its effective teleprompter-script language, and reports the
  //   completed selection to HomeScreen.
  //
  //   If the user cancels selection, the existing selection is unchanged.
  //
  // ==========================================================================
  Future<void> _loadTeleprompterScript() async {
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
          _errorMessage = AppLocalizations.of(context)
              .selectedScriptContainsNoSpokenText;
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

      widget.onTeleprompterScriptSelected(
        teleprompterScriptDocument,
        teleprompterScriptLanguageTag,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _errorMessage = AppLocalizations.of(context).unableToLoadSelectedScript;
      });
    }
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the teleprompter-script selection tab.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final selection = widget.teleprompterScriptSelection;
    final hasSelectedTeleprompterScript = selection is SelectedTeleprompterScript;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasSelectedTeleprompterScript
                  ? Icons.description
                  : Icons.article_outlined,
              size: 72,
            ),
            const SizedBox(height: 24),
            Text(
              hasSelectedTeleprompterScript
                  ? AppLocalizations.of(context).teleprompterScriptReady
                  : AppLocalizations.of(context).chooseTeleprompterScript,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (selection case SelectedTeleprompterScript(
              :final teleprompterScriptDocument,
              :final teleprompterScriptLanguageTag,
            )) ...[
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context).spokenWordCount(
                  teleprompterScriptDocument.wordCount,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag ==
                        null
                    ? AppLocalizations.of(context).scriptLanguageDefault(
                        TeleprompterScriptLanguageLocalizations
                            .displayNameForLanguageTag(
                              context,
                              teleprompterScriptLanguageTag,
                            ),
                      )
                    : AppLocalizations.of(context).scriptLanguage(
                        TeleprompterScriptLanguageLocalizations
                            .displayNameForLanguageTag(
                              context,
                              teleprompterScriptLanguageTag,
                            ),
                      ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _loadTeleprompterScript,
              icon: const Icon(Icons.folder_open),
              label: Text(
                _loading
                    ? AppLocalizations.of(context).loading
                    : hasSelectedTeleprompterScript
                    ? AppLocalizations.of(context).chooseAnotherScriptButton
                    : AppLocalizations.of(context).openScriptButton,
              ),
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
    );
  }
}
