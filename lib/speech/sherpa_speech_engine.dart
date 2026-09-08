import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'sherpa_model_manager.dart';
import 'speech_engine.dart';
import 'speech_event.dart';

// ============================================================================
// SherpaSpeechEngine
// ============================================================================
//
// Purpose:
//   Implements SpeechEngine using sherpa-onnx streaming speech recognition.
//
//   Microphone audio is captured as:
//       16 kHz
//       mono
//       signed 16-bit PCM
//
//   The PCM samples are converted to normalized Float32 values and passed
//   directly to a sherpa-onnx OnlineStream.
//
//   Recognition results are exposed through the same SpeechEvent interface
//   already used by the rest of the application, allowing this engine to
//   replace Vosk without changing the matcher or teleprompter.
//
// ============================================================================
class SherpaSpeechEngine implements SpeechEngine {
  static const int _sampleRate = 16000;
  final SherpaModelManager _modelManager = SherpaModelManager();

  static bool _bindingsInitialized = false;

  final AudioRecorder _audioRecorder = AudioRecorder();

  final StreamController<SpeechEvent> _eventController =
      StreamController<SpeechEvent>.broadcast();

  sherpa.OnlineRecognizer? _recognizer;
  sherpa.OnlineStream? _stream;

  StreamSubscription<Uint8List>? _audioSubscription;

  bool _listening = false;
  String _lastPartial = '';

  // ==========================================================================
  // events
  // ==========================================================================
  //
  // Purpose:
  //   Provides the application with recognition state and transcript events.
  //
  // ==========================================================================
  @override
  Stream<SpeechEvent> get events => _eventController.stream;

  // ==========================================================================
  // isModelDownloaded
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether the speech model required for the requested language is
  //   installed and ready for use.
  //
  // ==========================================================================
  @override
  Future<bool> isModelDownloaded(String language) async {
    if (!_supportsLanguage(language)) {
      return false;
    }

    return _modelManager.isInstalled();
  }

  // ==========================================================================
  // downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Downloads and installs the speech-recognition model required for the
  //   requested language.
  //
  //   Download progress is exposed through SpeechEvent so model management
  //   remains independent of the user interface.
  //
  // ==========================================================================
  @override
  Future<void> downloadModel(String language) async {
    _validateLanguage(language);

    try {
      await _modelManager.download(
        onProgress: (downloaded, total) {
          _eventController.add(
            SpeechEvent(
              type: SpeechEventType.downloadProgress,
              downloaded: downloaded,
              total: total,
            ),
          );
        },
      );
    } catch (e) {
      _eventController.add(
        SpeechEvent(type: SpeechEventType.error, message: e.toString()),
      );

      rethrow;
    }
  }

  // ==========================================================================
  // startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Starts microphone capture and streaming speech recognition.
  //
  //   Recognition continues until stopRecognition() is called.
  //
  // ==========================================================================
  @override
  Future<void> startRecognition(String language) async {
    if (_listening) {
      return;
    }

    try {
      _validateLanguage(language);

      await _ensureRecognizer();

      final hasPermission = await _audioRecorder.hasPermission();

      if (!hasPermission) {
        throw StateError('Microphone permission was not granted.');
      }

      const encoder = AudioEncoder.pcm16bits;

      final encoderSupported = await _audioRecorder.isEncoderSupported(encoder);

      if (!encoderSupported) {
        throw StateError(
          'PCM16 microphone streaming is not supported '
          'on this platform.',
        );
      }

      // A fresh Sherpa stream represents a new recognition session.
      _stream?.free();
      _stream = _recognizer!.createStream();

      _lastPartial = '';

      const config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _sampleRate,
        numChannels: 1,
      );

      final audioStream = await _audioRecorder.startStream(config);

      _listening = true;

      _audioSubscription = audioStream.listen(
        _processAudio,
        onError: _handleAudioError,
      );

      _eventController.add(const SpeechEvent(type: SpeechEventType.started));
    } catch (e) {
      _listening = false;

      _eventController.add(
        SpeechEvent(type: SpeechEventType.error, message: e.toString()),
      );
    }
  }

  // ==========================================================================
  // stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops microphone capture and finalizes the current Sherpa recognition
  //   stream.
  //
  // ==========================================================================
  @override
  Future<void> stopRecognition() async {
    if (!_listening) {
      return;
    }

    _listening = false;

    try {
      await _audioRecorder.stop();

      await _audioSubscription?.cancel();
      _audioSubscription = null;

      _finalizeCurrentStream();

      _eventController.add(const SpeechEvent(type: SpeechEventType.stopped));
    } catch (e) {
      _eventController.add(
        SpeechEvent(type: SpeechEventType.error, message: e.toString()),
      );
    }
  }

  // ==========================================================================
  // _ensureRecognizer
  // ==========================================================================
  //
  // Purpose:
  //   Creates and retains the sherpa-onnx OnlineRecognizer.
  //
  //   Model initialization is relatively expensive, so the recognizer is
  //   created only once and then reused for subsequent recognition sessions.
  //
  // ==========================================================================
  Future<void> _ensureRecognizer() async {
    if (_recognizer != null) {
      return;
    }

    if (!_bindingsInitialized) {
      sherpa.initBindings();
      _bindingsInitialized = true;
    }

    final modelFiles = await _modelManager.getInstalledFiles();

    final modelConfig = sherpa.OnlineModelConfig(
      transducer: sherpa.OnlineTransducerModelConfig(
        encoder: modelFiles.encoder,
        decoder: modelFiles.decoder,
        joiner: modelFiles.joiner,
      ),
      tokens: modelFiles.tokens,
      numThreads: 2,
      modelType: 'zipformer',
    );

    final recognizerConfig = sherpa.OnlineRecognizerConfig(
      model: modelConfig,
      decodingMethod: 'greedy_search',
      enableEndpoint: true,
    );

    _recognizer = sherpa.OnlineRecognizer(recognizerConfig);
  }

  // ==========================================================================
  // _processAudio
  // ==========================================================================
  //
  // Purpose:
  //   Processes one block of PCM16 microphone audio.
  //
  //   The audio is:
  //
  //       PCM16 bytes
  //           ↓
  //       Float32 samples
  //           ↓
  //       Sherpa OnlineStream
  //           ↓
  //       OnlineRecognizer
  //           ↓
  //       SpeechEvent
  //
  // ==========================================================================
  void _processAudio(Uint8List bytes) {
    if (!_listening || _recognizer == null || _stream == null) {
      return;
    }

    try {
      final samples = _pcm16ToFloat32(bytes);

      _stream!.acceptWaveform(samples: samples, sampleRate: _sampleRate);

      while (_recognizer!.isReady(_stream!)) {
        _recognizer!.decode(_stream!);
      }

      final text = _recognizer!.getResult(_stream!).text.trim();

      final isEndpoint = _recognizer!.isEndpoint(_stream!);

      if (isEndpoint) {
        if (text.isNotEmpty) {
          _eventController.add(
            SpeechEvent(
              type: SpeechEventType.result,
              text: text,
              isFinal: true,
            ),
          );
        }

        _recognizer!.reset(_stream!);
        _lastPartial = '';

        return;
      }

      if (text.isNotEmpty && text != _lastPartial) {
        _lastPartial = text;

        _eventController.add(
          SpeechEvent(type: SpeechEventType.result, text: text, isFinal: false),
        );
      }
    } catch (e) {
      _eventController.add(
        SpeechEvent(type: SpeechEventType.error, message: e.toString()),
      );
    }
  }

  // ==========================================================================
  // _finalizeCurrentStream
  // ==========================================================================
  //
  // Purpose:
  //   Gives Sherpa an opportunity to decode any audio remaining in its
  //   internal buffers when recognition is manually stopped.
  //
  // ==========================================================================
  void _finalizeCurrentStream() {
    final recognizer = _recognizer;
    final stream = _stream;

    if (recognizer == null || stream == null) {
      return;
    }

    try {
      stream.inputFinished();

      while (recognizer.isReady(stream)) {
        recognizer.decode(stream);
      }

      final text = recognizer.getResult(stream).text.trim();

      if (text.isNotEmpty) {
        _eventController.add(
          SpeechEvent(type: SpeechEventType.result, text: text, isFinal: true),
        );
      }
    } finally {
      stream.free();
      _stream = null;
      _lastPartial = '';
    }
  }

  // ==========================================================================
  // _handleAudioError
  // ==========================================================================
  //
  // Purpose:
  //   Converts errors originating in the microphone stream into the common
  //   SpeechEvent error representation.
  //
  // ==========================================================================
  void _handleAudioError(Object error, StackTrace stackTrace) {
    _eventController.add(
      SpeechEvent(type: SpeechEventType.error, message: error.toString()),
    );
  }

  // ==========================================================================
  // _pcm16ToFloat32
  // ==========================================================================
  //
  // Purpose:
  //   Converts little-endian signed 16-bit PCM microphone samples into
  //   normalized floating-point samples in the range approximately -1 to +1.
  //
  // ==========================================================================
  Float32List _pcm16ToFloat32(Uint8List bytes) {
    final sampleCount = bytes.lengthInBytes ~/ 2;

    final samples = Float32List(sampleCount);

    final data = ByteData.sublistView(bytes);

    for (var i = 0; i < sampleCount; i++) {
      final sample = data.getInt16(i * 2, Endian.little);

      samples[i] = sample / 32768.0;
    }

    return samples;
  }

  // ==========================================================================
  // _supportsLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether the currently bundled model supports the requested
  //   application language.
  //
  // ==========================================================================
  bool _supportsLanguage(String language) {
    return language == 'en-GB' || language == 'en-US';
  }

  // ==========================================================================
  // _validateLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Rejects recognition requests for languages not supported by the
  //   currently installed model.
  //
  // ==========================================================================
  void _validateLanguage(String language) {
    if (!_supportsLanguage(language)) {
      throw ArgumentError('Unsupported Sherpa language: $language');
    }
  }
}
