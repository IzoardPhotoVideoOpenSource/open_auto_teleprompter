import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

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
  bool _speechDetected = false;

  bool get available => _vad != null;
  bool get speechDetected => _speechDetected;
  int get observedMilliseconds => _observedSamples * 1000 ~/ sampleRate;
  int get speechMilliseconds => _speechSamples * 1000 ~/ sampleRate;

  // An absent optional asset disables diagnostics without affecting ASR.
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

  void observe(Float32List samples, {required int captureSampleRate}) {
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
        _speechDetected = vad.isDetected();
        _observedSamples += windowSize;
        if (_speechDetected) _speechSamples += windowSize;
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
    _speechDetected = false;
  }

  void dispose() {
    _vad?.free();
    _vad = null;
    _pendingLength = 0;
    _speechDetected = false;
  }
}
