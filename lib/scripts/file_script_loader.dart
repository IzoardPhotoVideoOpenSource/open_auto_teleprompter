import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import '../models/teleprompter_document.dart';
import '../parsing/script_parser.dart';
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
//     - reads the selected file as bytes;
//     - decodes it as UTF-8;
//     - removes an optional UTF-8 BOM;
//     - parses the source text using ScriptParser;
//     - returns the resulting TeleprompterDocument.
//
//   File handling and parsing are therefore encapsulated behind ScriptLoader.
//
// ============================================================================
class FileScriptLoader implements ScriptLoader {
  final ScriptParser _parser;

  FileScriptLoader({ScriptParser? parser}) : _parser = parser ?? ScriptParser();

  // ==========================================================================
  // loadScript
  // ==========================================================================
  //
  // Purpose:
  //   Allows the user to select a supported local script file and returns the
  //   parsed TeleprompterDocument.
  //
  //   Returns null if the user cancels the file picker.
  //
  // ==========================================================================
  @override
  Future<TeleprompterDocument?> loadScript() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['md', 'txt'],
    );

    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();

    var sourceText = utf8.decode(bytes);

    if (sourceText.startsWith('\uFEFF')) {
      sourceText = sourceText.substring(1);
    }

    return _parser.parse(sourceText);
  }
}
