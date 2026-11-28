import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Display projection of the existing session state, not a transport state.
enum TeleprompterRecognitionStatus {
  preparing,
  listening,
  paused,
  error,
  noAudio;

  static TeleprompterRecognitionStatus resolve({
    required bool hasError,
    required bool paused,
    required bool preparing,
    required bool running,
    bool audioUnavailable = false,
  }) {
    if (hasError) {
      return error;
    }
    if (paused) {
      return TeleprompterRecognitionStatus.paused;
    }
    if (preparing) {
      return TeleprompterRecognitionStatus.preparing;
    }
    if (running && audioUnavailable) {
      return noAudio;
    }
    return running ? listening : TeleprompterRecognitionStatus.paused;
  }
}

/// Script position, rather than an assertion that every word was spoken.
int teleprompterPositionPercent(int wordIndex, int wordCount) {
  if (wordCount <= 1) {
    return 0;
  }
  final lastIndex = wordCount - 1;
  return (100 * wordIndex.clamp(0, lastIndex) / lastIndex).floor();
}

class TeleprompterPresentationStatus extends StatelessWidget {
  const TeleprompterPresentationStatus({
    super.key,
    required this.status,
    required this.speechDetected,
    required this.wordIndex,
    required this.wordCount,
  });

  final TeleprompterRecognitionStatus status;
  final bool speechDetected;
  final int wordIndex;
  final int wordCount;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final speaking =
        status == TeleprompterRecognitionStatus.listening && speechDetected;
    final color =
        (status == TeleprompterRecognitionStatus.error ||
            status == TeleprompterRecognitionStatus.noAudio)
        ? const Color(0xFFE35B5B)
        : speaking
        ? const Color(0xFF46BF79)
        : const Color(0xFFB0B0B0);
    final label = switch (status) {
      TeleprompterRecognitionStatus.preparing => strings.starting,
      TeleprompterRecognitionStatus.listening => strings.presentationListening,
      TeleprompterRecognitionStatus.paused => strings.presentationPaused,
      TeleprompterRecognitionStatus.error => strings.presentationError,
      TeleprompterRecognitionStatus.noAudio => strings.presentationNoAudio,
    };
    final position = '${teleprompterPositionPercent(wordIndex, wordCount)}%';

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Semantics(
            label: strings.teleprompterProgressLabel,
            value: position,
            child: ExcludeSemantics(
              child: Text(
                position,
                style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          TeleprompterMicrophoneIndicator(
            status: status,
            speechDetected: speechDetected,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                label,
                style: TextStyle(color: color, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared non-interactive status icon for normal and overlay presentation.
class TeleprompterMicrophoneIndicator extends StatelessWidget {
  const TeleprompterMicrophoneIndicator({
    super.key,
    required this.status,
    required this.speechDetected,
  });
  final TeleprompterRecognitionStatus status;
  final bool speechDetected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final speaking =
        status == TeleprompterRecognitionStatus.listening && speechDetected;
    final failed =
        status == TeleprompterRecognitionStatus.noAudio ||
        status == TeleprompterRecognitionStatus.error;
    final label = switch (status) {
      TeleprompterRecognitionStatus.preparing => strings.starting,
      TeleprompterRecognitionStatus.listening =>
        speaking
            ? strings.presentationSpeechDetected
            : strings.presentationListening,
      TeleprompterRecognitionStatus.paused => strings.presentationPaused,
      TeleprompterRecognitionStatus.error => strings.presentationError,
      TeleprompterRecognitionStatus.noAudio => strings.presentationNoAudio,
    };
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Icon(
          status == TeleprompterRecognitionStatus.listening
              ? Icons.mic
              : Icons.mic_off,
          color: failed
              ? const Color(0xFFE35B5B)
              : speaking
              ? const Color(0xFF46BF79)
              : const Color(0xFFB0B0B0),
          size: 20,
        ),
      ),
    );
  }
}
