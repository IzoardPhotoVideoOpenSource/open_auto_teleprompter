import '../text/word_normalizer.dart';
import 'script_line.dart';

// Immutable, internally consistent semantic content for one teleprompter script.
//
// Build a new instance to replace content as a unit; individual word lists and
// indexes are never updated independently.
class TeleprompterDocumentContent {
  final String sourceText;
  final String? declaredTeleprompterScriptLanguageTag;
  final List<ScriptLine> lines;
  final List<String> words;
  final List<String> normalizedWords;
  final List<int> _wordLineIndices;

  TeleprompterDocumentContent._({
    required this.sourceText,
    required this.declaredTeleprompterScriptLanguageTag,
    required this.lines,
    required this.words,
    required this.normalizedWords,
    required this._wordLineIndices,
  });

  factory TeleprompterDocumentContent({
    required String sourceText,
    required List<ScriptLine> lines,
    String? declaredTeleprompterScriptLanguageTag,
  }) {
    // Copy the lines as well as their word lists. The public ScriptLine
    // constructor accepts mutable word lists, so freezing only the outer list
    // would leave the derived indexes vulnerable to later modifications.
    final storedLines = List<ScriptLine>.unmodifiable(
      lines.map(
        (line) => ScriptLine(
          text: line.text,
          words: List<String>.unmodifiable(line.words),
          startWordIndex: line.startWordIndex,
          type: line.type,
          isCoHost: line.isCoHost,
        ),
      ),
    );

    final words = <String>[];
    final normalizedWords = <String>[];
    final wordLineIndices = <int>[];

    for (var lineIndex = 0; lineIndex < storedLines.length; lineIndex++) {
      final line = storedLines[lineIndex];

      assert(
        line.startWordIndex == words.length,
        'ScriptLine startWordIndex is inconsistent '
        'with document word ordering.',
      );

      for (final word in line.words) {
        words.add(word);
        normalizedWords.add(
          normalizeTeleprompterWord(
            word,
            languageTag: declaredTeleprompterScriptLanguageTag,
          ),
        );
        wordLineIndices.add(lineIndex);
      }
    }

    return TeleprompterDocumentContent._(
      sourceText: sourceText,
      declaredTeleprompterScriptLanguageTag:
          declaredTeleprompterScriptLanguageTag,
      lines: storedLines,
      words: List<String>.unmodifiable(words),
      normalizedWords: List<String>.unmodifiable(normalizedWords),
      wordLineIndices: List<int>.unmodifiable(wordLineIndices),
    );
  }

  // A valid, immutable placeholder while a document is not ready.
  factory TeleprompterDocumentContent.empty() {
    return TeleprompterDocumentContent(
      sourceText: '',
      lines: const [],
    );
  }

  int get wordCount => words.length;

  bool get hasContent => lines.isNotEmpty;

  String? wordAt(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= words.length) {
      return null;
    }
    return words[wordIndex];
  }

  String? normalizedWordAt(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= normalizedWords.length) {
      return null;
    }
    return normalizedWords[wordIndex];
  }

  int lineIndexForWord(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= _wordLineIndices.length) {
      return -1;
    }
    return _wordLineIndices[wordIndex];
  }

  ScriptLine? lineForWord(int wordIndex) {
    final lineIndex = lineIndexForWord(wordIndex);
    if (lineIndex < 0) {
      return null;
    }
    return lines[lineIndex];
  }
}
