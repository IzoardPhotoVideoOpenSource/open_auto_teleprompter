/// Pure-Dart velocity policy for teleprompter speech following.
///
/// This class never moves a Flutter scroll controller or changes the confirmed
/// matcher position. The caller owns layout, transport, monotonic timestamps,
/// and conversion between words/second and pixels/second.
enum TeleprompterVelocityState {
  inactive,
  waitingForAnchor,
  following,
  recognitionStale,
  pauseGrace,
  sustainedSilence,
  recovering,
}

/// Tunable bounds for the velocity policy.
///
/// The proportional correction must be strong enough to compensate for a
/// slightly underestimated learned pace without leaving the confirmed word
/// consistently below the reading row. Speed and acceleration remain bounded.
///
/// Time values are measured against a monotonic clock supplied by the caller.
class TeleprompterVelocityConfiguration {
  const TeleprompterVelocityConfiguration({
    this.matchStaleAfterMs = 1500,
    this.pauseGraceMs = 200,
    this.speechResumeMs = 150,
    this.recoveryDurationMs = 2000,
    this.positionDeadbandWords = 0.75,
    this.correctionPerWord = 0.30,
    this.maximumCorrectionFraction = 1.20,
    this.minimumSpeedFraction = 0.4,
    this.maximumSpeedFraction = 2.2,
    this.maximumAccelerationWordsPerSecondSquared = 5.0,
    this.maximumDecelerationWordsPerSecondSquared = 18.0,
  }) : assert(matchStaleAfterMs > 0),
       assert(pauseGraceMs >= 0),
       assert(speechResumeMs >= 0),
       assert(recoveryDurationMs >= 0),
       assert(positionDeadbandWords >= 0),
       assert(correctionPerWord >= 0),
       assert(maximumCorrectionFraction >= 0),
       assert(minimumSpeedFraction >= 0),
       assert(maximumSpeedFraction >= minimumSpeedFraction),
       assert(maximumAccelerationWordsPerSecondSquared > 0),
       assert(maximumDecelerationWordsPerSecondSquared > 0);

  final int matchStaleAfterMs;
  final int pauseGraceMs;
  final int speechResumeMs;
  final int recoveryDurationMs;
  final double positionDeadbandWords;
  final double correctionPerWord;
  final double maximumCorrectionFraction;
  final double minimumSpeedFraction;
  final double maximumSpeedFraction;
  final double maximumAccelerationWordsPerSecondSquared;
  final double maximumDecelerationWordsPerSecondSquared;
}

/// Immutable result for one control update.
class TeleprompterVelocityOutput {
  const TeleprompterVelocityOutput({
    required this.state,
    required this.targetWordsPerSecond,
    required this.wordsPerSecond,
    required this.confirmedWordIndex,
    required this.matchAgeMs,
    required this.appliedErrorWords,
  });

  final TeleprompterVelocityState state;
  final double targetWordsPerSecond;
  final double wordsPerSecond;

  /// Null until a confirmed match anchors the session.
  final int? confirmedWordIndex;

  /// Null until the first confirmed match has been observed.
  final int? matchAgeMs;

  /// Zero if positional feedback is stale, paused, or inside the deadband.
  final double appliedErrorWords;
}

/// Regulates script-space scrolling speed without predicting a matched word.
///
/// Lifecycle:
/// 1. [start] arms the policy but keeps its output at zero.
/// 2. [observeConfirmedWord] supplies the first reliable anchor; the caller
///    performs the initial physical positioning separately.
/// 3. [update] advances the control policy at frame or simulation cadence.
/// 4. [observeSpeechActivity] supplies optional VAD activity. No VAD data means
///    unknown activity rather than silence.
/// 5. [stop] or [start] resets a transport/session boundary.
///
/// [displayErrorPixels] measures the confirmed word's vertical distance below
/// the centre reading row. [normalPixelsPerWord] scales this physical error
/// to the existing bounded words-per-second control law. Missing or stale
/// measurements never cause positional correction.
class TeleprompterVelocityController {
  TeleprompterVelocityController({
    this.configuration = const TeleprompterVelocityConfiguration(),
  });

  final TeleprompterVelocityConfiguration configuration;

  TeleprompterVelocityState _state = TeleprompterVelocityState.inactive;
  int? _lastUpdateMs;
  int? _lastConfirmedMs;
  int? _confirmedWordIndex;
  int? _nonSpeechSinceMs;
  int? _speechSinceMs;
  int? _recoveryUntilMs;
  bool? _speechDetected;
  bool _requiresSpeechResume = false;
  double _velocityWordsPerSecond = 0;

  TeleprompterVelocityState get state => _state;
  double get wordsPerSecond => _velocityWordsPerSecond;
  int? get confirmedWordIndex => _confirmedWordIndex;
  bool get speechSilenceDetected => _speechDetected == false;

  /// Arm a new session. Initial scrolling awaits a reliable match.
  void start() {
    _reset();
    _state = TeleprompterVelocityState.waitingForAnchor;
  }

  /// Stop following, including during manual drag or explicit transport seek.
  void stop() {
    _reset();
    _state = TeleprompterVelocityState.inactive;
  }

  void _reset() {
    _lastUpdateMs = null;
    _lastConfirmedMs = null;
    _confirmedWordIndex = null;
    _nonSpeechSinceMs = null;
    _speechSinceMs = null;
    _recoveryUntilMs = null;
    _speechDetected = null;
    _requiresSpeechResume = false;
    _velocityWordsPerSecond = 0;
  }

  /// Record a reliable confirmed matcher advance at a monotonic timestamp.
  ///
  /// Duplicate and backward positions are not new evidence of progress.
  /// Re-anchoring after an explicit seek must happen through [start].
  void observeConfirmedWord({required int wordIndex, required int elapsedMs}) {
    if (_state == TeleprompterVelocityState.inactive ||
        wordIndex < 0 ||
        elapsedMs < 0) {
      return;
    }
    if (_lastUpdateMs != null && elapsedMs < _lastUpdateMs!) {
      throw ArgumentError.value(elapsedMs, 'elapsedMs', 'Time moved backwards');
    }

    if (_confirmedWordIndex != null && wordIndex <= _confirmedWordIndex!) {
      return;
    }

    if (_lastConfirmedMs != null && elapsedMs < _lastConfirmedMs!) {
      throw ArgumentError.value(elapsedMs, 'elapsedMs', 'Time moved backwards');
    }

    final returningFromGap =
        _lastConfirmedMs != null &&
        elapsedMs - _lastConfirmedMs! > configuration.matchStaleAfterMs;

    _confirmedWordIndex = wordIndex;
    _lastConfirmedMs = elapsedMs;

    if (returningFromGap) {
      _recoveryUntilMs = elapsedMs + configuration.recoveryDurationMs;
    }
  }

  /// Feed a speech/no-speech observation without modifying matched position.
  void observeSpeechActivity({
    required bool speechDetected,
    required int elapsedMs,
  }) {
    if (_state == TeleprompterVelocityState.inactive || elapsedMs < 0) {
      return;
    }
    if (_lastUpdateMs != null && elapsedMs < _lastUpdateMs!) {
      throw ArgumentError.value(elapsedMs, 'elapsedMs', 'Time moved backwards');
    }

    if (_speechDetected != speechDetected) {
      if (speechDetected) {
        _speechSinceMs = elapsedMs;
        _nonSpeechSinceMs = null;
      } else {
        _nonSpeechSinceMs = elapsedMs;
        _speechSinceMs = null;
      }
      _speechDetected = speechDetected;
    }
  }

  /// Advance the velocity policy to the given monotonic time.
  ///
  /// [baseWordsPerMinute] is the user/default/learned pace, not an ASR
  /// prediction. Both physical measurements are needed for correction.
  TeleprompterVelocityOutput update({
    required int elapsedMs,
    required double baseWordsPerMinute,
    double? displayErrorPixels,
    double? normalPixelsPerWord,
  }) {
    if (elapsedMs < 0 ||
        !baseWordsPerMinute.isFinite ||
        baseWordsPerMinute <= 0) {
      throw ArgumentError('Time must be non-negative and pace positive/finite');
    }
    if (displayErrorPixels != null && !displayErrorPixels.isFinite) {
      throw ArgumentError.value(
        displayErrorPixels,
        'displayErrorPixels',
        'Must be finite',
      );
    }
    if (normalPixelsPerWord != null &&
        (!normalPixelsPerWord.isFinite || normalPixelsPerWord <= 0)) {
      throw ArgumentError.value(
        normalPixelsPerWord,
        'normalPixelsPerWord',
        'Must be positive and finite',
      );
    }
    if (_lastUpdateMs != null && elapsedMs < _lastUpdateMs!) {
      throw ArgumentError.value(elapsedMs, 'elapsedMs', 'Time moved backwards');
    }

    final previousUpdateMs = _lastUpdateMs;
    _lastUpdateMs = elapsedMs;

    final age = _lastConfirmedMs == null ? null : elapsedMs - _lastConfirmedMs!;
    final hasAnchor = _confirmedWordIndex != null;
    final freshMatch = age != null && age <= configuration.matchStaleAfterMs;
    final inRecovery =
        _recoveryUntilMs != null && elapsedMs < _recoveryUntilMs!;

    final sustainedSilence =
        _speechDetected == false &&
        _nonSpeechSinceMs != null &&
        elapsedMs - _nonSpeechSinceMs! >= configuration.pauseGraceMs;
    if (sustainedSilence) {
      _requiresSpeechResume = true;
    }

    final speechResumed =
        _speechDetected == true &&
        _speechSinceMs != null &&
        elapsedMs - _speechSinceMs! >= configuration.speechResumeMs;
    if (speechResumed) {
      _requiresSpeechResume = false;
    }

    double target = 0;
    double appliedError = 0;

    if (_state == TeleprompterVelocityState.inactive) {
      // Remain stopped until start() is called.
    } else if (!hasAnchor) {
      _state = TeleprompterVelocityState.waitingForAnchor;
    } else if (sustainedSilence || _requiresSpeechResume) {
      _state = TeleprompterVelocityState.sustainedSilence;
    } else {
      if (_speechDetected == false) {
        _state = TeleprompterVelocityState.pauseGrace;
      } else if (inRecovery && freshMatch) {
        _state = TeleprompterVelocityState.recovering;
      } else if (!freshMatch) {
        _state = TeleprompterVelocityState.recognitionStale;
      } else {
        _state = TeleprompterVelocityState.following;
      }

      final base = baseWordsPerMinute / 60.0;
      // VAD is authoritative on activity. Begin braking as soon as VAD
      // reports silence; the grace interval only classifies its duration.
      // Do not continue at reading pace while waiting for that interval.
      target = _speechDetected == false ? 0 : base;

      // Never chase a stale confirmed position or correct during silence.
      if (freshMatch &&
          _speechDetected != false &&
          displayErrorPixels != null &&
          normalPixelsPerWord != null) {
        final errorWords = displayErrorPixels / normalPixelsPerWord;
        if (errorWords.abs() > configuration.positionDeadbandWords) {
          appliedError =
              errorWords.sign *
              (errorWords.abs() - configuration.positionDeadbandWords);

          final correction = (appliedError * configuration.correctionPerWord)
              .clamp(
                -configuration.maximumCorrectionFraction,
                configuration.maximumCorrectionFraction,
              )
              .toDouble();
          target = base * (1 + correction);
        }
      }

      if (_speechDetected != false) {
        target = target
            .clamp(
              base * configuration.minimumSpeedFraction,
              base * configuration.maximumSpeedFraction,
            )
            .toDouble();
      }
    }

    // First tick has no elapsed interval, so no motion is integrated.
    final deltaSeconds = previousUpdateMs == null
        ? 0.0
        : (elapsedMs - previousUpdateMs) / 1000.0;
    final difference = target - _velocityWordsPerSecond;
    final maximumChange =
        (difference >= 0
            ? configuration.maximumAccelerationWordsPerSecondSquared
            : configuration.maximumDecelerationWordsPerSecondSquared) *
        deltaSeconds;

    if (difference.abs() <= maximumChange) {
      _velocityWordsPerSecond = target;
    } else {
      _velocityWordsPerSecond += difference.sign * maximumChange;
    }

    return TeleprompterVelocityOutput(
      state: _state,
      targetWordsPerSecond: target,
      wordsPerSecond: _velocityWordsPerSecond,
      confirmedWordIndex: _confirmedWordIndex,
      matchAgeMs: age,
      appliedErrorWords: appliedError,
    );
  }
}
