import '../models/teleprompter_document.dart';

// ============================================================================
// TeleprompterScriptHotwords
// ============================================================================
//
// Purpose:
//   Derives Sherpa contextual hotwords from technical initialisms that occur
//   in the loaded teleprompter script.
//
//   Each initialism is emitted in both compact and spoken-letter forms:
//
//       HDR
//       H D R
//
//   In addition, when a following context word is available, both forms are
//   emitted with that context:
//
//       HDR VIDEO
//       H D R VIDEO
//
//   Initialisms of two to six letters are discovered both as standalone words
//   and as components of compound words such as:
//
//       HDR-capable
//       HDR-to-SDR
//
//   For a compound word, the next alphabetic component in that same word is
//   preferred as context. Otherwise, the next teleprompter-script word is
//   used.
//
//   The generated hotword string uses Sherpa's "/" separator.
//
// ============================================================================
class TeleprompterScriptHotwords {
  static final RegExp _initialismComponentPattern = RegExp(
    r'(?:^|[^A-Z])([A-Z]{2,6})(?=$|[^A-Z])',
  );

  static final RegExp _alphabeticComponentPattern = RegExp(r'[A-Za-z]+');

  // ==========================================================================
  // buildInitialismHotwords
  // ==========================================================================
  //
  // Purpose:
  //   Builds a deduplicated Sherpa hotword string containing compact and
  //   spaced-letter aliases for every alphabetic initialism found in the
  //   teleprompter script, together with one-word contextual variants.
  //
  //   Examples:
  //
  //       HDR video
  //           HDR/H D R/HDR VIDEO/H D R VIDEO
  //
  //       HDR-capable display
  //           HDR/H D R/HDR CAPABLE/H D R CAPABLE
  //
  //       HDR-to-SDR footage
  //           HDR/H D R/HDR TO/H D R TO/
  //           SDR/S D R/SDR FOOTAGE/S D R FOOTAGE
  //
  //   Isolated initialism forms are deduplicated across the script. Contextual
  //   forms are also deduplicated, but repeated occurrences may contribute
  //   different context phrases.
  //
  //   Only the original teleprompter-script text is inspected. Ordinary words
  //   that merely normalize to uppercase elsewhere are not considered.
  //
  // ==========================================================================
  String buildInitialismHotwords(
    TeleprompterDocument teleprompterScriptDocument,
  ) {
    final hotwords = <String>{};

    for (
      var wordIndex = 0;
      wordIndex < teleprompterScriptDocument.wordCount;
      wordIndex++
    ) {
      final teleprompterScriptWord = teleprompterScriptDocument.wordAt(
        wordIndex,
      );

      if (teleprompterScriptWord == null || teleprompterScriptWord.isEmpty) {
        continue;
      }

      for (final match in _initialismComponentPattern.allMatches(
        teleprompterScriptWord,
      )) {
        final initialism = match.group(1);

        if (initialism == null || initialism.length < 2) {
          continue;
        }

        final spokenInitialism = initialism.split('').join(' ');

        hotwords.add(initialism);
        hotwords.add(spokenInitialism);

        final contextWord = _contextWordForInitialism(
          teleprompterScriptDocument: teleprompterScriptDocument,
          wordIndex: wordIndex,
          teleprompterScriptWord: teleprompterScriptWord,
          initialismMatch: match,
        );

        if (contextWord == null) {
          continue;
        }

        hotwords.add('$initialism $contextWord');
        hotwords.add('$spokenInitialism $contextWord');
      }
    }

    return hotwords.join('/');
  }

  // ==========================================================================
  // _contextWordForInitialism
  // ==========================================================================
  //
  // Purpose:
  //   Returns the single alphabetic word immediately following an initialism.
  //
  //   Preference order:
  //     1. The next alphabetic component in the same compound script word.
  //     2. The next alphabetic teleprompter-script word.
  //
  // ==========================================================================
  String? _contextWordForInitialism({
    required TeleprompterDocument teleprompterScriptDocument,
    required int wordIndex,
    required String teleprompterScriptWord,
    required RegExpMatch initialismMatch,
  }) {
    final suffix = teleprompterScriptWord.substring(initialismMatch.end);
    final compoundContextMatch = _alphabeticComponentPattern.firstMatch(suffix);

    if (compoundContextMatch != null) {
      return compoundContextMatch.group(0)!.toUpperCase();
    }

    for (
      var nextWordIndex = wordIndex + 1;
      nextWordIndex < teleprompterScriptDocument.wordCount;
      nextWordIndex++
    ) {
      final nextTeleprompterScriptWord = teleprompterScriptDocument.wordAt(
        nextWordIndex,
      );

      if (nextTeleprompterScriptWord == null ||
          nextTeleprompterScriptWord.isEmpty) {
        continue;
      }

      final nextWordMatch = _alphabeticComponentPattern.firstMatch(
        nextTeleprompterScriptWord,
      );

      if (nextWordMatch != null) {
        return nextWordMatch.group(0)!.toUpperCase();
      }
    }

    return null;
  }
}
