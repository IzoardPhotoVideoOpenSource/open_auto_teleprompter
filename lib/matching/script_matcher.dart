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

  // A wider search is permitted only after a sustained absence of progress.
  // These defaults are deliberately conservative and are separately testable.
  final Duration recoveryDelay;
  final int recoveryLookaheadWindow;
  final Duration Function()? _recoveryElapsedOverride;
  final Stopwatch _recoveryClock = Stopwatch()..start();
  Duration? _lastAdvanceAt;

  Duration get _recoveryElapsed =>
      _recoveryElapsedOverride?.call() ?? _recoveryClock.elapsed;

  late final List<_TeleprompterScriptRecognitionAlias>
  _teleprompterScriptRecognitionAliases;

  int _currentWordIndex = 0;

  // Per-result upper bound, used only when a silent non-spoken boundary must
  // not be crossed by a delayed recognizer hypothesis.
  int? _maximumWordIndexForResult;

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
    this.recoveryDelay = const Duration(milliseconds: 1500),
    this.recoveryLookaheadWindow = 80,
    Duration Function()? recoveryElapsedTime,
  }) : _recoveryElapsedOverride = recoveryElapsedTime {
    _teleprompterScriptRecognitionAliases =
        _collectTeleprompterScriptRecognitionAliases();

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
    _lastAdvanceAt = null;
  }

  // ==========================================================================
  // setCurrentWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Moves the matcher's current position to an explicit spoken-word index.
  //
  //   This is used by teleprompter transport controls when the session is
  //   paused. Existing transcript matching behaviour is otherwise unchanged.
  //
  // ==========================================================================
  void setCurrentWordIndex(int wordIndex) {
    if (document.wordCount == 0) {
      _currentWordIndex = 0;
      _lastAdvanceAt = null;

      return;
    }

    _currentWordIndex = wordIndex.clamp(0, document.wordCount - 1).toInt();
    _lastAdvanceAt = null;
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
  MatchResult processTranscript(
    String transcript, {
    required bool isFinal,
    int? maximumWordIndex,
  }) {
    final previousWordIndex = _currentWordIndex;
    _maximumWordIndexForResult = maximumWordIndex;
    try {
      final result = _processTranscriptInternal(transcript, isFinal: isFinal);

      // Merely re-confirming the same position is not forward progress.
      if (_currentWordIndex > previousWordIndex) {
        _lastAdvanceAt = _recoveryElapsed;
      }

      return result;
    } finally {
      _maximumWordIndexForResult = null;
    }
  }

  MatchResult _processTranscriptInternal(
    String transcript, {
    required bool isFinal,
  }) {
    if (document.wordCount == 0) {
      return MatchResult.noMatch;
    }

    final normalizedTranscriptWords = normalizeTranscriptWords(
      transcript,
      languageTag: document.declaredTeleprompterScriptLanguageTag,
    );

    final recognitionNormalization =
        _collapseTeleprompterScriptRecognitionAliases(
          normalizedTranscriptWords,
        );

    final transcriptWords = recognitionNormalization.words;

    if (transcriptWords.isEmpty) {
      return MatchResult.noMatch;
    }

    // Anchor the timer at the first usable hypothesis, not at UI creation.
    final now = _recoveryElapsed;
    _lastAdvanceAt ??= now;
    final isStalled = now - _lastAdvanceAt! >= recoveryDelay;

    if (isStalled) {
      final recovered = _matchExtendedRecovery(transcriptWords);
      if (recovered.matched) {
        return recovered;
      }
    }

    if (!isFinal) {
      final sequenceResult = _matchLatestSequences(transcriptWords);

      if (sequenceResult.matched) {
        return sequenceResult;
      }

      final aliasResult = _matchRecognitionAliasWords(
        recognitionNormalization.aliasWords,
      );

      if (aliasResult.matched) {
        return aliasResult;
      }

      return _matchSingleWord(transcriptWords.last);
    }

    // During a stall, do not let a stale phrase near the beginning of a
    // long final hypothesis displace evidence from its most recent words.
    final sequenceResult = isStalled
        ? _matchLatestSequences(transcriptWords)
        : _matchAllSequences(transcriptWords);

    if (sequenceResult.matched) {
      return sequenceResult;
    }

    final aliasResult = _matchRecognitionAliasWords(
      recognitionNormalization.aliasWords,
    );

    if (aliasResult.matched) {
      return aliasResult;
    }

    return _matchSingleWord(transcriptWords.last);
  }

  // ==========================================================================
  // _matchExtendedRecovery
  // ==========================================================================
  //
  // A stalled matcher may have fallen beyond normal lookahead. Look for an
  // exact, contiguous four-word phrase in the recent tail of the transcript
  // (not necessarily its final words), within a bounded forward region.
  // When none matches, accept a unique recent three-word phrase only if it
  // contains at least one substantial (five-character) word.
  //
  // This avoids trusting isolated misrecognised acronyms. Any recovery phrase
  // must appear only once in the search region; repeated phrases are ambiguous
  // and must not trigger a distant jump.
  //
  // Skipped co-host words remain unmatchable, as with normal matching.
  // ==========================================================================
  MatchResult _matchExtendedRecovery(List<String> transcriptWords) {
    if (transcriptWords.length < 3 ||
        recoveryLookaheadWindow <= lookaheadWindow) {
      return MatchResult.noMatch;
    }

    // A phrase can begin just behind the confirmed word while its newer
    // words are still being recognised. Include that overlap when checking
    // uniqueness; otherwise a repeated phrase later in the script can look
    // unique and cause an incorrect distant jump.
    const longestRecoveryPhrase = 4;
    final firstOverlappingIndex =
        (_currentWordIndex - (longestRecoveryPhrase - 1))
            .clamp(0, document.wordCount)
            .toInt();
    final candidates = <int>[
      for (
        var index = firstOverlappingIndex;
        index < _currentWordIndex;
        index++
      )
        if (_isMatchableWordIndex(index)) index,
      ..._candidateWordIndices(recoveryLookaheadWindow + 1),
    ];

    // Try the stronger four-word evidence first. If it is unavailable, a
    // unique three-word phrase containing a substantial word can also
    // establish position. Restrict three-word evidence to the most recent
    // transcript tail to avoid catching up using stale final hypotheses.
    for (final phraseLength in const <int>[4, 3]) {
      if (transcriptWords.length < phraseLength) {
        continue;
      }

      final recentWordCount = phraseLength == 4 ? 12 : 6;
      final earliestStart = (transcriptWords.length - recentWordCount).clamp(
        0,
        transcriptWords.length,
      );

      for (
        var start = transcriptWords.length - phraseLength;
        start >= earliestStart;
        start--
      ) {
        final phrase = transcriptWords.sublist(start, start + phraseLength);

        if (phraseLength == 3 && !phrase.any((word) => word.length >= 5)) {
          continue;
        }

        int? uniqueStart;
        var ambiguous = false;

        for (final index in candidates) {
          if (!_sequenceMatchesAt(index, phrase)) {
            continue;
          }

          // Nearby occurrences also make a distant match ambiguous.
          if (uniqueStart != null) {
            ambiguous = true;
            break;
          }

          uniqueStart = index;
        }

        if (uniqueStart != null &&
            !ambiguous &&
            uniqueStart > _currentWordIndex + lookaheadWindow) {
          return _acceptSequenceMatch(uniqueStart, phraseLength);
        }
      }
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _collectTeleprompterScriptRecognitionAliases
  // ==========================================================================
  //
  // Purpose:
  //   Builds alternative recognition sequences for technical teleprompter
  //   script words that contain an initialism.
  //
  //   Examples:
  //
  //       HDR
  //           H D R
  //
  //       HDR-capable
  //           H D R CAPABLE
  //
  //       HDR-to-SDR
  //           H D R TO S D R
  //
  //   Each recognition sequence maps back to the normalized form of the
  //   original single teleprompter-script word. This preserves document word
  //   indexing while allowing speech recognition to represent spoken
  //   initialisms as separate letter tokens.
  //
  // ==========================================================================
  List<_TeleprompterScriptRecognitionAlias>
  _collectTeleprompterScriptRecognitionAliases() {
    final result = <_TeleprompterScriptRecognitionAlias>[];

    for (var index = 0; index < document.wordCount; index++) {
      if (!_isMatchableWordIndex(index)) {
        continue;
      }

      final originalWord = document.wordAt(index);
      final normalizedWord = document.normalizedWordAt(index);

      if (originalWord == null ||
          normalizedWord == null ||
          normalizedWord.isEmpty) {
        continue;
      }

      final components = RegExp(r'[A-Za-z]+')
          .allMatches(originalWord)
          .map((match) => match.group(0)!)
          .toList();

      if (components.isEmpty) {
        continue;
      }

      final recognitionWords = <String>[];
      var containsInitialism = false;

      for (final component in components) {
        if (_isTeleprompterScriptInitialismComponent(component)) {
          containsInitialism = true;

          recognitionWords.addAll(component.toLowerCase().split(''));

          continue;
        }

        recognitionWords.addAll(
          normalizeTranscriptWords(
            component,
            languageTag: document.declaredTeleprompterScriptLanguageTag,
          ),
        );
      }

      if (!containsInitialism || recognitionWords.length < 2) {
        continue;
      }

      result.add(
        _TeleprompterScriptRecognitionAlias(
          recognitionWords: recognitionWords,
          normalizedTeleprompterScriptWord: normalizedWord,
        ),
      );
    }

    result.sort(
      (left, right) =>
          right.recognitionWords.length.compareTo(left.recognitionWords.length),
    );

    return result;
  }

  // ==========================================================================
  // _isTeleprompterScriptInitialismComponent
  // ==========================================================================
  //
  // Purpose:
  //   Identifies short all-capitals alphabetic components that are likely to
  //   be spoken as individual letters.
  //
  //   The rule deliberately applies only to components found inside the
  //   loaded teleprompter script. Ordinary recognition output is never joined
  //   merely because it happens to contain consecutive single letters.
  //
  // ==========================================================================
  bool _isTeleprompterScriptInitialismComponent(String component) {
    if (component.length < 2 || component.length > 6) {
      return false;
    }

    if (!RegExp(r'^[A-Z]+$').hasMatch(component)) {
      return false;
    }

    return true;
  }

  // ==========================================================================
  // _collapseTeleprompterScriptRecognitionAliases
  // ==========================================================================
  //
  // Purpose:
  //   Replaces recognition sequences derived from technical script words with
  //   the normalized form of the corresponding single script word.
  //
  //   For example, when the script contains "HDR-capable":
  //
  //       recognized:   an h d r capable display
  //       matcher sees: an hdrcapable display
  //
  //   The exact replacement token comes from TeleprompterDocument rather than
  //   being reconstructed here, so this method remains consistent with the
  //   document's own word-normalization rules.
  //
  // ==========================================================================
  _TeleprompterScriptRecognitionNormalization
  _collapseTeleprompterScriptRecognitionAliases(List<String> transcriptWords) {
    if (_teleprompterScriptRecognitionAliases.isEmpty ||
        transcriptWords.length < 2) {
      return _TeleprompterScriptRecognitionNormalization(
        words: transcriptWords,
        aliasWords: const <String>[],
      );
    }

    final result = <String>[];
    final aliasWords = <String>[];

    var index = 0;

    while (index < transcriptWords.length) {
      _TeleprompterScriptRecognitionAlias? matchedAlias;

      for (final alias in _teleprompterScriptRecognitionAliases) {
        if (index + alias.recognitionWords.length > transcriptWords.length) {
          continue;
        }

        var matches = true;

        for (var offset = 0; offset < alias.recognitionWords.length; offset++) {
          if (transcriptWords[index + offset] !=
              alias.recognitionWords[offset]) {
            matches = false;
            break;
          }
        }

        if (matches) {
          matchedAlias = alias;
          break;
        }
      }

      if (matchedAlias != null) {
        result.add(matchedAlias.normalizedTeleprompterScriptWord);
        aliasWords.add(matchedAlias.normalizedTeleprompterScriptWord);
        index += matchedAlias.recognitionWords.length;
        continue;
      }

      result.add(transcriptWords[index]);
      index++;
    }

    return _TeleprompterScriptRecognitionNormalization(
      words: result,
      aliasWords: aliasWords,
    );
  }

  // ==========================================================================
  // _matchRecognitionAliasWords
  // ==========================================================================
  //
  // Purpose:
  //   Treats a successfully collapsed recognition alias as stronger evidence
  //   than an ordinary single recognized word.
  //
  //   This matters when the recognizer has already started a poor hypothesis
  //   for the following word. For example:
  //
  //       H D R VI
  //
  //   may normalize to:
  //
  //       hdr vi
  //
  //   The normal latest two-word match fails because "vi" is wrong. The
  //   script-derived "hdr" alias is nevertheless reliable evidence of the
  //   speaker's position and may advance the matcher on its own.
  //
  //   Alias matching remains bounded by lookaheadWindow, preserving the
  //   matcher's existing protection against arbitrary forward jumps.
  //
  // ==========================================================================
  MatchResult _matchRecognitionAliasWords(List<String> aliasWords) {
    if (aliasWords.isEmpty) {
      return MatchResult.noMatch;
    }

    final candidates = _candidateWordIndices(lookaheadWindow + 1);

    for (final aliasWord in aliasWords.reversed) {
      for (final index in candidates) {
        if (document.normalizedWordAt(index) == aliasWord) {
          _currentWordIndex = index;

          return MatchResult(index: index, wordsUsed: 1);
        }
      }
    }

    return MatchResult.noMatch;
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
  //   A sequence that overlaps the current word is preferred. This is important
  //   for growing interim recognition results: the first word of a newly
  //   reported two- or three-word sequence may already be just behind the
  //   current matcher position.
  //
  //   If no overlapping sequence matches, the normal bounded lookahead search
  //   is used. This prevents a repeated phrase later in a long paragraph from
  //   causing an arbitrarily large forward jump.
  //
  // ==========================================================================
  MatchResult _matchSequence(List<String> sequence) {
    var index = _findSequenceOverlappingCurrentPosition(sequence);

    if (index >= 0) {
      return _acceptSequenceMatch(index, sequence.length);
    }

    index = _findSequenceAhead(sequence);

    if (index >= 0) {
      // A short exact phrase farther ahead can be a false match when the
      // recognizer changes a nearby plural into a singular (or vice versa).
      // Prefer the nearby near-match rather than skipping intervening speech.
      if (sequence.length == 2 && index > _currentWordIndex + 3) {
        final nearbyStart = _findNearbyInflectionVariant(sequence);
        if (nearbyStart >= 0) {
          return _acceptSequenceMatch(nearbyStart, sequence.length);
        }
      }

      return _acceptSequenceMatch(index, sequence.length);
    }

    return MatchResult.noMatch;
  }

  // ==========================================================================
  // _findNearbyInflectionVariant
  // ==========================================================================
  //
  // A two-word recognition phrase may differ from nearby script text only in
  // singular/plural form. This is weaker evidence than an exact phrase, so
  // use it ONLY to avoid a distant jump when an exact match was found later.
  // Never use it as general fuzzy matching or extended recovery.
  // ==========================================================================
  int _findNearbyInflectionVariant(List<String> sequence) {
    if (sequence.length != 2) return -1;

    final firstStart = (_currentWordIndex - 1)
        .clamp(0, document.wordCount)
        .toInt();
    final lastStart = (_currentWordIndex + 3)
        .clamp(0, document.wordCount - sequence.length)
        .toInt();

    for (var start = firstStart; start <= lastStart; start++) {
      var exactWords = 0;
      var inflectedWords = 0;

      for (var offset = 0; offset < sequence.length; offset++) {
        final wordIndex = start + offset;
        if (!_isMatchableWordIndex(wordIndex)) break;

        final expected = document.normalizedWordAt(wordIndex);
        final recognized = sequence[offset];
        if (expected == recognized) {
          exactWords++;
        } else if (expected != null &&
            _differsOnlyByPluralS(expected, recognized)) {
          inflectedWords++;
        } else {
          break;
        }
      }

      if (exactWords == 1 && inflectedWords == 1) {
        return start;
      }
    }

    return -1;
  }

  bool _differsOnlyByPluralS(String first, String second) {
    if (first.length < 5 || second.length < 5) return false;
    return first == '${second}s' || second == '${first}s';
  }

  // ==========================================================================
  // _findSequenceOverlappingCurrentPosition
  // ==========================================================================
  //
  // Purpose:
  //   Searches for a multi-word sequence whose range includes the current
  //   matcher position.
  //
  //   Recognition hypotheses grow over time. For example, after matching
  //   "range of", the next three-word hypothesis may be
  //   "range of brightness". Its first word is now behind the current position,
  //   but the phrase is still the natural continuation of the same speech.
  //
  //   Candidate starts are checked from newest to oldest so, where repeated
  //   words make more than one overlapping match possible, forward progress is
  //   preferred over merely re-confirming the current position.
  //
  // ==========================================================================
  int _findSequenceOverlappingCurrentPosition(List<String> sequence) {
    if (sequence.isEmpty || document.wordCount == 0) {
      return -1;
    }

    var earliestStart = _currentWordIndex - sequence.length + 1;

    if (earliestStart < 0) {
      earliestStart = 0;
    }

    var latestStart = _currentWordIndex;

    final lastPossibleDocumentStart = document.wordCount - sequence.length;

    if (latestStart > lastPossibleDocumentStart) {
      latestStart = lastPossibleDocumentStart;
    }

    for (var index = latestStart; index >= earliestStart; index--) {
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
    if (_maximumWordIndexForResult != null &&
        index > _maximumWordIndexForResult!) {
      return false;
    }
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
}

// ============================================================================
// _TeleprompterScriptRecognitionNormalization
// ============================================================================
//
// Purpose:
//   Holds the normalized transcript presented to ScriptMatcher together with
//   the subset of words that were produced by script-derived recognition
//   aliases.
//
// ============================================================================
class _TeleprompterScriptRecognitionNormalization {
  final List<String> words;

  final List<String> aliasWords;

  const _TeleprompterScriptRecognitionNormalization({
    required this.words,
    required this.aliasWords,
  });
}

// ============================================================================
// _TeleprompterScriptRecognitionAlias
// ============================================================================
//
// Purpose:
//   Associates one speech-recognition word sequence with the normalized form
//   of the single teleprompter-script word that sequence represents.
//
// ============================================================================
class _TeleprompterScriptRecognitionAlias {
  final List<String> recognitionWords;

  final String normalizedTeleprompterScriptWord;

  const _TeleprompterScriptRecognitionAlias({
    required this.recognitionWords,
    required this.normalizedTeleprompterScriptWord,
  });
}
