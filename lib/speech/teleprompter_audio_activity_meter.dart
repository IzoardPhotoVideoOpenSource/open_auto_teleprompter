import 'dart:math' as math;

import 'dart:typed_data';

// Lightweight audio-level activity meter for diagnostics.
//
// Energy above a threshold is NOT proof of speech: music, taps, wind and
// other sounds may also pass the gate. This is intentionally not a VAD.
// Counts captured audio time instead of wall-clock time so processor delays
// do not appear as additional speaking time.
class TeleprompterAudioActivityMeter {
  TeleprompterAudioActivityMeter({this.thresholdRms = 0.012})
    : assert(thresholdRms > 0 && thresholdRms < 1);

  final double thresholdRms;
  int _activeFrames = 0;
  int _totalFrames = 0;
  int _sampleRate = 0;
  bool _isAboveThreshold = false;
  double _lastRms = 0;

  bool get isAboveThreshold => _isAboveThreshold;
  double get lastRms => _lastRms;
  double get activeMilliseconds =>
      _sampleRate == 0 ? 0 : _activeFrames * 1000.0 / _sampleRate;
  double get capturedMilliseconds =>
      _sampleRate == 0 ? 0 : _totalFrames * 1000.0 / _sampleRate;
  double get activeFraction =>
      _totalFrames == 0 ? 0 : _activeFrames / _totalFrames;

  void reset() {
    _activeFrames = 0;
    _totalFrames = 0;
    _sampleRate = 0;
    _isAboveThreshold = false;
    _lastRms = 0;
  }

  void observe(Float32List samples, {required int sampleRate}) {
    if (sampleRate <= 0 || samples.isEmpty) return;
    if (_sampleRate != 0 && _sampleRate != sampleRate) {
      // Do not mix frame counts measured at different sample rates.
      reset();
    }
    _sampleRate = sampleRate;
    var sumSquares = 0.0;
    for (final sample in samples) {
      sumSquares += sample * sample;
    }
    _lastRms = math.sqrt(sumSquares / samples.length);
    _isAboveThreshold = _lastRms >= thresholdRms;
    _totalFrames += samples.length;
    if (_isAboveThreshold) {
      _activeFrames += samples.length;
    }
  }
}
