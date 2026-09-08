import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'model_download_event.dart';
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
//   The class has two completely separate event streams:
//
//       speechEvents
//           Recognition lifecycle, transcripts and recognition failures.
//
//       modelDownloadEvents
//           Model download lifecycle, progress and download failures.
//
//   Keeping these streams separate prevents model-management state from
//   becoming mixed with live speech-recognition state.
//
//   Microphone audio is captured as:
//
//       16 kHz
//       mono
//       signed 16-bit PCM
//
//   Audio is converted to normalized Float32 samples and passed directly to
//   a sherpa-onnx OnlineStream.
//
// ============================================================================
class SherpaSpeechEngine implements SpeechEngine {
  static const int _sampleRate = 16000;

  static bool _bindingsInitialized = false;

  final AudioRecorder _audioRecorder = AudioRecorder();

  final SherpaModelManager _modelManager = SherpaModelManager();

  final StreamController<SpeechEvent> _speechEventController =
      StreamController<SpeechEvent>.broadcast();

  final StreamController<ModelDownloadEvent> _modelDownloadEventController =
      StreamController<ModelDownloadEvent>.broadcast();

  sherpa.OnlineRecognizer? _recognizer;
  sherpa.OnlineStream? _stream;

  StreamSubscription<Uint8List>? _audioSubscription;

  bool _listening = false;

  String _lastPartial = '';

  // ==========================================================================
  // speechEvents
  // ==========================================================================
  //
  // Purpose:
  //   Provides speech-recognition events to the application.
  //
  // ==========================================================================
  @override
  Stream<SpeechEvent> get speechEvents => _speechEventController.stream;

  // ==========================================================================
  // modelDownloadEvents
  // ==========================================================================
  //
  // Purpose:
  //   Provides speech-model download events to the application.
  //
  // ==========================================================================
  @override
  Stream<ModelDownloadEvent> get modelDownloadEvents =>
      _modelDownloadEventController.stream;

  // ==========================================================================
  // isModelDownloaded
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a complete verified speech model is installed for the
  //   requested language.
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
  //   Downloads and transactionally installs the speech-recognition model.
  //
  //   Model-management events are emitted only through modelDownloadEvents.
  //
  //   The currently installed model is not deleted before downloading. The
  //   SherpaModelManager installs the replacement only after the complete
  //   staged model has passed validation.
  //
  // ==========================================================================
  @override
  Future<void> downloadModel(String language) async {
    if (!_supportsLanguage(language)) {
      _modelDownloadEventController.add(
        ModelDownloadEvent.failed(
          resultCode: ModelDownloadResultCode.unsupportedLanguage,
          message:
              'Speech model download is not supported '
              'for language $language.',
          downloaded: 0,
          total: 0,
        ),
      );

      return;
    }

    var lastDownloaded = 0;
    var lastTotal = 0;
    var startedEmitted = false;

    try {
      await _modelManager.download(
        onProgress: (downloaded, total) {
          lastDownloaded = downloaded;
          lastTotal = total;

          if (!startedEmitted) {
            startedEmitted = true;

            _modelDownloadEventController.add(
              ModelDownloadEvent.started(total: total),
            );
          }

          _modelDownloadEventController.add(
            ModelDownloadEvent.progress(downloaded: downloaded, total: total),
          );
        },
      );

      // A normally functioning download always reports progress. This is
      // retained as a defensive fallback should the model-manager contract
      // ever change.
      if (!startedEmitted) {
        _modelDownloadEventController.add(
          ModelDownloadEvent.started(total: lastTotal),
        );
      }

      _modelDownloadEventController.add(
        ModelDownloadEvent.completed(total: lastTotal),
      );
    } on SherpaModelException catch (e) {
      _modelDownloadEventController.add(
        ModelDownloadEvent.failed(
          resultCode: _modelDownloadResultCode(e.failure),
          message: e.message,
          downloaded: lastDownloaded,
          total: lastTotal,
        ),
      );
    } on FileSystemException catch (e) {
      _modelDownloadEventController.add(
        ModelDownloadEvent.failed(
          resultCode: ModelDownloadResultCode.installError,
          message:
              'The speech model could not be installed: '
              '${e.message}',
          downloaded: lastDownloaded,
          total: lastTotal,
        ),
      );
    } catch (e) {
      _modelDownloadEventController.add(
        ModelDownloadEvent.failed(
          resultCode: ModelDownloadResultCode.internalError,
          message: 'Unexpected model download error: $e',
          downloaded: lastDownloaded,
          total: lastTotal,
        ),
      );
    }
  }

  // ==========================================================================
  // startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Starts microphone capture and streaming speech recognition.
  //
  //   All outcomes are reported through speechEvents using explicit
  //   SpeechResultCode values.
  //
  // ==========================================================================
  @override
  Future<void> startRecognition(String language) async {
    if (_listening) {
      return;
    }

    if (!_supportsLanguage(language)) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.unsupportedLanguage,
          message:
              'Speech recognition is not supported '
              'for language $language.',
        ),
      );

      return;
    }

    // -----------------------------------------------------------------------
    // Create or recover the Sherpa recognizer.
    // -----------------------------------------------------------------------

    try {
      await _ensureRecognizer();
    } catch (e) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.recognizerError,
          message:
              'The speech recognizer could not be '
              'initialised: $e',
        ),
      );

      return;
    }

    // -----------------------------------------------------------------------
    // Check microphone permission.
    // -----------------------------------------------------------------------

    bool hasPermission;

    try {
      hasPermission = await _audioRecorder.hasPermission();
    } catch (e) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.audioInputError,
          message:
              'Unable to determine microphone '
              'permission: $e',
        ),
      );

      return;
    }

    if (!hasPermission) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.microphonePermissionDenied,
          message: 'Microphone permission was not granted.',
        ),
      );

      return;
    }

    // -----------------------------------------------------------------------
    // Configure and start microphone capture.
    // -----------------------------------------------------------------------

    try {
      const encoder = AudioEncoder.pcm16bits;

      final encoderSupported = await _audioRecorder.isEncoderSupported(encoder);

      if (!encoderSupported) {
        _speechEventController.add(
          SpeechEvent.failed(
            resultCode: SpeechResultCode.audioInputError,
            message:
                'PCM16 microphone streaming is not '
                'supported on this platform.',
          ),
        );

        return;
      }

      // Every recognition session gets a new Sherpa stream.
      _stream?.free();

      _stream = _recognizer!.createStream();

      _lastPartial = '';

      const config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _sampleRate,
        numChannels: 1,
      );

      final audioStream = await _audioRecorder.startStream(config);

      _audioSubscription = audioStream.listen(
        _processAudio,
        onError: _handleAudioError,
      );

      _listening = true;

      _speechEventController.add(SpeechEvent.started());
    } catch (e) {
      _listening = false;

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.audioInputError,
          message:
              'Microphone input could not be '
              'started: $e',
        ),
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

    // -----------------------------------------------------------------------
    // Stop audio capture.
    // -----------------------------------------------------------------------

    try {
      await _audioRecorder.stop();

      await _audioSubscription?.cancel();

      _audioSubscription = null;
    } catch (e) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.audioInputError,
          message:
              'Microphone input could not be '
              'stopped cleanly: $e',
        ),
      );
    }

    // -----------------------------------------------------------------------
    // Finalize any recognition data still buffered by Sherpa.
    // -----------------------------------------------------------------------

    try {
      _finalizeCurrentStream();
    } catch (e) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.recognizerError,
          message:
              'The speech recognizer could not be '
              'finalized cleanly: $e',
        ),
      );
    }

    _speechEventController.add(SpeechEvent.stopped());
  }

  // ==========================================================================
  // _ensureRecognizer
  // ==========================================================================
  //
  // Purpose:
  //   Creates and retains the sherpa-onnx OnlineRecognizer.
  //
  //   Model initialization is relatively expensive, so the recognizer is
  //   created once and reused for later recognition sessions.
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
  //   Processes one block of microphone PCM audio.
  //
  //   Pipeline:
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
          _speechEventController.add(
            SpeechEvent.result(text: text, isFinal: true),
          );
        }

        _recognizer!.reset(_stream!);

        _lastPartial = '';

        return;
      }

      if (text.isNotEmpty && text != _lastPartial) {
        _lastPartial = text;

        _speechEventController.add(
          SpeechEvent.result(text: text, isFinal: false),
        );
      }
    } catch (e) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.recognizerError,
          message:
              'Speech recognition failed while '
              'processing audio: $e',
        ),
      );
    }
  }

  // ==========================================================================
  // _finalizeCurrentStream
  // ==========================================================================
  //
  // Purpose:
  //   Gives Sherpa an opportunity to decode audio remaining in its internal
  //   buffers when recognition is manually stopped.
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

      if (text.isNotEmpty && text != _lastPartial) {
        _speechEventController.add(
          SpeechEvent.result(text: text, isFinal: true),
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
  //   Converts an asynchronous microphone-stream failure into an explicit
  //   speech-recognition result event.
  //
  // ==========================================================================
  void _handleAudioError(Object error, StackTrace stackTrace) {
    _speechEventController.add(
      SpeechEvent.failed(
        resultCode: SpeechResultCode.audioInputError,
        message: 'Microphone input stream failed: $error',
      ),
    );
  }

  // ==========================================================================
  // _pcm16ToFloat32
  // ==========================================================================
  //
  // Purpose:
  //   Converts little-endian signed 16-bit PCM samples into normalized
  //   floating-point samples in the approximate range -1.0 to +1.0.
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
  //   Reports whether the currently selected Sherpa model supports the
  //   requested application language.
  //
  // ==========================================================================
  bool _supportsLanguage(String language) {
    return language == 'en-GB' || language == 'en-US';
  }

  // ==========================================================================
  // _modelDownloadResultCode
  // ==========================================================================
  //
  // Purpose:
  //   Converts model-manager-specific failure categories into the
  //   platform-independent result codes exposed by SpeechEngine.
  //
  // ==========================================================================
  ModelDownloadResultCode _modelDownloadResultCode(SherpaModelFailure failure) {
    switch (failure) {
      case SherpaModelFailure.network:
        return ModelDownloadResultCode.networkError;

      case SherpaModelFailure.server:
        return ModelDownloadResultCode.serverError;

      case SherpaModelFailure.metadata:
        return ModelDownloadResultCode.metadataError;

      case SherpaModelFailure.integrity:
        return ModelDownloadResultCode.integrityError;

      case SherpaModelFailure.install:
        return ModelDownloadResultCode.installError;
    }
  }
}
