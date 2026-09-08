// ============================================================================
// SpeechResultCode
// ============================================================================
//
// Purpose:
//   Describes the result of a speech-recognition operation.
//
//   Every SpeechEvent has an explicit result code. A successful operation is
//   represented by SpeechResultCode.ok rather than by a null value.
//
// ============================================================================
enum SpeechResultCode {
  ok,
  unsupportedLanguage,
  microphonePermissionDenied,
  audioInputError,
  recognizerError,
  internalError,
}

// ============================================================================
// SpeechEventType
// ============================================================================
//
// Purpose:
//   Identifies the kind of speech-recognition event being reported.
//
// ============================================================================
enum SpeechEventType { started, stopped, result, failed }

// ============================================================================
// SpeechEvent
// ============================================================================
//
// Purpose:
//   Represents an event produced by the speech-recognition engine.
//
//   Every field is mandatory. Named constructors ensure that each event type
//   is created with a consistent and meaningful set of values.
//
// ============================================================================
class SpeechEvent {
  final SpeechEventType type;
  final SpeechResultCode resultCode;
  final String message;
  final String text;
  final bool isFinal;

  const SpeechEvent._({
    required this.type,
    required this.resultCode,
    required this.message,
    required this.text,
    required this.isFinal,
  });

  // ==========================================================================
  // SpeechEvent.started
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event indicating that speech recognition has started.
  //
  // ==========================================================================
  factory SpeechEvent.started() {
    return const SpeechEvent._(
      type: SpeechEventType.started,
      resultCode: SpeechResultCode.ok,
      message: 'Speech recognition started.',
      text: '',
      isFinal: false,
    );
  }

  // ==========================================================================
  // SpeechEvent.stopped
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event indicating that speech recognition has stopped.
  //
  // ==========================================================================
  factory SpeechEvent.stopped() {
    return const SpeechEvent._(
      type: SpeechEventType.stopped,
      resultCode: SpeechResultCode.ok,
      message: 'Speech recognition stopped.',
      text: '',
      isFinal: false,
    );
  }

  // ==========================================================================
  // SpeechEvent.result
  // ==========================================================================
  //
  // Purpose:
  //   Creates a successful recognition-result event.
  //
  // ==========================================================================
  factory SpeechEvent.result({required String text, required bool isFinal}) {
    return SpeechEvent._(
      type: SpeechEventType.result,
      resultCode: SpeechResultCode.ok,
      message: 'Speech recognition result.',
      text: text,
      isFinal: isFinal,
    );
  }

  // ==========================================================================
  // SpeechEvent.failed
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event describing a failed speech-recognition operation.
  //
  // ==========================================================================
  factory SpeechEvent.failed({
    required SpeechResultCode resultCode,
    required String message,
  }) {
    return SpeechEvent._(
      type: SpeechEventType.failed,
      resultCode: resultCode,
      message: message,
      text: '',
      isFinal: false,
    );
  }
}
