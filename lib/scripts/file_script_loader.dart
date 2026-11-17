import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';

import '../models/teleprompter_document.dart';
import '../parsing/script_parser.dart';
import '../settings/teleprompter_script_selection_settings.dart';
import 'script_loader.dart';

// ============================================================================
// FileScriptLoader
// ============================================================================
//
// Purpose:
//   Loads a teleprompter script from a local file selected by the user.
//
//   The loader:
//     - asks the operating system to select a Markdown or text file;
//     - remembers the last desktop directory used;
//     - reads the selected file as bytes;
//     - decodes it as UTF-8;
//     - removes an optional UTF-8 BOM;
//     - parses the source text using ScriptParser;
//     - returns the resulting TeleprompterDocument.
//
// ============================================================================
class FileScriptLoader implements ScriptLoader {
  static const XTypeGroup _teleprompterScriptTypes = XTypeGroup(
    label: 'Teleprompter scripts',
    extensions: ['md', 'txt'],
  );

  final ScriptParser _parser;

  final TeleprompterScriptSelectionSettings
  _teleprompterScriptSelectionSettings = TeleprompterScriptSelectionSettings();

  FileScriptLoader({ScriptParser? parser}) : _parser = parser ?? ScriptParser();

  // ==========================================================================
  // loadScript
  // ==========================================================================
  //
  // Purpose:
  //   Allows the user to select a supported local teleprompter script and
  //   returns the parsed TeleprompterDocument.
  //
  //   Desktop platforms start in the directory containing the previously
  //   selected teleprompter script.
  //
  //   Returns null if the user cancels the file picker.
  //
  // ==========================================================================
  @override
  Future<TeleprompterDocument?> loadScript() async {
    String? initialDirectory;

    if (_usesDesktopFilePicker) {
      initialDirectory = await _teleprompterScriptSelectionSettings
          .getLastTeleprompterScriptDirectory();
    }

    final file = await openFile(
      acceptedTypeGroups: const [_teleprompterScriptTypes],
      initialDirectory: initialDirectory,
    );

    if (file == null) {
      return null;
    }

    // A cancelled file picker never changes the current selection.
    // Once a file is chosen, this candidate owns the loading lifecycle.
    final teleprompterScriptDocument = TeleprompterDocument.empty();
    teleprompterScriptDocument.beginLoading();

    try {
      if (_usesDesktopFilePicker) {
        final selectedFilePath = file.path;

        await _teleprompterScriptSelectionSettings
            .setLastTeleprompterScriptDirectory(
              File(selectedFilePath).parent.path,
            );
      }

      final bytes = await file.readAsBytes();

      var sourceText = utf8.decode(bytes);

      if (sourceText.startsWith('\\uFEFF')) {
        sourceText = sourceText.substring(1);
      }

      final content = _parser.parseContent(sourceText);
      teleprompterScriptDocument.completeLoading(content);
      return teleprompterScriptDocument;
    } catch (_) {
      teleprompterScriptDocument.failLoading();
      rethrow;
    }
  }

  // ==========================================================================
  // _usesDesktopFilePicker
  // ==========================================================================
  //
  // Purpose:
  //   Identifies platforms on which a desktop-style initial directory should
  //   be supplied to the native file-selection dialog.
  //
  // ==========================================================================
  bool get _usesDesktopFilePicker {
    return Platform.isMacOS || Platform.isWindows || Platform.isLinux;
  }
}
