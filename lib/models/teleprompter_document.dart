import 'script_line.dart';
import 'teleprompter_document_content.dart';

// The stable document identity and access boundary for teleprompter-script
// content. Consumers retain this object rather than independent content lists.
//
// Lifecycle state and controlled content replacement will be introduced
// separately. For now, documents continue to be fully built at construction.
class TeleprompterDocument {
  final TeleprompterDocumentContent _content;

  factory TeleprompterDocument({
    required String sourceText,
    required List<ScriptLine> lines,
    String? declaredTeleprompterScriptLanguageTag,
  }) {
    return TeleprompterDocument._(
      TeleprompterDocumentContent(
        sourceText: sourceText,
        lines: lines,
        declaredTeleprompterScriptLanguageTag:
            declaredTeleprompterScriptLanguageTag,
      ),
    );
  }

  TeleprompterDocument._(this._content);

  String get sourceText => _content.sourceText;

  String? get declaredTeleprompterScriptLanguageTag =>
      _content.declaredTeleprompterScriptLanguageTag;

  List<ScriptLine> get lines => _content.lines;

  List<String> get words => _content.words;

  List<String> get normalizedWords => _content.normalizedWords;

  int get wordCount => _content.wordCount;

  bool get hasContent => _content.hasContent;

  String? wordAt(int wordIndex) => _content.wordAt(wordIndex);

  String? normalizedWordAt(int wordIndex) =>
      _content.normalizedWordAt(wordIndex);

  int lineIndexForWord(int wordIndex) =>
      _content.lineIndexForWord(wordIndex);

  ScriptLine? lineForWord(int wordIndex) => _content.lineForWord(wordIndex);
}
