import '../text/word_normalizer.dart';
import 'script_line.dart';

// ============================================================================
// TeleprompterDocument
// ============================================================================
//
// Purpose:
//   Represents the complete semantic form of a teleprompter script.
//
//   TeleprompterDocument is the authoritative source of both presentation
//   structure and spoken-word structure.
//
//   It owns:
//
//       • all display lines
//       • the globally ordered spoken words
//       • normalized forms of those words
//       • the relationship between words and their source lines
//
//   Stage directions and spacers remain in lines but contribute no words.
//
//   Consumers such as ScriptMatcher and TeleprompterView reference this
//   document directly rather than maintaining independent copies of its
//   structure.
//
// ============================================================================
class TeleprompterDocument {
  final String sourceText;

  final String? declaredTeleprompterScriptLanguageTag;

  final List<ScriptLine> lines;

  final List<String> words;

  final List<String> normalizedWords;

  final List<int> _wordLineIndices;

  // ==========================================================================
  // Constructor
  // ==========================================================================
  //
  // Purpose:
  //   Creates an immutable teleprompter document from parsed ScriptLine
  //   objects.
  //
  //   Global word lists and word-to-line relationships are derived here so
  //   they have one authoritative implementation.
  //
  // ==========================================================================
  factory TeleprompterDocument({
    required String sourceText,
    required List<ScriptLine> lines,
    String? declaredTeleprompterScriptLanguageTag,
  }) {
    final storedLines = List<ScriptLine>.unmodifiable(lines);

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

    return TeleprompterDocument._(
      sourceText: sourceText,
      lines: storedLines,
      words: List<String>.unmodifiable(words),
      normalizedWords: List<String>.unmodifiable(normalizedWords),
      wordLineIndices: List<int>.unmodifiable(wordLineIndices),
      declaredTeleprompterScriptLanguageTag:
          declaredTeleprompterScriptLanguageTag,
    );
  }

  // ==========================================================================
  // Internal constructor
  // ==========================================================================
  TeleprompterDocument._({
    required this.sourceText,
    required this.lines,
    required this.words,
    required this.normalizedWords,
    required this._wordLineIndices,
    required this.declaredTeleprompterScriptLanguageTag,
  });

  // ==========================================================================
  // wordCount
  // ==========================================================================
  //
  // Purpose:
  //   Returns the number of spoken words in the document.
  //
  //   Stage directions and spacers do not contribute to this count.
  //
  // ==========================================================================
  int get wordCount => words.length;

  // ==========================================================================
  // hasContent
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether the document contains anything that can be displayed.
  //
  // ==========================================================================
  bool get hasContent => lines.isNotEmpty;

  // ==========================================================================
  // wordAt
  // ==========================================================================
  //
  // Purpose:
  //   Returns the original display word at a global word index.
  //
  //   Returns null for an invalid index.
  //
  // ==========================================================================
  String? wordAt(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= words.length) {
      return null;
    }

    return words[wordIndex];
  }

  // ==========================================================================
  // normalizedWordAt
  // ==========================================================================
  //
  // Purpose:
  //   Returns the canonical matching representation of the word at a global
  //   word index.
  //
  //   Returns null for an invalid index.
  //
  // ==========================================================================
  String? normalizedWordAt(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= normalizedWords.length) {
      return null;
    }

    return normalizedWords[wordIndex];
  }

  // ==========================================================================
  // lineIndexForWord
  // ==========================================================================
  //
  // Purpose:
  //   Returns the index of the ScriptLine containing a global word index.
  //
  //   The lookup is O(1) because the relationship is derived and stored when
  //   the document is constructed.
  //
  //   Returns -1 for an invalid word index.
  //
  // ==========================================================================
  int lineIndexForWord(int wordIndex) {
    if (wordIndex < 0 || wordIndex >= _wordLineIndices.length) {
      return -1;
    }

    return _wordLineIndices[wordIndex];
  }

  // ==========================================================================
  // lineForWord
  // ==========================================================================
  //
  // Purpose:
  //   Returns the ScriptLine containing a global word index.
  //
  //   Returns null for an invalid word index.
  //
  // ==========================================================================
  ScriptLine? lineForWord(int wordIndex) {
    final lineIndex = lineIndexForWord(wordIndex);

    if (lineIndex < 0) {
      return null;
    }

    return lines[lineIndex];
  }
}
