// Diagnostic-only fallback policy. This never updates ScriptMatcher or scrolling.
class TeleprompterSpeechGapEstimate {
  final int confirmedWordIndex;
  final int estimatedWordIndex;
  final int speechDuringGapMs;
  final double estimatedWords;
  final bool proposalAuthorized;
  final String reason;

  const TeleprompterSpeechGapEstimate({
    required this.confirmedWordIndex,
    required this.estimatedWordIndex,
    required this.speechDuringGapMs,
    required this.estimatedWords,
    required this.proposalAuthorized,
    required this.reason,
  });
}

class TeleprompterSpeechGapEstimator {
  TeleprompterSpeechGapEstimator({
    this.minimumGapSpeechMs = 1000,
    this.maximumEstimatedWords = 12,
  });

  final int minimumGapSpeechMs;
  final int maximumEstimatedWords;

  int _confirmedWordIndex = 0;
  int _speechBaselineMs = 0;
  int _currentSustainedMs = 0;
  int? _speechRunId;
  bool _speechDetected = false;
  bool _gapActive = false;
  int? _highestAuthorizedWordIndex;

  bool get gapActive => _gapActive;
  int? get highestAuthorizedWordIndex => _highestAuthorizedWordIndex;

  void reset({required int confirmedWordIndex}) {
    _confirmedWordIndex = confirmedWordIndex;
    _speechBaselineMs = 0;
    _currentSustainedMs = 0;
    _speechRunId = null;
    _speechDetected = false;
    _gapActive = false;
    _highestAuthorizedWordIndex = null;
  }

  void confirm({required int wordIndex}) {
    _confirmedWordIndex = wordIndex;
    _speechBaselineMs = _currentSustainedMs;
    _gapActive = false;
    _highestAuthorizedWordIndex = null;
  }

  // Called only when the time-without-match threshold is crossed.
  // Speech before a confirmed gap must not become speculative progress.
  void beginGap() {
    if (_gapActive) return;
    _gapActive = true;
    _speechBaselineMs = _currentSustainedMs;
    _highestAuthorizedWordIndex = null;
  }

  // The run ID also catches pauses shorter than the periodic snapshot cadence.
  // Both an observed pause and a new run invalidate the active proposal.
  void observeActivity({
    required int sustainedSpeechMilliseconds,
    required bool speechDetected,
    required int speechRunId,
  }) {
    final newRun = _speechRunId != null && _speechRunId != speechRunId;
    _currentSustainedMs = sustainedSpeechMilliseconds;
    if (!speechDetected || newRun) {
      _speechBaselineMs = _currentSustainedMs;
    }
    _speechRunId = speechRunId;
    _speechDetected = speechDetected;
  }

  TeleprompterSpeechGapEstimate estimate({
    required double wordsPerMinute,
    required int wordCount,
  }) {
    final activeMs = _gapActive && _speechDetected
        ? (_currentSustainedMs - _speechBaselineMs).clamp(0, 0x7fffffff).toInt()
        : 0;
    final words = _gapActive && _speechDetected && wordsPerMinute > 0
        ? (activeMs * wordsPerMinute / 60000.0)
            .clamp(0.0, maximumEstimatedWords.toDouble())
            .toDouble()
        : 0.0;
    final potentialIndex = wordCount <= 0
        ? 0
        : (_confirmedWordIndex + words.floor())
            .clamp(0, wordCount - 1)
            .toInt();
    final reason = !_gapActive
        ? 'no_gap'
        : !_speechDetected
            ? 'not_speaking'
            : activeMs < minimumGapSpeechMs
                ? 'insufficient_gap_speech'
                : words.floor() < 1
                    ? 'insufficient_progress'
                    : wordCount <= 0
                        ? 'empty_document'
                        : potentialIndex <= _confirmedWordIndex
                            ? 'document_end'
                            : 'authorized';
    final authorized = reason == 'authorized';
    if (authorized &&
        (_highestAuthorizedWordIndex == null ||
            potentialIndex > _highestAuthorizedWordIndex!)) {
      _highestAuthorizedWordIndex = potentialIndex;
    }
    // On pause the *active proposal* returns to the confirmed position.
    // Historical peak is retained separately for recovery evaluation.
    return TeleprompterSpeechGapEstimate(
      confirmedWordIndex: _confirmedWordIndex,
      estimatedWordIndex: authorized ? potentialIndex : _confirmedWordIndex,
      speechDuringGapMs: activeMs,
      estimatedWords: authorized ? words : 0,
      proposalAuthorized: authorized,
      reason: reason,
    );
  }
}
