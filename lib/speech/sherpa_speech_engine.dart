import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;
import 'package:logging/logging.dart';

import 'model_download_event.dart';
import 'sherpa_bpe_vocab.dart';
import 'sherpa_model_manager.dart';
import 'teleprompter_speech_model_registry.dart';
import 'teleprompter_vad_model_manager.dart';
import 'speech_engine.dart';
import 'speech_event.dart';
import 'audio_input.dart';
import 'audio_input_health.dart';
import 'audio_capture_lifecycle.dart';
import 'record_audio_input.dart';
import 'teleprompter_audio_activity_meter.dart';
import 'teleprompter_vad_audio_adapter.dart';
import 'teleprompter_voice_activity_detector.dart';
import 'teleprompter_speech_activity_snapshot.dart';
import '../logging/logging_config.dart';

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
//   Microphone capture uses record's cross-platform input-device and effective
//   configuration APIs. The preferred capture rate is 16 kHz when supported.
//   If the platform adjusts the requested format, record reports the effective
//   sample rate and channel count. Multi-channel PCM16 input is downmixed to
//   mono before normalized Float32 samples are passed to a sherpa-onnx
//   OnlineStream. Sherpa is always told the effective capture rate.
//
// ============================================================================
class SherpaSpeechEngine implements SpeechEngine {
  static final Logger _logger = LoggingConfig.createLogger(
    'SherpaSpeechEngine',
  );

  static bool _bindingsInitialized = false;

  final AudioCaptureLifecycle _audioCapture;

  // Queue native capture transitions so Start/Stop/Dispose never overlap.
  Future<void> _lifecycleQueue = Future<void>.value();
  bool _disposeRequested = false;
  bool _disposed = false;
  bool _audioFailurePending = false;
  final _audioHealth = AudioInputHealthMonitor();
  final _audioHealthClock = Stopwatch();
  Timer? _audioHealthTimer;
  final _audioHealthEvents = StreamController<AudioInputHealth>.broadcast();
  Stream<AudioInputHealth> get audioHealthEvents => _audioHealthEvents.stream;
  AudioInputHealth _lastPublishedHealth = AudioInputHealth.inactive;

  void _publishAudioHealth() {
    final health = _audioHealth.health;
    if (health == _lastPublishedHealth || _audioHealthEvents.isClosed) {
      return;
    }
    _lastPublishedHealth = health;
    _logger.fine(
      'TP_AUDIO_HEALTH|session=$_timingSessionId|state=${health.name}',
    );
    _audioHealthEvents.add(health);
  }

  void _stopAudioHealth() {
    _audioHealthTimer?.cancel();
    _audioHealthTimer = null;
    _audioHealthClock.stop();
    _audioHealth.stop();
    _publishAudioHealth();
  }

  // Managers use model-specific filesystem paths and manifests. The
  // recognizer must never be reused for a different model identity.
  TeleprompterSpeechModel? _preparedModel;

  SherpaModelManager _managerForModel(TeleprompterSpeechModel model) =>
      SherpaModelManager(model: model);

  final TeleprompterVadModelManager _vadModelManager =
      TeleprompterVadModelManager();

  final StreamController<SpeechEvent> _speechEventController =
      StreamController<SpeechEvent>.broadcast();

  final StreamController<ModelDownloadEvent> _modelDownloadEventController =
      StreamController<ModelDownloadEvent>.broadcast();

  final StreamController<TeleprompterSpeechActivitySnapshot>
  _speechActivityController =
      StreamController<TeleprompterSpeechActivitySnapshot>.broadcast();

  @override
  Stream<TeleprompterSpeechActivitySnapshot> get speechActivitySnapshots =>
      _speechActivityController.stream;

  sherpa.OnlineRecognizer? _recognizer;
  sherpa.OnlineStream? _stream;

  bool _listening = false;

  String _lastPartial = '';

  final String _teleprompterScriptHotwords;

  // ==========================================================================
  // Constructor
  // ==========================================================================
  //
  // Purpose:
  //   Creates a Sherpa speech engine with optional contextual hotwords derived
  //   by the owning teleprompter session.
  //
  //   SherpaSpeechEngine receives only the completed hotword string. It does
  //   not inspect or otherwise depend on TeleprompterDocument.
  //
  // ==========================================================================
  SherpaSpeechEngine({
    String teleprompterScriptHotwords = '',
    AudioInput? audioInput,
  }) : _teleprompterScriptHotwords = teleprompterScriptHotwords.trim(),
       _audioCapture = AudioCaptureLifecycle(audioInput ?? RecordAudioInput());

  // ============================================================================
  // Speech startup timing diagnostics
  // ============================================================================
  //
  // Purpose:
  //   Records diagnostic timing information for each speech-recognition session.
  //
  //   These fields are diagnostic only and do not affect recognition behaviour.
  //
  // ============================================================================
  int _timingSessionId = 0;

  final Stopwatch _timingStopwatch = Stopwatch();

  bool _timingFirstAudioLogged = false;

  bool _timingFirstDecodeLogged = false;

  bool _timingFirstResultLogged = false;

  // Throttled capture-delivery telemetry (not voice activity detection).
  int _lastAudioActivityLogMs = -1000;
  int _audioFramesReceived = 0;
  final TeleprompterAudioActivityMeter _audioActivityMeter =
      TeleprompterAudioActivityMeter();
  final TeleprompterVadAudioAdapter _vadAudioAdapter =
      TeleprompterVadAudioAdapter();
  final TeleprompterVoiceActivityDetector _voiceActivityDetector =
      TeleprompterVoiceActivityDetector();

  // ============================================================================
  // _beginTimingSession
  // ============================================================================
  //
  // Purpose:
  //   Starts a new timing session when speech recognition is requested.
  //
  //   Each Start operation receives a monotonically increasing session number so
  //   timings from successive Start/Stop cycles can be compared easily.
  //
  // ============================================================================
  void _beginTimingSession() {
    _timingSessionId++;

    _timingStopwatch
      ..reset()
      ..start();

    _timingFirstAudioLogged = false;
    _timingFirstDecodeLogged = false;
    _timingFirstResultLogged = false;
    _lastAudioActivityLogMs = -1000;
    _audioFramesReceived = 0;
    _audioActivityMeter.reset();
    _vadAudioAdapter.reset();
    _voiceActivityDetector.reset();

    _logTiming('start_requested');
  }

  // ============================================================================
  // _logTiming
  // ============================================================================
  //
  // Purpose:
  //   Records one speech startup timing diagnostic.
  //
  //   Timing diagnostics use fine level and retain the TP_TIMING marker so
  //   they can be extracted easily from captured application logs.
  //
  // ============================================================================
  void _logTiming(String event, {String detail = ''}) {
    // Session zero precedes the first timing start; preserve the existing
    // diagnostic marker without needing an absent Stopwatch instance.
    final elapsedMilliseconds = _timingSessionId == 0
        ? -1
        : _timingStopwatch.elapsedMilliseconds;

    final detailText = detail.isEmpty ? '' : '|$detail';

    _logger.fine(
      'TP_TIMING'
      '|session=$_timingSessionId'
      '|event=$event'
      '|elapsed_ms=$elapsedMilliseconds'
      '$detailText',
    );
  }

  // ============================================================================
  // isPrepared
  // ============================================================================
  //
  // Purpose:
  //   Reports whether the recognizer has been initialized and is ready to start
  //   a recognition session.
  //
  // ============================================================================
  @override
  bool get isPrepared =>
      !_disposeRequested &&
      _recognizer != null &&
      _voiceActivityDetector.available;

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
    final model = TeleprompterSpeechModelRegistry.forLanguageTag(language);
    if (model == null) {
      return false;
    }

    return await _managerForModel(model).isInstalled() &&
        await _vadModelManager.isInstalled();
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
    final model = TeleprompterSpeechModelRegistry.forLanguageTag(language);
    if (model == null) {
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

    final modelManager = _managerForModel(model);
    var lastDownloaded = 0;
    var lastTotal = 0;
    var startedEmitted = false;

    try {
      final needsAsr = !await modelManager.isInstalled();
      final needsVad = !await _vadModelManager.isInstalled();
      final asrBytes = needsAsr ? modelManager.modelDownloadBytes : 0;
      final totalBytes =
          asrBytes + (needsVad ? TeleprompterVadModelManager.expectedSize : 0);

      void onResourceProgress(int downloaded) {
        lastDownloaded = downloaded;
        lastTotal = totalBytes;

        if (!startedEmitted) {
          startedEmitted = true;
          _modelDownloadEventController.add(
            ModelDownloadEvent.started(total: totalBytes),
          );
        }
        _modelDownloadEventController.add(
          ModelDownloadEvent.progress(
            downloaded: downloaded,
            total: totalBytes,
          ),
        );
      }

      if (needsAsr) {
        await modelManager.download(
          onProgress: (downloaded, _) => onResourceProgress(downloaded),
        );
      }
      if (needsVad) {
        await _vadModelManager.download(
          onProgress: (downloaded, _) =>
              onResourceProgress(asrBytes + downloaded),
        );
      }

      if (!startedEmitted) {
        _modelDownloadEventController.add(
          ModelDownloadEvent.started(total: totalBytes),
        );
      }
      _modelDownloadEventController.add(
        ModelDownloadEvent.completed(total: totalBytes),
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

  // ============================================================================
  // prepare
  // ============================================================================
  //
  // Purpose:
  //   Initializes the speech recognizer before recognition is requested.
  //
  //   Preparation loads the Sherpa bindings and recognition model and creates
  //   the persistent OnlineRecognizer.
  //
  //   Successful preparation is intentionally silent. The application only
  //   needs to know that the engine is ready.
  //
  //   Failures are reported through SpeechEvent as well as the returned result
  //   code.
  //
  // ============================================================================
  @override
  Future<SpeechResultCode> prepare(String language) {
    if (_disposeRequested) {
      return Future<SpeechResultCode>.value(SpeechResultCode.internalError);
    }
    // Preparation uses the same serialized resource lifecycle as start,
    // stop and dispose; disposal cannot overtake an in-flight prepare.
    return _enqueueLifecycle(() => _prepareInternal(language));
  }

  Future<SpeechResultCode> _prepareInternal(String language) async {
    final model = TeleprompterSpeechModelRegistry.forLanguageTag(language);
    if (model == null) {
      const resultCode = SpeechResultCode.unsupportedLanguage;

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: resultCode,
          message: 'Unsupported speech recognition language: $language',
        ),
      );

      return resultCode;
    }

    if (isPrepared && identical(_preparedModel, model)) {
      _logger.fine(
        'TP_TIMING'
        '|phase=prepare'
        '|event=recognizer_already_prepared',
      );

      return SpeechResultCode.ok;
    }

    final stopwatch = Stopwatch()..start();

    void logPreparationTiming(String event) {
      _logger.fine(
        'TP_TIMING'
        '|phase=prepare'
        '|event=$event'
        '|elapsed_ms=${stopwatch.elapsedMilliseconds}',
      );
    }

    logPreparationTiming('prepare_begin');

    try {
      if (_listening && !identical(_preparedModel, model)) {
        throw StateError('Cannot change speech model during recognition');
      }
      await _ensureRecognizer(model);

      // Speech following requires VAD as well as the recognizer.
      // A failed VAD setup must never report the engine as prepared.
      if (!await _voiceActivityDetector.prepare()) {
        throw StateError(
          'Required voice activity detector could not be initialized',
        );
      }
      _logger.fine('TP_VAD|event=prepared|available=true');

      logPreparationTiming('prepare_complete');

      stopwatch.stop();

      return SpeechResultCode.ok;
    } catch (error) {
      logPreparationTiming('prepare_failed');

      stopwatch.stop();

      const resultCode = SpeechResultCode.recognizerError;

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: resultCode,
          message: 'Failed to prepare speech recognizer: $error',
        ),
      );

      return resultCode;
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
  Future<void> startRecognition(String language) =>
      _enqueueLifecycle(() => _startRecognitionInternal(language));

  Future<void> _startRecognitionInternal(String language) async {
    if (_disposeRequested || _disposed) {
      return;
    }
    if (_listening) {
      return;
    }
    if (_audioCapture.releaseUnconfirmed) {
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.audioInputError,
          message: 'Previous microphone release could not be confirmed.',
        ),
      );
      return;
    }
    //Timing diagnostic
    _beginTimingSession();

    // Stop if it's an unsupported language
    final model = TeleprompterSpeechModelRegistry.forLanguageTag(language);
    if (model == null) {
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

    // Hold the prepared recognizer locally to avoid assertions on a
    // nullable engine-owned field when creating this session's stream.
    final recognizer = _recognizer;
    if (recognizer == null ||
        !_voiceActivityDetector.available ||
        !identical(_preparedModel, model)) {
      _logTiming('start_rejected_not_prepared');

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.internalError,
          message: 'Speech recognition requires a prepared recognizer and voice activity detector.',
        ),
      );

      return;
    }

    // Create a new Sherpa stream for every recognition session.
    try {
      _releaseCurrentStream();
      _stream = _teleprompterScriptHotwords.isEmpty
          ? recognizer.createStream()
          : recognizer.createStream(hotwords: _teleprompterScriptHotwords);

      _logger.fine(
        'TP_HOTWORDS'
        '|event=stream_created'
        '|source=teleprompter_script'
        '|score=2.0'
        '|hotwords=${_teleprompterScriptHotwords.isEmpty ? "<none>" : _audioLogValue(_teleprompterScriptHotwords)}',
      );
      _logTiming('recognition_stream_created');
      _lastPartial = '';

      // Set listening before capture starts so early microphone samples
      // cannot be dropped by _processAudio.
      _audioFailurePending = false;
      _listening = true;
      _audioHealthClock
        ..reset()
        ..start();
      _audioHealth.start(0);
      _publishAudioHealth();
      await _audioCapture.start(
        onAudio: _processAudio,
        onError: _handleAudioError,
      );
      _logTiming('microphone_start_end');
      _logTiming('audio_subscription_attached');
      if (_audioFailurePending || _disposeRequested) {
        return;
      }
      _audioHealthTimer = Timer.periodic(const Duration(milliseconds: 250), (
        _,
      ) {
        _audioHealth.tick(_audioHealthClock.elapsedMilliseconds);
        _publishAudioHealth();
      });
      _speechEventController.add(SpeechEvent.started());
      _logTiming('started_event_emitted');
    } on AudioInputException catch (e) {
      _logTiming('start_failed');
      _listening = false;
      _stopAudioHealth();
      await _cleanupFailedStart();
      _releaseCurrentStream();
      if (_disposeRequested) {
        return;
      }
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: e.failure == AudioInputFailure.permissionDenied
              ? SpeechResultCode.microphonePermissionDenied
              : SpeechResultCode.audioInputError,
          message: e.message,
        ),
      );
    } catch (e) {
      _logTiming('start_failed');
      _listening = false;
      _stopAudioHealth();
      await _cleanupFailedStart();
      _releaseCurrentStream();
      if (_disposeRequested) {
        return;
      }
      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.audioInputError,
          message: 'Microphone input could not be started: $e',
        ),
      );
    }
  }

  // ============================================================================
  // _audioLogValue
  // ============================================================================
  String _audioLogValue(String value) {
    return value
        .replaceAll('|', '/')
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ');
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
  Future<void> stopRecognition() => _enqueueLifecycle(() async {
    await _stopRecognitionInternal();
  });

  /// Used by presentation hosts that must positively acknowledge audio release.
  /// A failed stop remains uncertain until a later stop succeeds.
  Future<bool> stopRecognitionConfirmed() =>
      _enqueueLifecycle(() => _stopRecognitionInternal());

  Future<bool> _stopRecognitionInternal({bool emitStopped = true}) async {
    if (!_listening && _stream == null && !_audioCapture.releaseUnconfirmed) {
      return true;
    }

    _listening = false;
    _stopAudioHealth();

    // -----------------------------------------------------------------------
    // Stop audio capture.
    // -----------------------------------------------------------------------

    try {
      await _audioCapture.stop();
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

    if (emitStopped &&
        !_audioCapture.releaseUnconfirmed &&
        !_disposed &&
        !_disposeRequested) {
      _speechEventController.add(SpeechEvent.stopped());
    }
    return !_audioCapture.releaseUnconfirmed;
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
  Future<void> _ensureRecognizer(TeleprompterSpeechModel model) async {
    if (_recognizer != null && identical(_preparedModel, model)) {
      _logTiming('recognizer_reused');
      return;
    }

    // No recognition stream may survive a model change. Do not destroy the
    // known-working recognizer until the replacement model files are ready.
    final modelFiles = await _managerForModel(model).getInstalledFiles();
    final bpeVocabPath = await SherpaBpeVocab.ensureInstalled(model: model);

    _releaseCurrentStream();
    _recognizer?.free();
    _recognizer = null;
    _preparedModel = null;

    if (!_bindingsInitialized) {
      sherpa.initBindings();

      _bindingsInitialized = true;

      // Timing diagnostic
      _logTiming('bindings_initialized');
    }

    _logger.fine(
      'TP_HOTWORDS'
      '|event=bpe_vocab_ready'
      '|path=${_audioLogValue(bpeVocabPath)}',
    );

    // Timing diagnostic
    _logTiming('model_files_resolved');

    final modelConfig = sherpa.OnlineModelConfig(
      transducer: sherpa.OnlineTransducerModelConfig(
        encoder: modelFiles.encoder,
        decoder: modelFiles.decoder,
        joiner: modelFiles.joiner,
      ),
      tokens: modelFiles.tokens,
      numThreads: 2,
      debug: !kReleaseMode,
      modelType: model.modelType,
      modelingUnit: model.modelingUnit,
      bpeVocab: bpeVocabPath,
    );

    final recognizerConfig = sherpa.OnlineRecognizerConfig(
      model: modelConfig,
      decodingMethod: 'modified_beam_search',
      maxActivePaths: 8,
      hotwordsScore: 2.0,
      enableEndpoint: true,
    );

    _recognizer = sherpa.OnlineRecognizer(recognizerConfig);
    _preparedModel = model;

    // Timing diagnostic
    _logTiming('recognizer_created');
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
  void _processAudio(Uint8List bytes, AudioCaptureFormat format) {
    if (!_timingFirstAudioLogged) {
      _timingFirstAudioLogged = true;

      // Timing diagnostic
      _logTiming('first_audio', detail: 'bytes=${bytes.length}');
    }

    final recognizer = _recognizer;
    final stream = _stream;
    if (!_listening ||
        _audioFailurePending ||
        recognizer == null ||
        stream == null) {
      return;
    }

    _audioHealth.observe(
      bytes,
      sampleRate: format.sampleRate,
      channelCount: format.channelCount,
      nowMs: _audioHealthClock.elapsedMilliseconds,
    );
    _publishAudioHealth();
    try {
      final samples = format.channelCount > 1
          ? _pcm16InterleavedToMonoFloat32(
              bytes,
              channelCount: format.channelCount,
            )
          : _pcm16ToFloat32(bytes);

      // This is an RMS-based energy gate, not verified voice activity.
      _audioActivityMeter.observe(samples, sampleRate: format.sampleRate);
      if (!_voiceActivityDetector.available) {
        _handleVadFailure('Required voice activity detector is unavailable.');
        return;
      }
      try {
        // Sherpa ASR continues to receive the original-rate mono samples
        // below. Only Silero VAD needs 16 kHz audio.
        final vadSamples = _vadAudioAdapter.convert(
          samples,
          sampleRate: format.sampleRate,
        );
        _voiceActivityDetector.observe(
          vadSamples,
          captureSampleRate: TeleprompterVoiceActivityDetector.sampleRate,
          onTransition: (transition) {
            _logger.fine(
              'TP_VAD'
              '|event=${transition.speechDetected ? "speech_start" : "speech_end"}'
              '|session=$_timingSessionId'
              '|elapsed_ms=${(_timingSessionId == 0 ? -1 : _timingStopwatch.elapsedMilliseconds)}'
              '|audio_ms=${transition.audioMilliseconds}'
              '${transition.speechDurationMilliseconds == null ? "" : "|speech_duration_ms=${transition.speechDurationMilliseconds}"}',
            );
          },
        );
      } catch (error) {
        _handleVadFailure(
          'Voice activity detection input failed (capture rate: ${format.sampleRate} Hz): $error',
        );
        return;
      }
      _audioFramesReceived += samples.length;
      final audioElapsedMs = (_timingSessionId == 0
          ? -1
          : _timingStopwatch.elapsedMilliseconds);
      if (audioElapsedMs >= 0 &&
          audioElapsedMs - _lastAudioActivityLogMs >= 1000) {
        _lastAudioActivityLogMs = audioElapsedMs;
        _logger.fine(
          'TP_AUDIO_ACTIVITY'
          '|session=$_timingSessionId'
          '|elapsed_ms=$audioElapsedMs'
          '|frames=$_audioFramesReceived'
          '|sample_rate=${format.sampleRate}'
          '|channels=${format.channelCount}',
        );
        _logger.fine(
          'TP_VAD'
          '|session=$_timingSessionId'
          '|elapsed_ms=$audioElapsedMs'
          '|available=${_voiceActivityDetector.available}'
          '|speech_detected=${_voiceActivityDetector.speechDetected}'
          '|speech_ms=${_voiceActivityDetector.speechMilliseconds}'
          '|observed_ms=${_voiceActivityDetector.observedMilliseconds}',
        );
        if (_voiceActivityDetector.available &&
            !_speechActivityController.isClosed) {
          _speechActivityController.add(
            TeleprompterSpeechActivitySnapshot(
              observedMilliseconds: _voiceActivityDetector.observedMilliseconds,
              speechMilliseconds: _voiceActivityDetector.speechMilliseconds,
              sustainedSpeechMilliseconds:
                  _voiceActivityDetector.sustainedSpeechMilliseconds,
              speechDetected: _voiceActivityDetector.speechDetected,
              speechRunId: _voiceActivityDetector.speechRunId,
            ),
          );
        }
        _logger.fine(
          'TP_ENERGY_ACTIVITY'
          '|session=$_timingSessionId'
          '|elapsed_ms=$audioElapsedMs'
          '|rms=${_audioActivityMeter.lastRms.toStringAsFixed(4)}'
          '|above_threshold=${_audioActivityMeter.isAboveThreshold}'
          '|active_ms=${_audioActivityMeter.activeMilliseconds.toStringAsFixed(0)}'
          '|captured_ms=${_audioActivityMeter.capturedMilliseconds.toStringAsFixed(0)}'
          '|active_fraction=${_audioActivityMeter.activeFraction.toStringAsFixed(3)}'
          '|threshold_rms=${_audioActivityMeter.thresholdRms}',
        );
      }

      stream.acceptWaveform(samples: samples, sampleRate: format.sampleRate);

      while (recognizer.isReady(stream)) {
        if (!_timingFirstDecodeLogged) {
          _timingFirstDecodeLogged = true;

          // Timing diagnostic
          _logTiming('first_decode');
        }
        recognizer.decode(stream);
      }

      final text = recognizer.getResult(stream).text.trim();

      if (text.isNotEmpty && !_timingFirstResultLogged) {
        _timingFirstResultLogged = true;

        // Timing diagnostic
        _logTiming('first_non_empty_result');
      }

      final isEndpoint = recognizer.isEndpoint(stream);

      if (isEndpoint) {
        if (text.isNotEmpty) {
          _logger.fine(
            'TP_RECOGNITION'
            '|session=$_timingSessionId'
            '|elapsed_ms=${(_timingSessionId == 0 ? -1 : _timingStopwatch.elapsedMilliseconds)}'
            '|final=true'
            '|text=${_audioLogValue(text)}',
          );
          _speechEventController.add(
            SpeechEvent.result(text: text, isFinal: true),
          );
        }

        recognizer.reset(stream);

        _lastPartial = '';

        return;
      }

      if (text.isNotEmpty && text != _lastPartial) {
        _lastPartial = text;

        _logger.fine(
          'TP_RECOGNITION'
          '|session=$_timingSessionId'
          '|elapsed_ms=${(_timingSessionId == 0 ? -1 : _timingStopwatch.elapsedMilliseconds)}'
          '|final=false'
          '|text=${_audioLogValue(text)}',
        );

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
    if (stream == null) {
      return;
    }

    try {
      // A stream must always be released, even if the recognizer is absent.
      if (recognizer == null) {
        return;
      }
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
      _releaseCurrentStream();
    }

    // Timing diagnostic
    _logTiming('stop_completed');

    _timingStopwatch.stop();
  }

  // ==========================================================================
  // _releaseCurrentStream
  // ==========================================================================
  //
  // Releases this engine's current native stream at most once. Clear the
  // owned reference before calling native free() so a failed release cannot
  // cause disposal or a subsequent session to free the same stream again.
  //
  // ==========================================================================
  void _releaseCurrentStream() {
    final stream = _stream;
    _stream = null;
    _lastPartial = '';
    stream?.free();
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
    if (!_listening || _audioFailurePending || _disposeRequested) {
      return;
    }
    _audioFailurePending = true;
    unawaited(
      _enqueueLifecycle(() async {
        try {
          await _stopRecognitionInternal(emitStopped: false);
          if (!_disposed && !_disposeRequested) {
            _speechEventController.add(
              SpeechEvent.failed(
                resultCode: SpeechResultCode.audioInputError,
                message: 'Microphone input stream failed: $error',
              ),
            );
          }
        } finally {
          _audioFailurePending = false;
        }
      }),
    );
  }

  // VAD is required for speech following. Stop capture on any VAD failure
  // rather than silently continuing with unknown speech activity.
  void _handleVadFailure(String message) {
    if (!_listening || _audioFailurePending || _disposeRequested) {
      return;
    }
    _audioFailurePending = true;
    _logger.warning('TP_VAD|event=required_vad_failed|message=$message');
    unawaited(
      _enqueueLifecycle(() async {
        try {
          await _stopRecognitionInternal(emitStopped: false);
          if (!_disposed && !_disposeRequested) {
            _speechEventController.add(
              SpeechEvent.failed(
                resultCode: SpeechResultCode.recognizerError,
                message: message,
              ),
            );
          }
        } finally {
          _audioFailurePending = false;
        }
      }),
    );
  }

  // Preserve the original startup exception if cleanup also fails.
  Future<void> _cleanupFailedStart() async {
    try {
      await _audioCapture.stop();
    } catch (error) {
      _logger.warning('TP_AUDIO|event=start_cleanup_failed|error=$error');
    }
  }

  Future<T> _enqueueLifecycle<T>(Future<T> Function() action) {
    final completion = _lifecycleQueue.then((_) => action());
    // A failed operation must not prevent subsequent cleanup.
    _lifecycleQueue = completion.then<void>(
      (_) {},
      onError: (Object error, StackTrace trace) {
        _logger.warning(
          'TP_AUDIO|event=lifecycle_operation_failed|error=$error',
        );
      },
    );
    return completion;
  }

  @override
  Future<void> dispose() {
    if (_disposeRequested) {
      return _lifecycleQueue;
    }
    _disposeRequested = true;
    return _enqueueLifecycle(() async {
      if (_disposed) {
        return;
      }
      _disposed = true;
      try {
        await _stopRecognitionInternal(emitStopped: false);
      } finally {
        try {
          await _audioCapture.dispose();
        } finally {
          _releaseCurrentStream();
          _recognizer?.free();
          _recognizer = null;
          _preparedModel = null;
          _voiceActivityDetector.dispose();
          _timingStopwatch.stop();
          await _speechEventController.close();
          _stopAudioHealth();
          await _audioHealthEvents.close();
          await _speechActivityController.close();
          await _modelDownloadEventController.close();
        }
      }
    });
  }

  // ==========================================================================
  // _pcm16InterleavedToMonoFloat32
  // ==========================================================================
  //
  // Purpose:
  //   Converts interleaved little-endian multi-channel PCM16:
  //
  //       C0F0, C1F0, ... CnF0, C0F1, C1F1, ... CnF1, ...
  //
  //   into a mono Float32 stream for Sherpa by averaging all channels in each
  //   frame. Conversion to floating point occurs before summing so signed
  //   16-bit values cannot overflow during the downmix.
  //
  // ==========================================================================
  Float32List _pcm16InterleavedToMonoFloat32(
    Uint8List bytes, {
    required int channelCount,
  }) {
    if (channelCount <= 1) {
      return _pcm16ToFloat32(bytes);
    }

    const bytesPerSample = 2;
    final bytesPerFrame = bytesPerSample * channelCount;
    final frameCount = bytes.lengthInBytes ~/ bytesPerFrame;
    final samples = Float32List(frameCount);
    final data = ByteData.sublistView(bytes);

    for (var frame = 0; frame < frameCount; frame++) {
      final frameOffset = frame * bytesPerFrame;
      var sum = 0.0;

      for (var channel = 0; channel < channelCount; channel++) {
        final sampleOffset = frameOffset + (channel * bytesPerSample);
        sum += data.getInt16(sampleOffset, Endian.little) / 32768.0;
      }

      samples[frame] = sum / channelCount;
    }

    return samples;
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
