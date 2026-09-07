// ============================================================================
// SpeechEventType
// ============================================================================
//
// Purpose:
//   Identifies the different kinds of asynchronous events that may be emitted
//   by a speech-recognition engine.
//
// ============================================================================
enum SpeechEventType {
  started,
  stopped,
  result,
  downloadProgress,
  error,
  unknown,
}

// ============================================================================
// SpeechEvent
// ============================================================================
//
// Purpose:
//   Provides a platform-independent Dart representation of an event generated
//   by the speech-recognition engine.
//
//   The Android implementation currently receives these events from Kotlin
//   through a Flutter EventChannel. Other implementations can later generate
//   the same event type without exposing platform-channel details to the rest
//   of the application.
//
// ============================================================================
class SpeechEvent {
  final SpeechEventType type;

  final String? text;
  final bool isFinal;

  final int? downloaded;
  final int? total;

  final String? message;

  // ==========================================================================
  // SpeechEvent
  // ==========================================================================
  //
  // Purpose:
  //   Creates a speech-engine event.
  //
  // ==========================================================================
  const SpeechEvent({
    required this.type,
    this.text,
    this.isFinal = false,
    this.downloaded,
    this.total,
    this.message,
  });

  // ==========================================================================
  // downloadFraction
  // ==========================================================================
  //
  // Purpose:
  //   Converts downloaded/total byte counts into a value between 0.0 and 1.0
  //   suitable for a Flutter LinearProgressIndicator.
  //
  //   Returns null if no meaningful progress information is available.
  //
  // ==========================================================================
  double? get downloadFraction {
    final downloadedBytes = downloaded;
    final totalBytes = total;

    if (downloadedBytes == null || totalBytes == null || totalBytes <= 0) {
      return null;
    }

    return downloadedBytes / totalBytes;
  }

  // ==========================================================================
  // fromPlatform
  // ==========================================================================
  //
  // Purpose:
  //   Converts the loosely typed Map received from the native Flutter
  //   EventChannel into a strongly typed SpeechEvent.
  //
  //   Keeping this conversion here prevents the rest of the Flutter
  //   application from needing to understand the Kotlin event-map format.
  //
  // ==========================================================================
  factory SpeechEvent.fromPlatform(dynamic event) {
    if (event is! Map) {
      return const SpeechEvent(type: SpeechEventType.unknown);
    }

    final type = event['type']?.toString();

    switch (type) {
      case 'started':
        return const SpeechEvent(type: SpeechEventType.started);

      case 'stopped':
        return const SpeechEvent(type: SpeechEventType.stopped);

      case 'result':
        return SpeechEvent(
          type: SpeechEventType.result,
          text: event['text']?.toString() ?? '',
          isFinal: event['isFinal'] == true,
        );

      case 'downloadProgress':
        final downloaded = event['downloaded'];
        final total = event['total'];

        return SpeechEvent(
          type: SpeechEventType.downloadProgress,
          downloaded: downloaded is num ? downloaded.toInt() : null,
          total: total is num ? total.toInt() : null,
        );

      case 'error':
        return SpeechEvent(
          type: SpeechEventType.error,
          message: event['message']?.toString() ?? 'Unknown speech error',
        );

      default:
        return const SpeechEvent(type: SpeechEventType.unknown);
    }
  }
}
