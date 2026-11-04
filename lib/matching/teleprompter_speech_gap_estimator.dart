// Conservative, diagnostic-only estimate of unconfirmed spoken-word progress.
// It never owns or modifies the authoritative matcher word index.
class TeleprompterSpeechGapEstimate {
  final int confirmedWordIndex;
  final int estimatedWordIndex;
  final int sustainedSpeechSinceConfirmationMs;
  final double estimatedWords;
  final bool eligible;

  const TeleprompterSpeechGapEstimate({
    required this.confirmedWordIndex,
    required this.estimatedWordIndex,
    required this.sustainedSpeechSinceConfirmationMs,
    required this.estimatedWords,
    required this.eligible,
  });
}

class TeleprompterSpeechGapEstimator {
  TeleprompterSpeechGapEstimator({
    this.minimumSustainedSpeechMs = 1000,
    this.maximumEstimatedWords = 12,
  });

  final int minimumSustainedSpeechMs;
  final int maximumEstimatedWords;

  int _confirmedWordIndex = 0;
  int _speechAtConfirmationMs = 0;

  void reset({
    required int confirmedWordIndex,
    int sustainedSpeechMilliseconds = 0,
  }) {
    _confirmedWordIndex = confirmedWordIndex;
    _speechAtConfirmationMs = sustainedSpeechMilliseconds;
  }

  void confirm({
    required int wordIndex,
    required int sustainedSpeechMilliseconds,
  }) {
    reset(
      confirmedWordIndex: wordIndex,
      sustainedSpeechMilliseconds: sustainedSpeechMilliseconds,
    );
  }

  TeleprompterSpeechGapEstimate estimate({
    required int sustainedSpeechMilliseconds,
    required double wordsPerMinute,
    required int wordCount,
  }) {
    final sustainedMs =
        (sustainedSpeechMilliseconds - _speechAtConfirmationMs)
            .clamp(0, 0x7fffffff)
            .toInt();
    final eligible = wordCount > 0 &&
        wordsPerMinute > 0 &&
        sustainedMs >= minimumSustainedSpeechMs;
    final words = eligible
        ? (sustainedMs * wordsPerMinute / 60000.0)
            .clamp(0.0, maximumEstimatedWords.toDouble())
            .toDouble()
        : 0.0;
    final estimatedIndex = wordCount <= 0
        ? 0
        : (_confirmedWordIndex + words.floor())
            .clamp(0, wordCount - 1)
            .toInt();

    return TeleprompterSpeechGapEstimate(
      confirmedWordIndex: _confirmedWordIndex,
      estimatedWordIndex: estimatedIndex,
      sustainedSpeechSinceConfirmationMs: sustainedMs,
      estimatedWords: words,
      eligible: eligible,
    );
  }
}
