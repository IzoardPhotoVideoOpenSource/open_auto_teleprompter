import 'dart:typed_data';

/// Effective PCM capture format associated with an audio block.
class AudioCaptureFormat {
  const AudioCaptureFormat({
    required this.sampleRate,
    required this.channelCount,
  });

  final int sampleRate;
  final int channelCount;
}

enum AudioInputFailure { permissionDenied, unsupportedPcm16, captureError }

class AudioInputException implements Exception {
  const AudioInputException(this.failure, this.message);

  final AudioInputFailure failure;
  final String message;

  @override
  String toString() => message;
}

/// Independent boundary between platform audio capture and speech recognition.
abstract class AudioInput {
  Future<void> start({
    required void Function(Uint8List bytes, AudioCaptureFormat format) onAudio,
    required void Function(Object error, StackTrace stackTrace) onError,
  });

  Future<void> stop();

  Future<void> dispose();
}
