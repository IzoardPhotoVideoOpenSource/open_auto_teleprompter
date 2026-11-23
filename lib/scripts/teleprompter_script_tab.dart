import 'package:material_ui/material_ui.dart';

import '../language/teleprompter_script_language_localizations.dart';
import '../l10n/app_localizations.dart';
import '../language/teleprompter_script_language_resolver.dart';
import '../models/teleprompter_document.dart';
import '../models/teleprompter_script_selection.dart';
import '../settings/teleprompter_settings.dart';
import '../widgets/teleprompter_section_heading.dart';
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

  final ValueChanged<String>? onTeleprompterScriptLoadError;

  const TeleprompterScriptTab({
    super.key,
    required this.teleprompterScriptSelection,
    required this.onTeleprompterScriptSelected,
    this.onTeleprompterScriptLoadError,
  });

  @override
  State<TeleprompterScriptTab> createState() => TeleprompterScriptTabState();
}

// ============================================================================
// _TeleprompterScriptTabState
// ============================================================================
//
// Purpose:
//   Manages teleprompter-script acquisition and language resolution.
//
// ============================================================================
class TeleprompterScriptTabState extends State<TeleprompterScriptTab> {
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
  Future<void> chooseTeleprompterScript() async {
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
        final errorMessage = AppLocalizations.of(context)
            .selectedScriptContainsNoSpokenText;
        setState(() {
          _loading = false;
          _errorMessage = errorMessage;
        });
        widget.onTeleprompterScriptLoadError?.call(errorMessage);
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

      final errorMessage = AppLocalizations.of(context)
          .unableToLoadSelectedScript;
      setState(() {
        _loading = false;
        _errorMessage = errorMessage;
      });
      widget.onTeleprompterScriptLoadError?.call(errorMessage);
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
    final hasSelectedTeleprompterScript =
        selection is SelectedTeleprompterScript;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TeleprompterSectionHeading(
              icon: hasSelectedTeleprompterScript
                  ? Icons.description
                  : Icons.article_outlined,
              title: hasSelectedTeleprompterScript
                  ? AppLocalizations.of(context).teleprompterScriptReady
                  : AppLocalizations.of(context).chooseTeleprompterScript,
            ),
            if (selection case SelectedTeleprompterScript(
              :final teleprompterScriptDocument,
              :final teleprompterScriptLanguageTag,
            )) ...[
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)
                    .spokenWordCount(teleprompterScriptDocument.wordCount),
              ),
              const SizedBox(height: 8),
              Text(
                teleprompterScriptDocument
                            .declaredTeleprompterScriptLanguageTag ==
                        null
                    ? AppLocalizations.of(context).scriptLanguageDefault(
                        TeleprompterScriptLanguageLocalizations.displayNameForLanguageTag(
                          context,
                          teleprompterScriptLanguageTag,
                        ),
                      )
                    : AppLocalizations.of(context).scriptLanguage(
                        TeleprompterScriptLanguageLocalizations.displayNameForLanguageTag(
                          context,
                          teleprompterScriptLanguageTag,
                        ),
                      ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : chooseTeleprompterScript,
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
