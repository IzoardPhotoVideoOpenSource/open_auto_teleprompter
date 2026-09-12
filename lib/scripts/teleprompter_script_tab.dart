import 'package:flutter/material.dart';

import '../language/teleprompter_script_language.dart';
import '../language/teleprompter_script_language_localizations.dart';
import '../l10n/app_localizations.dart';
import '../language/teleprompter_script_language_resolver.dart';
import '../models/teleprompter_document.dart';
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
  final TeleprompterDocument? selectedTeleprompterScriptDocument;

  final String? selectedTeleprompterScriptLanguageTag;

  final TeleprompterScriptSelectedCallback onTeleprompterScriptSelected;

  const TeleprompterScriptTab({
    super.key,
    required this.selectedTeleprompterScriptDocument,
    required this.selectedTeleprompterScriptLanguageTag,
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
    final selectedTeleprompterScriptDocument =
        widget.selectedTeleprompterScriptDocument;

    final selectedTeleprompterScriptLanguageTag =
        widget.selectedTeleprompterScriptLanguageTag;

    final hasSelectedTeleprompterScript =
        selectedTeleprompterScriptDocument != null;

    final teleprompterScriptLanguageDisplayName =
        selectedTeleprompterScriptLanguageTag == null
        ? null
        : TeleprompterScriptLanguageLocalizations.displayNameForLanguageTag(
            context,
            selectedTeleprompterScriptLanguageTag,
          );

    final teleprompterScriptUsesDefaultLanguage =
        selectedTeleprompterScriptDocument != null &&
        selectedTeleprompterScriptDocument
                .declaredTeleprompterScriptLanguageTag ==
            null;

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
            if (hasSelectedTeleprompterScript) ...[
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(
                  context,
                ).spokenWordCount(selectedTeleprompterScriptDocument.wordCount),
              ),
              if (teleprompterScriptLanguageDisplayName != null) ...[
                const SizedBox(height: 8),
                Text(
                  teleprompterScriptUsesDefaultLanguage
                      ? AppLocalizations.of(context).scriptLanguageDefault(
                          teleprompterScriptLanguageDisplayName,
                        )
                      : AppLocalizations.of(
                          context,
                        ).scriptLanguage(teleprompterScriptLanguageDisplayName),
                ),
              ],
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
