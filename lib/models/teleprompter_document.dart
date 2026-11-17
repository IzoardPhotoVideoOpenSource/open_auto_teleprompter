import 'script_line.dart';
import 'teleprompter_document_content.dart';

// Consistent lifecycle terminology: uninitialized has never been loaded,
// initializing is being prepared, ready has valid usable content, error means
// a load failed, and disposed is terminal.
enum TeleprompterDocumentState {
  uninitialized,
  initializing,
  ready,
  error,
  disposed,
}

// Stable identity and lifecycle owner for immutable teleprompter-script
// content. Consumers retain the document, not independent content lists.
class TeleprompterDocument {
  TeleprompterDocumentContent _content;
  TeleprompterDocumentState _state;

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
      TeleprompterDocumentState.ready,
    );
  }

  // A document exists before content is loaded. Its content is never null.
  TeleprompterDocument.empty()
    : _content = TeleprompterDocumentContent.empty(),
      _state = TeleprompterDocumentState.uninitialized;

  // Creates an already prepared document, preserving the parser's public API.
  TeleprompterDocument.fromContent(TeleprompterDocumentContent content)
    : this._(content, TeleprompterDocumentState.ready);

  TeleprompterDocument._(this._content, this._state);

  TeleprompterDocumentState get state => _state;

  // Starts an initial load or retry/reload, retaining the previous immutable
  // content until a complete replacement is available.
  void beginLoading() {
    if (_state != TeleprompterDocumentState.uninitialized &&
        _state != TeleprompterDocumentState.error &&
        _state != TeleprompterDocumentState.ready) {
      throw StateError('Cannot begin loading while document is $_state.');
    }
    _state = TeleprompterDocumentState.initializing;
  }

  // Replace the entire content snapshot before reporting readiness.
  void completeLoading(TeleprompterDocumentContent content) {
    if (_state != TeleprompterDocumentState.initializing) {
      throw StateError('Cannot complete loading while document is $_state.');
    }
    _content = content;
    _state = TeleprompterDocumentState.ready;
  }

  void failLoading() {
    if (_state != TeleprompterDocumentState.initializing) {
      throw StateError('Cannot fail loading while document is $_state.');
    }
    _state = TeleprompterDocumentState.error;
  }

  // Terminal state. The immutable content remains readable for existing
  // consumers, but no further lifecycle transitions are permitted.
  void dispose() {
    if (_state == TeleprompterDocumentState.disposed) {
      throw StateError('Document has already been disposed.');
    }
    _state = TeleprompterDocumentState.disposed;
  }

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

  int lineIndexForWord(int wordIndex) => _content.lineIndexForWord(wordIndex);

  ScriptLine? lineForWord(int wordIndex) => _content.lineForWord(wordIndex);
}
