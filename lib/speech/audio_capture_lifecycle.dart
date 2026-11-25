import 'dart:async';
import 'dart:typed_data';

import 'audio_input.dart';

/// Owns the capture-release contract independently of recognition models.
/// Calls are serialized by the speech engine's lifecycle queue.
class AudioCaptureLifecycle {
  AudioCaptureLifecycle(this._input);

  final AudioInput _input;
  bool _releaseUnconfirmed = false;

  bool get releaseUnconfirmed => _releaseUnconfirmed;

  Future<void> start({
    required void Function(Uint8List bytes, AudioCaptureFormat format) onAudio,
    required void Function(Object error, StackTrace stackTrace) onError,
  }) async {
    if (_releaseUnconfirmed) {
      throw const AudioInputException(
        AudioInputFailure.captureError,
        'Previous microphone release could not be confirmed.',
      );
    }
    // Even a failed start may have acquired a native recorder.
    _releaseUnconfirmed = true;
    await _input.start(onAudio: onAudio, onError: onError);
  }

  Future<void> stop() async {
    // TEST BRANCH ONLY. Never merge into the production branch.
    const fault = String.fromEnvironment('ISSUE42_SHUTDOWN_FAULT');
    if (_releaseUnconfirmed && fault == 'error') {
      print('TP_FAULT|event=stop_error_injected');
      throw StateError('Issue 42 deliberately injected stop failure');
    }
    if (_releaseUnconfirmed && fault == 'timeout') {
      print('TP_FAULT|event=stop_timeout_injected');
      await Completer<void>().future;
    }
    // Do not clear uncertainty on an exception or while stop is pending.
    await _input.stop();
    _releaseUnconfirmed = false;
  }

  Future<void> dispose() => _input.dispose();
}
