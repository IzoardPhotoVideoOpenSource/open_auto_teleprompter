import '../models/teleprompter_document.dart';
import '../text/word_normalizer.dart';
import 'match_result.dart';

// ============================================================================
// ScriptMatcher
// ============================================================================
//
// Purpose:
//   Tracks the speaker's current position within a TeleprompterDocument.
//
//   ScriptMatcher owns only matching behaviour and matching state.
//
//   Document structure, words, normalized words and word-to-line relationships
//   belong exclusively to TeleprompterDocument.
//
//   Multi-word recognition evidence is preferred over single-word evidence.
//   This allows the matcher to recover when speech recognition begins late,
//   words are omitted, or the presenter temporarily moves off script.
//
// ============================================================================
class ScriptMatcher {
  final TeleprompterDocument document;

  final int lookaheadWindow;

  final bool skipCoHostLines;

  int _currentWordIndex = 0;

  // ==========================================================================
  // Constructor
  // ==========================================================================
  //
  // Purpose:
  //   Creates a matcher for one TeleprompterDocument.
  //
  // ==========================================================================
  ScriptMatcher({
    required this.document,
    this.lookaheadWindow = 10,
    this.skipCoHostLines = true,
  }) {
    reset();
  }

  // ==========================================================================
  // currentWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Returns the global word index currently tracked by the matcher.
  //
  // ==========================================================================
  int get currentWordIndex => _currentWordIndex;

  // ==========================================================================
  // currentWord
  // ==========================================================================
  //
  // Purpose:
  //   Returns the original document word at the current matching position.
  //
  // ==========================================================================
  String? get currentWord => document.wordAt(_currentWordIndex);

  // ==========================================================================
  // reset
  // ==========================================================================
  //
  // Purpose:
  //   Resets matching to the first word that can participate in matching.
  //
  // ==========================================================================
  void reset() {
    _currentWordIndex = _firstMatchableWordIndex();
  }

  // ==========================================================================
  // setCurrentWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Explicitly changes the current matching position.
  //
  // ==========================================================================
  void setCurrentWordIndex(int index) {
    if (document.wordCount == 0) {
      _currentWordIndex = 0;

      return;
    }

    var targetIndex = index.clamp(0, document.wordCount - 1).toInt();

    if (!_isMatchableWordIndex(targetIndex)) {
      final nextIndex = _nextMatchableWordIndex(targetIndex);

      if (nextIndex >= 0) {
        targetIndex = nextIndex;
      }
    }

    _currentWordIndex = targetIndex;
  }

  // ==========================================================================
  // processTranscript
  // ==========================================================================
  //
  // Purpose:
  //   Matches recognition output against the document and updates the current
  //   word position when sufficient evidence is found.
  //
  //   Interim recognition:
  //
  //       • latest three-word sequence
  //       • latest two-word sequence
  //       • latest single word
  //
  //   This allows an interim result to recover confidently even when the
  //   recognizer begins producing text some distance after the current script
  //   position.
  //
  //   Final recognition:
  //
  //       • all three-word sequences, newest first
  //       • all two-word sequences, newest first
  //       • latest single word
  //
  //   Searching the complete final transcript makes strong recognition
  //   evidence available for recovery instead of considering only its final
  //   few words.
  //
  // ==========================================================================
  MatchResult processTranscript(String transcript, {required bool isFinal}) {
    if (document.wordCount == 0) {
      return MatchResult.noMatch;
    }

    final transcriptWords = normalizeTranscriptWords(transcript);

    if (transcriptWords.isEmpty) {
      return MatchResult.noMatch;
    }

    if (!isFinal) {
      final sequenceResult = _matchLatestSequences(transcriptWords);

      if (sequenceResult.matched) {
        return sequenceResult;
      }

      return _matchSingleWord(transcriptWords.last);
    }

    final sequenceResult = _matchAllSequences(transcriptWords);

    if (sequenceResult.matched) {
      return sequenceResult;
    }

    return _matchSingleWord(transcriptWords.last);
  }

  // ==========================================================================
  // _matchLatestSequences
  // ==========================================================================
  //
  // Purpose:
  //   Attempts to match the strongest recent evidence from an interim
  //   transcript.
  //
  //   Three-word evidence is preferred to two-word evidence.
  //
  // ==========================================================================
  MatchResult _matchLatestSequences(List<String> transcriptWords) {
    for (final sequenceLength in const <int>[3, 2]) {
      if (transcriptWords.length < sequenceLength) {
        continue;
      }

      final sequence = transcriptWords.sublist(
        transcriptWords.length - sequenceLength,
      );

      final result = _matchSequence(sequence);

      if (result.matched) {
        return result;
      }
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _matchAllSequences
  // ==========================================================================
  //
  // Purpose:
  //   Searches a final transcript for useful multi-word matching evidence.
  //
  //   All three-word sequences are considered first, from newest to oldest.
  //   If none matches, all two-word sequences are considered in the same
  //   order.
  //
  //   The normal document lookahead limit still applies, preventing arbitrary
  //   jumps through the script.
  //
  // ==========================================================================
  MatchResult _matchAllSequences(List<String> transcriptWords) {
    for (final sequenceLength in const <int>[3, 2]) {
      if (transcriptWords.length < sequenceLength) {
        continue;
      }

      for (
        var start = transcriptWords.length - sequenceLength;
        start >= 0;
        start--
      ) {
        final sequence = transcriptWords.sublist(start, start + sequenceLength);

        final result = _matchSequence(sequence);

        if (result.matched) {
          return result;
        }
      }
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _matchSequence
  // ==========================================================================
  //
  // Purpose:
  //   Attempts to match one normalized multi-word sequence.
  //
  //   The current logical line is preferred before the bounded lookahead
  //   search. This reduces accidental jumps when wording is repeated.
  //
  // ==========================================================================
  MatchResult _matchSequence(List<String> sequence) {
    var index = _findSequenceInCurrentLine(sequence);

    if (index >= 0) {
      return _acceptSequenceMatch(index, sequence.length);
    }

    index = _findSequenceAhead(sequence);

    if (index >= 0) {
      return _acceptSequenceMatch(index, sequence.length);
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _findSequenceInCurrentLine
  // ==========================================================================
  //
  // Purpose:
  //   Searches for a word sequence between the current position and the end
  //   of the current spoken line.
  //
  // ==========================================================================
  int _findSequenceInCurrentLine(List<String> sequence) {
    final line = document.lineForWord(_currentWordIndex);

    if (line == null || line.words.isEmpty) {
      return -1;
    }

    if (skipCoHostLines && line.isCoHost) {
      return -1;
    }

    var firstIndex = _currentWordIndex;

    if (firstIndex < line.startWordIndex) {
      firstIndex = line.startWordIndex;
    }

    final lastPossibleStart =
        line.startWordIndex + line.words.length - sequence.length;

    for (var index = firstIndex; index <= lastPossibleStart; index++) {
      if (_sequenceMatchesAt(index, sequence)) {
        return index;
      }
    }

    return -1;
  }

  // ==========================================================================
  // _findSequenceAhead
  // ==========================================================================
  //
  // Purpose:
  //   Searches ahead through a bounded number of matchable document words.
  //
  //   Skipped co-host words do not consume the lookahead allowance.
  //
  // ==========================================================================
  int _findSequenceAhead(List<String> sequence) {
    final candidateIndices = _candidateWordIndices(lookaheadWindow + 1);

    for (final index in candidateIndices) {
      if (_sequenceMatchesAt(index, sequence)) {
        return index;
      }
    }

    return -1;
  }

  // ==========================================================================
  // _matchSingleWord
  // ==========================================================================
  //
  // Purpose:
  //   Performs conservative single-word matching near the current position.
  //
  //   Single words are weaker evidence than multi-word sequences, so their
  //   search range remains deliberately small.
  //
  // ==========================================================================
  MatchResult _matchSingleWord(String word) {
    const singleWordLookahead = 3;

    final candidates = _candidateWordIndices(singleWordLookahead + 1);

    for (final index in candidates) {
      if (document.normalizedWordAt(index) == word) {
        _currentWordIndex = index;

        return MatchResult(index: index, wordsUsed: 1);
      }
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _acceptSequenceMatch
  // ==========================================================================
  //
  // Purpose:
  //   Applies a successful multi-word match and advances the tracked position
  //   to the final word in the matched sequence.
  //
  // ==========================================================================
  MatchResult _acceptSequenceMatch(int sequenceStart, int wordsUsed) {
    final matchedIndex = sequenceStart + wordsUsed - 1;

    _currentWordIndex = matchedIndex;

    return MatchResult(index: matchedIndex, wordsUsed: wordsUsed);
  }

  // ==========================================================================
  // _sequenceMatchesAt
  // ==========================================================================
  //
  // Purpose:
  //   Tests whether a normalized transcript sequence exactly matches the
  //   document beginning at a specified global word index.
  //
  // ==========================================================================
  bool _sequenceMatchesAt(int startIndex, List<String> sequence) {
    if (startIndex < 0 || startIndex + sequence.length > document.wordCount) {
      return false;
    }

    for (var offset = 0; offset < sequence.length; offset++) {
      final index = startIndex + offset;

      if (!_isMatchableWordIndex(index)) {
        return false;
      }

      if (document.normalizedWordAt(index) != sequence[offset]) {
        return false;
      }
    }

    return true;
  }

  // ==========================================================================
  // _candidateWordIndices
  // ==========================================================================
  //
  // Purpose:
  //   Returns a bounded sequence of matchable global word indices beginning
  //   at the current position.
  //
  // ==========================================================================
  List<int> _candidateWordIndices(int maximumCount) {
    final result = <int>[];

    if (document.wordCount == 0 || maximumCount <= 0) {
      return result;
    }

    var index = _currentWordIndex;

    if (index < 0) {
      index = 0;
    }

    while (index < document.wordCount && result.length < maximumCount) {
      if (_isMatchableWordIndex(index)) {
        result.add(index);
      }

      index++;
    }

    return result;
  }

  // ==========================================================================
  // _isMatchableWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Applies matcher policy to determine whether a document word may
  //   participate in recognition matching.
  //
  // ==========================================================================
  bool _isMatchableWordIndex(int index) {
    final normalizedWord = document.normalizedWordAt(index);

    if (normalizedWord == null || normalizedWord.isEmpty) {
      return false;
    }

    final line = document.lineForWord(index);

    if (line == null) {
      return false;
    }

    if (skipCoHostLines && line.isCoHost) {
      return false;
    }

    return true;
  }

  // ==========================================================================
  // _firstMatchableWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Finds the first document word allowed by the current matching policy.
  //
  // ==========================================================================
  int _firstMatchableWordIndex() {
    for (var index = 0; index < document.wordCount; index++) {
      if (_isMatchableWordIndex(index)) {
        return index;
      }
    }

    return 0;
  }

  // ==========================================================================
  // _nextMatchableWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Finds the first matchable document word at or after a supplied index.
  //
  // ==========================================================================
  int _nextMatchableWordIndex(int startIndex) {
    for (var index = startIndex; index < document.wordCount; index++) {
      if (_isMatchableWordIndex(index)) {
        return index;
      }
    }

    return -1;
  }
}
