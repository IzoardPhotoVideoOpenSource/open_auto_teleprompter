// Diagnostic-only voice activity measurements from the speech engine.
// These are captured-audio times, not wall-clock times or transcription data.
class TeleprompterSpeechActivitySnapshot {
  final int observedMilliseconds;
  final int speechMilliseconds;
  final int sustainedSpeechMilliseconds;
  final bool speechDetected;
  final int speechRunId;

  const TeleprompterSpeechActivitySnapshot({
    required this.observedMilliseconds,
    required this.speechMilliseconds,
    required this.sustainedSpeechMilliseconds,
    required this.speechDetected,
    required this.speechRunId,
  });
}
