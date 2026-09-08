import 'package:diacritic/diacritic.dart';

import 'match_result.dart';
import '../models/script_line.dart';

// ============================================================================
// ScriptMatcher
// ============================================================================
//
// Purpose:
//   Tracks the reader's current position within a teleprompter script by
//   matching speech-recognition results against the words in that script.
//
//   This is a pure-Dart implementation of the matching strategy used by the
//   original Smart Teleprompter web application.
//
//   It has no dependency on:
//
//     • Flutter widgets
//     • Android
//     • Vosk
//     • platform channels
//
//   This separation allows the matcher to be unit tested independently of
//   speech recognition and the teleprompter display.
//
// ============================================================================
class ScriptMatcher {
  // --------------------------------------------------------------------------
  // Configuration
  // --------------------------------------------------------------------------

  final int lookaheadWindow;
  final bool skipCoHostLines;

  // --------------------------------------------------------------------------
  // Parsed script data
  // --------------------------------------------------------------------------

  List<String> _words = [];
  List<String> _normalizedWords = [];

  List<List<String>> _lineWords = [];
  List<int> _lineStartIndices = [];

  List<bool> _lineIsCoHost = [];
  List<bool> _skippableWords = [];

  // --------------------------------------------------------------------------
  // Current tracking position
  // --------------------------------------------------------------------------

  int _currentWordIndex = -1;

  // ==========================================================================
  // ScriptMatcher
  // ==========================================================================
  //
  // Purpose:
  //   Creates a script matcher.
  //
  //   lookaheadWindow determines how many presenter words may be searched
  //   ahead of the current position when a same-line match cannot be found.
  //
  // ==========================================================================
  ScriptMatcher({this.lookaheadWindow = 10, this.skipCoHostLines = true});

  // ==========================================================================
  // currentWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Returns the global index of the word currently believed to have been
  //   reached by the speaker.
  //
  //   -1 means that tracking has not yet begun.
  //
  // ==========================================================================
  int get currentWordIndex => _currentWordIndex;

  // ==========================================================================
  // currentWord
  // ==========================================================================
  //
  // Purpose:
  //   Returns the original script word at the current tracking position.
  //
  // ==========================================================================
  String? get currentWord {
    if (_currentWordIndex < 0 || _currentWordIndex >= _words.length) {
      return null;
    }

    return _words[_currentWordIndex];
  }

  // ============================================================================
  // lines
  // ============================================================================
  //
  // Purpose:
  //   Provides the parsed script as logical lines while preserving the same
  //   global word numbering used by the matcher.
  //
  //   This allows the teleprompter display to reproduce line breaks without
  //   maintaining a second, independent copy of the script parser.
  //
  // ============================================================================
  List<ScriptLine> get lines {
    return List.generate(_lineWords.length, (lineIndex) {
      return ScriptLine(
        words: List.unmodifiable(_lineWords[lineIndex]),
        startWordIndex: _lineStartIndices[lineIndex],
        isCoHost: _lineIsCoHost[lineIndex],
      );
    }, growable: false);
  }

  // ==========================================================================
  // words
  // ==========================================================================
  //
  // Purpose:
  //   Provides a read-only view of the words in the currently loaded script.
  //
  // ==========================================================================
  List<String> get words => List.unmodifiable(_words);

  // ==========================================================================
  // loadScript
  // ==========================================================================
  //
  // Purpose:
  //   Parses a teleprompter script and prepares the structures required for
  //   speech matching.
  //
  //   Script lines are retained because the original algorithm gives
  //   preference to matching within the current line.
  //
  //   Lines beginning with:
  //
  //     >>
  //
  //   or:
  //
  //     @Name:
  //
  //   are identified as co-host lines and can be excluded from tracking.
  //
  // ==========================================================================
  void loadScript(String text) {
    final lines = text.split(RegExp(r'\r?\n'));

    _lineWords = lines
        .map(
          (line) => line
              .split(RegExp(r'\s+'))
              .where((word) => word.trim().isNotEmpty)
              .toList(),
        )
        .toList();

    final coHostPattern = RegExp(r'^\s*(>>|@[^\s:]{1,30}:)');

    _lineIsCoHost = lines.map(coHostPattern.hasMatch).toList();

    final flatWords = <String>[];
    final lineStarts = <int>[];
    final skippable = <bool>[];

    for (var lineIndex = 0; lineIndex < _lineWords.length; lineIndex++) {
      lineStarts.add(flatWords.length);

      for (final word in _lineWords[lineIndex]) {
        flatWords.add(word);

        skippable.add(_lineIsCoHost[lineIndex]);
      }
    }

    _words = flatWords;

    _normalizedWords = flatWords.map(_normalizeWord).toList();

    _lineStartIndices = lineStarts;
    _skippableWords = skippable;

    reset();
  }

  // ==========================================================================
  // reset
  // ==========================================================================
  //
  // Purpose:
  //   Resets speech tracking to the beginning of the script without changing
  //   the loaded script itself.
  //
  // ==========================================================================
  void reset() {
    _currentWordIndex = -1;
  }

  // ==========================================================================
  // setCurrentWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Manually changes the current script position.
  //
  //   This will later allow the user to tap a word in the teleprompter and
  //   continue voice tracking from that location.
  //
  // ==========================================================================
  void setCurrentWordIndex(int index) {
    if (index < -1 || index >= _words.length) {
      throw RangeError.index(index, _words, 'index');
    }

    _currentWordIndex = index;
  }

  // ==========================================================================
  // processTranscript
  // ==========================================================================
  //
  // Purpose:
  //   Processes text received from the speech-recognition engine and attempts
  //   to advance the current script position.
  //
  //   For interim recognition results only the latest recognised word is used.
  //   This mirrors the original Smart Teleprompter behaviour and prevents a
  //   cumulative interim transcript from repeatedly matching old words.
  //
  //   For final results, up to the last three recognised words may be used to
  //   establish a more reliable sequence match.
  //
  // ==========================================================================
  MatchResult processTranscript(String transcript, {required bool isFinal}) {
    final tokens = transcript
        .split(RegExp(r'\s+'))
        .map(_normalizeWord)
        .where((word) => word.isNotEmpty)
        .toList();

    if (tokens.isEmpty || _words.isEmpty) {
      return MatchResult.noMatch;
    }

    final tokensToUse = !isFinal && tokens.length > 1
        ? <String>[tokens.last]
        : tokens;

    final startIndex = (_currentWordIndex + 1).clamp(0, _words.length);

    if (startIndex >= _words.length) {
      return MatchResult.noMatch;
    }

    final currentLine = _getLineIndexForWord(_currentWordIndex);

    // First search only the first few words of the current line.
    var nextIndex = _findNextInLine(
      tokensToUse,
      startIndex,
      currentLine,
      headLimit: 6,
      maxSoftSkip: 2,
      allowSoft: true,
    );

    // Then search the remainder of the current line.
    if (nextIndex == -1) {
      nextIndex = _findNextInLine(
        tokensToUse,
        startIndex,
        currentLine,
        maxSoftSkip: 2,
        allowSoft: true,
      );
    }

    if (nextIndex != -1) {
      _currentWordIndex = nextIndex;

      return MatchResult(
        index: nextIndex,
        wordsUsed: tokensToUse.length >= 2 ? 2 : 1,
      );
    }

    // If the current line did not match, search forward across lines.
    final result = _tryAdvanceByTokens(
      tokensToUse,
      startIndex,
      maxWindow: lookaheadWindow,
      maxSoftSkip: 2,
    );

    if (result.matched) {
      _currentWordIndex = result.index;
    }

    return result;
  }

  // ==========================================================================
  // _normalizeWord
  // ==========================================================================
  //
  // Purpose:
  //   Converts script and recognition words into a common form suitable for
  //   matching.
  //
  //   The behaviour follows the original Smart Teleprompter:
  //
  //     • lower case
  //     • remove common diacritics
  //     • normalise Greek final sigma
  //     • remove punctuation
  //
  // ==========================================================================
  String _normalizeWord(String input) {
    if (input.isEmpty) return '';

    var value = removeDiacritics(input.toLowerCase());

    value = value.replaceAll('ς', 'σ');

    value = value.replaceAll(RegExp(r'[^a-zA-Zα-ω0-9]+'), '');

    return value.trim();
  }

  // ==========================================================================
  // _tokensEqual
  // ==========================================================================
  //
  // Purpose:
  //   Performs a strict comparison between two normalised words.
  //
  // ==========================================================================
  bool _tokensEqual(String target, String token) {
    return target.isNotEmpty && token.isNotEmpty && target == token;
  }

  // ==========================================================================
  // _tokensSoftMatch
  // ==========================================================================
  //
  // Purpose:
  //   Performs the deliberately conservative approximate single-word match
  //   used by the original Smart Teleprompter.
  //
  //   It accepts certain prefix and contained-word relationships, but only
  //   when the recognised word is long enough to make an accidental match
  //   relatively unlikely.
  //
  // ==========================================================================
  bool _tokensSoftMatch(String target, String token) {
    if (target.isEmpty || token.isEmpty) {
      return false;
    }

    if (target == token) {
      return true;
    }

    if (token.length >= 3 &&
        (target.startsWith(token) || token.startsWith(target))) {
      return true;
    }

    if (token.length >= 4 &&
        (target.contains(token) || token.contains(target))) {
      return true;
    }

    return false;
  }

  // ==========================================================================
  // _tryAdvanceByTokens
  // ==========================================================================
  //
  // Purpose:
  //   Searches ahead of the current position when matching within the current
  //   script line has failed.
  //
  //   Matching priority is:
  //
  //     1. Exact three-word sequence.
  //     2. Exact two-word sequence.
  //     3. Nearby exact single word.
  //     4. Nearby soft single-word match.
  //
  //   Co-host words do not consume the look-ahead window when co-host
  //   skipping is enabled.
  //
  // ==========================================================================
  MatchResult _tryAdvanceByTokens(
    List<String> tokens,
    int startIndex, {
    required int maxWindow,
    required int maxSoftSkip,
  }) {
    final candidates = tokens.where((token) => token.isNotEmpty).toList();

    final recentCandidates = candidates.length > 3
        ? candidates.sublist(candidates.length - 3)
        : candidates;

    if (recentCandidates.isEmpty) {
      return MatchResult.noMatch;
    }

    final searchIndices = <int>[];

    for (
      var i = startIndex;
      i < _normalizedWords.length &&
          searchIndices.length < maxWindow.clamp(1, _normalizedWords.length);
      i++
    ) {
      if (skipCoHostLines && _skippableWords[i]) {
        continue;
      }

      searchIndices.add(i);
    }

    // Exact 3-word and 2-word matching.
    final maximumSequenceLength = recentCandidates.length.clamp(0, 3);

    for (var n = maximumSequenceLength; n >= 2; n--) {
      final sequence = recentCandidates.sublist(recentCandidates.length - n);

      for (final i in searchIndices) {
        var matched = true;

        for (var k = 0; k < n; k++) {
          final targetIndex = i + k;

          if (targetIndex >= _normalizedWords.length) {
            matched = false;
            break;
          }

          if (skipCoHostLines && _skippableWords[targetIndex]) {
            matched = false;
            break;
          }

          if (!_tokensEqual(_normalizedWords[targetIndex], sequence[k])) {
            matched = false;
            break;
          }
        }

        if (matched) {
          return MatchResult(index: i + n - 1, wordsUsed: n);
        }
      }
    }

    // Single-word matching is allowed only very close to the current position.
    final softCount = (maxSoftSkip + 1).clamp(1, searchIndices.length);

    final softIndices = searchIndices.take(softCount);

    final finalToken = recentCandidates.last;

    for (final i in softIndices) {
      if (_tokensEqual(_normalizedWords[i], finalToken)) {
        return MatchResult(index: i, wordsUsed: 1);
      }
    }

    for (final i in softIndices) {
      if (_tokensSoftMatch(_normalizedWords[i], finalToken)) {
        return MatchResult(index: i, wordsUsed: 1);
      }
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _getLineIndexForWord
  // ==========================================================================
  //
  // Purpose:
  //   Converts a global word index into the logical script line containing
  //   that word.
  //
  // ==========================================================================
  int _getLineIndexForWord(int wordIndex) {
    if (wordIndex < 0) {
      return 0;
    }

    var lineIndex = 0;

    for (var i = 0; i < _lineStartIndices.length; i++) {
      if (_lineStartIndices[i] <= wordIndex) {
        lineIndex = i;
      } else {
        break;
      }
    }

    return lineIndex;
  }

  // ==========================================================================
  // _getLineBounds
  // ==========================================================================
  //
  // Purpose:
  //   Returns the inclusive first and last global word indices belonging to a
  //   logical script line.
  //
  // ==========================================================================
  ({int start, int end}) _getLineBounds(int lineIndex) {
    if (_lineStartIndices.isEmpty) {
      return (start: 0, end: -1);
    }

    final start = _lineStartIndices[lineIndex];

    final end =
        (lineIndex + 1 < _lineStartIndices.length
            ? _lineStartIndices[lineIndex + 1]
            : _words.length) -
        1;

    return (start: start, end: end);
  }

  // ==========================================================================
  // _findNextInLine
  // ==========================================================================
  //
  // Purpose:
  //   Attempts to match recognised speech within the speaker's current script
  //   line before allowing the matcher to search farther ahead.
  //
  //   This reduces accidental jumps when common words occur repeatedly later
  //   in the script.
  //
  // ==========================================================================
  int _findNextInLine(
    List<String> tokens,
    int startIndex,
    int lineIndex, {
    int? headLimit,
    int maxSoftSkip = 1,
    bool allowSoft = true,
  }) {
    if (lineIndex < 0 || lineIndex >= _lineWords.length) {
      return -1;
    }

    if (skipCoHostLines && _lineIsCoHost[lineIndex]) {
      return -1;
    }

    final bounds = _getLineBounds(lineIndex);

    final lineEnd = headLimit != null
        ? (bounds.start + headLimit - 1).clamp(bounds.start, bounds.end)
        : bounds.end;

    final localStart = startIndex > bounds.start ? startIndex : bounds.start;

    if (localStart > lineEnd) {
      return -1;
    }

    // Prefer an exact two-word sequence.
    if (tokens.length >= 2) {
      final sequence = tokens.sublist(tokens.length - 2);

      for (var i = localStart; i <= lineEnd - 1; i++) {
        final first = _normalizedWords[i];

        final second = _normalizedWords[i + 1];

        if (first == sequence[0] && second == sequence[1]) {
          return i + 1;
        }
      }
    }

    final token = tokens.last;

    final softLimit = (localStart + maxSoftSkip).clamp(localStart, lineEnd);

    // Exact single-word match.
    for (var i = localStart; i <= softLimit; i++) {
      if (_normalizedWords[i] == token) {
        return i;
      }
    }

    // Restricted approximate match.
    if (allowSoft) {
      for (var i = localStart; i <= softLimit; i++) {
        if (_tokensSoftMatch(_normalizedWords[i], token)) {
          return i;
        }
      }
    }

    return -1;
  }
}
