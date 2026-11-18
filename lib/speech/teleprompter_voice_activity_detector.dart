import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

// A model-state transition, timed by processed audio samples rather than the
// wall clock. Silero's speech/silence thresholds introduce detection latency,
// so audioMilliseconds marks the reported state change, not the acoustic onset.
class TeleprompterVadTransition {
  final bool speechDetected;
  final int audioMilliseconds;
  final int? speechDurationMilliseconds;

  const TeleprompterVadTransition({
    required this.speechDetected,
    required this.audioMilliseconds,
    this.speechDurationMilliseconds,
  });
}

// Native-independent transition bookkeeping; unit tests can exercise this
// without loading an ONNX model.
class TeleprompterVadTransitionTracker {
  bool _speechDetected = false;
  int? _speechStartSamples;

  TeleprompterVadTransition? observe({
    required bool speechDetected,
    required int observedSamples,
  }) {
    if (speechDetected == _speechDetected) return null;
    _speechDetected = speechDetected;
    if (speechDetected) {
      _speechStartSamples = observedSamples;
      return TeleprompterVadTransition(
        speechDetected: true,
        audioMilliseconds:
            observedSamples *
            1000 ~/
            TeleprompterVoiceActivityDetector.sampleRate,
      );
    }
    final start = _speechStartSamples;
    _speechStartSamples = null;
    return TeleprompterVadTransition(
      speechDetected: false,
      audioMilliseconds:
          observedSamples *
          1000 ~/
          TeleprompterVoiceActivityDetector.sampleRate,
      speechDurationMilliseconds: start == null
          ? null
          : (observedSamples - start) *
                1000 ~/
                TeleprompterVoiceActivityDetector.sampleRate,
    );
  }

  void reset() {
    _speechDetected = false;
    _speechStartSamples = null;
  }
}

// VAD observes the same mono PCM16-derived samples as the recognizer. It
// never gates audio to ASR or moves the teleprompter. Silero expects exactly
// 512 samples per call at 16 kHz; capture callbacks can have other sizes.
class TeleprompterVoiceActivityDetector {
  static const sampleRate = 16000;
  static const windowSize = 512;
  static const assetPath = 'assets/vad/silero_vad.onnx';

  sherpa.VoiceActivityDetector? _vad;
  final Float32List _pending = Float32List(windowSize);
  int _pendingLength = 0;
  int _observedSamples = 0;
  int _speechSamples = 0;
  int _sustainedSpeechSamples = 0;
  int _consecutiveSpeechSamples = 0;
  int _speechRunId = 0;
  // Ignore the first 1.5 seconds of each uninterrupted detected-speech run.
  // Short throat-clears should not count towards predictive progress.
  static const int sustainedSpeechThresholdSamples = 24000;
  bool _speechDetected = false;
  final TeleprompterVadTransitionTracker _transitionTracker =
      TeleprompterVadTransitionTracker();

  bool get available => _vad != null;
  bool get speechDetected => _speechDetected;
  int get speechRunId => _speechRunId;
  int get observedMilliseconds => _observedSamples * 1000 ~/ sampleRate;
  int get speechMilliseconds => _speechSamples * 1000 ~/ sampleRate;
  int get sustainedSpeechMilliseconds =>
      _sustainedSpeechSamples * 1000 ~/ sampleRate;

  // The Silero model is required for speech following. Failed initialization
  // leaves VAD unavailable so the owning engine cannot become prepared.
  Future<bool> prepare() async {
    if (_vad != null) return true;
    try {
      final bytes = await rootBundle.load(assetPath);
      final directory = await getApplicationSupportDirectory();
      final modelFile = File('${directory.path}/silero_vad.onnx');
      if (!await modelFile.exists() ||
          await modelFile.length() != bytes.lengthInBytes) {
        await modelFile.writeAsBytes(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          flush: true,
        );
      }
      final config = sherpa.VadModelConfig(
        sileroVad: sherpa.SileroVadModelConfig(
          model: modelFile.path,
          threshold: 0.5,
          minSpeechDuration: 0.25,
          minSilenceDuration: 0.5,
          windowSize: windowSize,
        ),
        sampleRate: sampleRate,
        numThreads: 1,
        debug: false,
      );
      _vad = sherpa.VoiceActivityDetector(
        config: config,
        bufferSizeInSeconds: 10,
      );
      reset();
      return true;
    } catch (_) {
      // Missing asset, unsupported native model or failed initialization:
      // optional diagnostics stay disabled, never interrupt recognition.
      return false;
    }
  }

  void observe(
    Float32List samples, {
    required int captureSampleRate,
    void Function(TeleprompterVadTransition transition)? onTransition,
  }) {
    final vad = _vad;
    if (vad == null || captureSampleRate != sampleRate) return;

    var offset = 0;
    while (offset < samples.length) {
      final count = (windowSize - _pendingLength < samples.length - offset)
          ? windowSize - _pendingLength
          : samples.length - offset;
      _pending.setRange(
        _pendingLength,
        _pendingLength + count,
        samples,
        offset,
      );
      _pendingLength += count;
      offset += count;

      if (_pendingLength == windowSize) {
        vad.acceptWaveform(_pending);
        final wasSpeechDetected = _speechDetected;
        _speechDetected = vad.isDetected();
        if (_speechDetected && !wasSpeechDetected) _speechRunId++;
        _observedSamples += windowSize;
        if (_speechDetected) {
          _speechSamples += windowSize;
          _consecutiveSpeechSamples += windowSize;
          if (_consecutiveSpeechSamples > sustainedSpeechThresholdSamples) {
            _sustainedSpeechSamples += windowSize;
          }
        } else {
          _consecutiveSpeechSamples = 0;
        }
        final transition = _transitionTracker.observe(
          speechDetected: _speechDetected,
          observedSamples: _observedSamples,
        );
        if (transition != null) onTransition?.call(transition);
        // We need only activity state, not completed speech audio segments.
        while (!vad.isEmpty()) {
          vad.pop();
        }
        _pendingLength = 0;
      }
    }
  }

  void reset() {
    _vad?.reset();
    _pendingLength = 0;
    _observedSamples = 0;
    _speechSamples = 0;
    _sustainedSpeechSamples = 0;
    _consecutiveSpeechSamples = 0;
    _speechRunId = 0;
    _speechDetected = false;
    _transitionTracker.reset();
  }

  void dispose() {
    _vad?.free();
    _vad = null;
    _pendingLength = 0;
    _sustainedSpeechSamples = 0;
    _consecutiveSpeechSamples = 0;
    _speechRunId = 0;
    _speechDetected = false;
    _transitionTracker.reset();
  }
}
