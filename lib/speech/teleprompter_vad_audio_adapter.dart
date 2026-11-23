import 'dart:typed_data';

/// Supplies 16 kHz mono samples to Silero without changing the ASR input.
///
/// Sherpa's OnlineStream already accepts the source sample rate and performs
/// its own resampling. This adapter is only for the separate, mandatory VAD.
///
/// The supported USB path is 48 kHz -> 16 kHz. Each output sample is the mean
/// of three consecutive input samples. Partial groups are kept across capture
/// callbacks, so callback boundaries cannot drop or duplicate audio.
/// The averaging provides basic low-pass filtering before decimation.
class TeleprompterVadAudioAdapter {
  static const int outputSampleRate = 16000;
  static const int usbSampleRate = 48000;
  static const int _inputSamplesPerOutput = usbSampleRate ~/ outputSampleRate;

  double _sum = 0;
  int _pendingCount = 0;

  Float32List convert(Float32List samples, {required int sampleRate}) {
    if (sampleRate == outputSampleRate) {
      if (_pendingCount != 0) {
        throw StateError(
          'Audio sample rate changed during a recognition session.',
        );
      }
      return samples;
    }
    if (sampleRate != usbSampleRate) {
      throw UnsupportedError(
        'VAD supports 16 kHz or 48 kHz input; received $sampleRate Hz.',
      );
    }

    // The maximum number of complete triplets includes any carried samples.
    final output = Float32List(
      (samples.length + _pendingCount) ~/ _inputSamplesPerOutput,
    );
    var outputIndex = 0;
    for (final sample in samples) {
      _sum += sample;
      _pendingCount++;
      if (_pendingCount == _inputSamplesPerOutput) {
        output[outputIndex++] = _sum / _inputSamplesPerOutput;
        _sum = 0;
        _pendingCount = 0;
      }
    }
    return output;
  }

  /// Clear any partial frame on Stop/Start or a new speech session.
  void reset() {
    _sum = 0;
    _pendingCount = 0;
  }
}
