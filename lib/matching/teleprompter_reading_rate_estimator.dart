// Estimates reading pace from short, confirmed forward matching intervals.
//
// This is diagnostic-only. It never changes the matcher's authoritative
// position or scrolls the teleprompter. A fixed fallback also works when
// recognition fails before the first successful word match.
class TeleprompterReadingRateEstimator {
  TeleprompterReadingRateEstimator({
    this.defaultWordsPerMinute = 130,
    this.minimumWordsPerMinute = 75,
    this.maximumWordsPerMinute = 210,
  }) : assert(defaultWordsPerMinute > 0),
       assert(minimumWordsPerMinute > 0),
       assert(maximumWordsPerMinute >= minimumWordsPerMinute);

  final double defaultWordsPerMinute;
  final double minimumWordsPerMinute;
  final double maximumWordsPerMinute;

  double? _learnedWordsPerMinute;
  // Both parts of an observation are available together or not at all.
  ({int wordIndex, int elapsedMs})? _lastConfirmedObservation;

  double get wordsPerMinute => _learnedWordsPerMinute ?? defaultWordsPerMinute;

  bool get hasLearnedRate => _learnedWordsPerMinute != null;

  void reset() {
    _learnedWordsPerMinute = null;
    _lastConfirmedObservation = null;
  }

  // Large catch-up jumps aren't representative of the presenter's pace.
  // The first confirmed match is an anchor, not a speed measurement.
  void observeConfirmedPosition({
    required int wordIndex,
    required int elapsedMs,
  }) {
    final previous = _lastConfirmedObservation;
    if (previous != null) {
      final deltaWords = wordIndex - previous.wordIndex;
      final deltaMs = elapsedMs - previous.elapsedMs;
      if (deltaWords >= 1 &&
          deltaWords <= 5 &&
          deltaMs >= 250 &&
          deltaMs <= 5000) {
        final measured = deltaWords * 60000.0 / deltaMs;
        final bounded = measured
            .clamp(minimumWordsPerMinute, maximumWordsPerMinute)
            .toDouble();
        final learnedRate = _learnedWordsPerMinute;
        _learnedWordsPerMinute = learnedRate == null
            ? bounded
            : (learnedRate * 0.8 + bounded * 0.2);
      }
    }
    _lastConfirmedObservation = (
      wordIndex: wordIndex,
      elapsedMs: elapsedMs,
    );
  }

  // Expected progress since the last confirmed match, before applying any
  // silence detection. This is a hypothesis, not an asserted script position.
  double estimatedWordsSinceMatch(int noAdvanceMs) {
    if (noAdvanceMs <= 0) {
      return 0;
    }
    return noAdvanceMs * wordsPerMinute / 60000.0;
  }
}
