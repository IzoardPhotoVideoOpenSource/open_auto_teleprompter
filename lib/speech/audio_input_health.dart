import 'dart:typed_data';

enum AudioInputHealth { inactive, waiting, receiving, missing, digitalSilence }

/// Diagnostic only. Uses monotonic wall time for missing packets and captured
/// sample duration for exact digital silence. Never controls capture.
class AudioInputHealthMonitor {
  static const timeoutMs = 2000;
  AudioInputHealth _health = AudioInputHealth.inactive;
  AudioInputHealth get health => _health;
  int _lastPacketMs = 0;
  double _zeroMs = 0;

  void start(int nowMs) {
    _lastPacketMs = nowMs;
    _zeroMs = 0;
    _health = AudioInputHealth.waiting;
  }

  void stop() {
    _zeroMs = 0;
    _health = AudioInputHealth.inactive;
  }

  void observe(
    Uint8List bytes, {
    required int sampleRate,
    required int channelCount,
    required int nowMs,
  }) {
    if (_health == AudioInputHealth.inactive ||
        sampleRate <= 0 ||
        channelCount <= 0 ||
        bytes.length < 2 * channelCount) {
      return;
    }
    if (nowMs - _lastPacketMs >= timeoutMs) {
      _zeroMs = 0;
    }
    _lastPacketMs = nowMs;
    // Examine raw interleaved PCM, not downmixed samples or rounded RMS.
    if (bytes.every((byte) => byte == 0)) {
      _zeroMs += (bytes.length ~/ (2 * channelCount)) * 1000 / sampleRate;
      if (_zeroMs >= timeoutMs) {
        _health = AudioInputHealth.digitalSilence;
      } else if (_health != AudioInputHealth.digitalSilence &&
          _health != AudioInputHealth.missing) {
        _health = AudioInputHealth.receiving;
      }
    } else {
      _zeroMs = 0;
      _health = AudioInputHealth.receiving;
    }
  }

  void tick(int nowMs) {
    if (_health != AudioInputHealth.inactive &&
        nowMs - _lastPacketMs >= timeoutMs) {
      _health = AudioInputHealth.missing;
    }
  }
}
