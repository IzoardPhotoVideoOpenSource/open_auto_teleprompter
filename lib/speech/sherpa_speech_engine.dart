import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;
import 'package:logging/logging.dart';

import 'model_download_event.dart';
import 'sherpa_bpe_vocab.dart';
import 'sherpa_model_manager.dart';
import 'speech_engine.dart';
import 'speech_event.dart';
import '../logging/logging_config.dart';
import 'android_audio_input_capabilities.dart';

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
//   Microphone capture follows the capabilities of the selected input device.
//   The preferred capture rate is 16 kHz when supported. Multi-channel PCM16
//   input is downmixed to mono before normalized Float32 samples are passed to
//   a sherpa-onnx OnlineStream. Sherpa is always told the actual capture rate.
//
// ============================================================================
class SherpaSpeechEngine implements SpeechEngine {
  static final Logger _logger = LoggingConfig.createLogger(
    'SherpaSpeechEngine',
  );

  static const int _preferredInputSampleRate = 16000;

  static bool _bindingsInitialized = false;

  final AudioRecorder _audioRecorder = AudioRecorder();

  final AndroidAudioInputCapabilities _androidAudioInputCapabilities =
      AndroidAudioInputCapabilities();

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

  int _activeInputSampleRate = _preferredInputSampleRate;
  int _activeInputChannelCount = 1;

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
  SherpaSpeechEngine({String teleprompterScriptHotwords = ''})
    : _teleprompterScriptHotwords = teleprompterScriptHotwords.trim();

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

  Stopwatch? _timingStopwatch;

  bool _timingFirstAudioLogged = false;

  bool _timingFirstDecodeLogged = false;

  bool _timingFirstResultLogged = false;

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

    _timingStopwatch = Stopwatch()..start();

    _timingFirstAudioLogged = false;
    _timingFirstDecodeLogged = false;
    _timingFirstResultLogged = false;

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
    final elapsedMilliseconds = _timingStopwatch?.elapsedMilliseconds ?? -1;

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
  bool get isPrepared => _recognizer != null;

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
  Future<SpeechResultCode> prepare(String language) async {
    if (!_supportsLanguage(language)) {
      const resultCode = SpeechResultCode.unsupportedLanguage;

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: resultCode,
          message: 'Unsupported speech recognition language: $language',
        ),
      );

      return resultCode;
    }

    if (_recognizer != null) {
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
      await _ensureRecognizer();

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
  Future<void> startRecognition(String language) async {
    if (_listening) {
      return;
    }
    //Timing diagnostic
    _beginTimingSession();

    // Stop if it's an unsupported language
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

    // Stop if we don't have a recognizer ready
    if (_recognizer == null) {
      _logTiming('start_rejected_not_prepared');

      _speechEventController.add(
        SpeechEvent.failed(
          resultCode: SpeechResultCode.internalError,
          message:
              'Speech recognition was started before the engine was prepared.',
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

      _stream = _teleprompterScriptHotwords.isEmpty
          ? _recognizer!.createStream()
          : _recognizer!.createStream(hotwords: _teleprompterScriptHotwords);

      _logger.fine(
        'TP_HOTWORDS'
        '|event=stream_created'
        '|source=teleprompter_script'
        '|score=2.0'
        '|hotwords=${_teleprompterScriptHotwords.isEmpty ? "<none>" : _audioLogValue(_teleprompterScriptHotwords)}',
      );

      //Timing diagnostic
      _logTiming('recognition_stream_created');

      _lastPartial = '';

      final inputDevice = await _selectPreferredInputDevice();

      _activeInputSampleRate = _selectInputSampleRate(inputDevice);
      _activeInputChannelCount = await _selectInputChannelCount(inputDevice);

      _logger.fine(
        'TP_AUDIO'
        '|event=capture_config'
        '|sample_rate=$_activeInputSampleRate'
        '|preferred_sample_rate=$_preferredInputSampleRate'
        '|channel_count=$_activeInputChannelCount',
      );

      final config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _activeInputSampleRate,
        numChannels: _activeInputChannelCount,
        device: inputDevice,
      );

      final audioStream = await _audioRecorder.startStream(config);

      //Timing diagnostic
      _logTiming('microphone_start_end');

      _audioSubscription = audioStream.listen(
        _processAudio,
        onError: _handleAudioError,
      );

      //Timing diagnostic
      _logTiming('audio_subscription_attached');

      _listening = true;

      _speechEventController.add(SpeechEvent.started());

      //Timing diagnostic
      _logTiming('started_event_emitted');
    } catch (e) {
      //Timing diagnostic
      _logTiming('start_failed');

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
  // _selectPreferredInputDevice
  // ==========================================================================
  //
  // Purpose:
  //   Enumerates recording inputs immediately before each recognition session
  //   and, on Android, prefers an explicitly connected external microphone.
  //
  //   Device transport type is authoritative when available. USB is preferred
  //   first, followed by wired-headset and line-in devices. A label/id fallback
  //   is retained for Android implementations that expose an external device
  //   with an unknown transport type.
  //
  //   If no suitable external input is found, null is returned so the record
  //   package retains its normal platform-default input.
  //
  // ==========================================================================
  Future<InputDevice?> _selectPreferredInputDevice() async {
    List<InputDevice> inputDevices;

    try {
      inputDevices = await _audioRecorder.listInputDevices();
    } catch (error) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_device_list_failed'
        '|error=${_audioLogValue(error.toString())}',
      );

      return null;
    }

    _logger.fine(
      'TP_AUDIO'
      '|event=input_devices'
      '|count=${inputDevices.length}',
    );

    for (var index = 0; index < inputDevices.length; index++) {
      final device = inputDevices[index];

      _logger.fine(
        'TP_AUDIO'
        '|event=input_device'
        '|index=$index'
        '|type=${device.type.name}'
        '|id=${_audioLogValue(device.id)}'
        '|label=${_audioLogValue(device.label)}'
        '|sample_rates=${device.sampleRates.join(",")}',
      );
    }

    if (!Platform.isAndroid) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_selected'
        '|mode=platform_default'
        '|reason=non_android',
      );

      return null;
    }

    final preferredDevice =
        _firstInputDeviceOfType(inputDevices, InputDeviceType.usb) ??
        _firstInputDeviceOfType(inputDevices, InputDeviceType.wiredHeadset) ??
        _firstInputDeviceOfType(inputDevices, InputDeviceType.lineIn) ??
        _firstMatchingInputDevice(inputDevices, const <String>[
          'dji',
          'usb',
          'external',
          'wired',
        ]);

    if (preferredDevice == null) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_selected'
        '|mode=platform_default'
        '|reason=no_external_input',
      );

      return null;
    }

    _logger.fine(
      'TP_AUDIO'
      '|event=input_selected'
      '|mode=explicit_external'
      '|type=${preferredDevice.type.name}'
      '|id=${_audioLogValue(preferredDevice.id)}'
      '|label=${_audioLogValue(preferredDevice.label)}'
      '|sample_rates=${preferredDevice.sampleRates.join(",")}',
    );

    return preferredDevice;
  }

  // ==========================================================================
  // _selectInputSampleRate
  // ==========================================================================
  //
  // Purpose:
  //   Chooses the PCM capture sample rate for the selected input device.
  //
  //   16 kHz remains the preferred rate because it matches the Sherpa speech
  //   model. If the selected device does not advertise 16 kHz, use the lowest
  //   supported rate above it. If only lower rates are available, use the
  //   highest supported rate.
  //
  //   A null device means Android will choose the platform-default input, for
  //   which the preferred 16 kHz rate continues to be requested.
  //
  // ==========================================================================
  int _selectInputSampleRate(InputDevice? inputDevice) {
    if (inputDevice == null || inputDevice.sampleRates.isEmpty) {
      return _preferredInputSampleRate;
    }

    if (inputDevice.sampleRates.contains(_preferredInputSampleRate)) {
      return _preferredInputSampleRate;
    }

    final rates = inputDevice.sampleRates.toList()..sort();

    for (final rate in rates) {
      if (rate > _preferredInputSampleRate) {
        return rate;
      }
    }

    return rates.last;
  }

  // ==========================================================================
  // _selectInputChannelCount
  // ==========================================================================
  //
  // Purpose:
  //   Chooses the capture channel count for the selected input device.
  //
  //   On Android, the exact AudioDeviceInfo identified by record's InputDevice
  //   ID is queried through a platform channel. Mono is preferred when the
  //   device advertises it. Otherwise the smallest advertised positive channel
  //   count is used and the resulting interleaved PCM is downmixed to mono
  //   before being passed to Sherpa.
  //
  //   If Android cannot provide capability information, mono is retained as the
  //   conservative fallback. Other platforms continue to use mono.
  //
  // ==========================================================================
  Future<int> _selectInputChannelCount(InputDevice? inputDevice) async {
    if (!Platform.isAndroid || inputDevice == null) {
      return 1;
    }

    try {
      final capabilities = await _androidAudioInputCapabilities.getDevice(
        inputDevice.id,
      );

      if (capabilities == null) {
        _logger.fine(
          'TP_AUDIO'
          '|event=input_capabilities_unavailable'
          '|id=${_audioLogValue(inputDevice.id)}'
          '|fallback_channel_count=1',
        );

        return 1;
      }

      _logger.fine(
        'TP_AUDIO'
        '|event=input_capabilities'
        '|id=${_audioLogValue(inputDevice.id)}'
        '|product=${_audioLogValue(capabilities.productName)}'
        '|channel_counts=${capabilities.channelCounts.join(",")}'
        '|native_sample_rates=${capabilities.sampleRates.join(",")}',
      );

      final channelCounts =
          capabilities.channelCounts
              .where((channelCount) => channelCount > 0)
              .toSet()
              .toList()
            ..sort();

      if (channelCounts.contains(1)) {
        return 1;
      }

      if (channelCounts.isNotEmpty) {
        return channelCounts.first;
      }

      _logger.fine(
        'TP_AUDIO'
        '|event=input_channel_counts_empty'
        '|id=${_audioLogValue(inputDevice.id)}'
        '|fallback_channel_count=1',
      );

      return 1;
    } catch (error) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_capability_query_failed'
        '|id=${_audioLogValue(inputDevice.id)}'
        '|error=${_audioLogValue(error.toString())}'
        '|fallback_channel_count=1',
      );

      return 1;
    }
  }

  // ==========================================================================
  // _firstInputDeviceOfType
  // ==========================================================================
  //
  // Purpose:
  //   Returns the first available recording input with the requested transport
  //   type.
  //
  // ==========================================================================
  InputDevice? _firstInputDeviceOfType(
    List<InputDevice> inputDevices,
    InputDeviceType type,
  ) {
    for (final device in inputDevices) {
      if (device.type == type) {
        return device;
      }
    }

    return null;
  }

  // ==========================================================================
  // _firstMatchingInputDevice
  // ==========================================================================
  //
  // Purpose:
  //   Provides a defensive fallback for devices whose platform transport type
  //   is reported as unknown but whose label or identifier still clearly
  //   identifies an external recording input.
  //
  // ==========================================================================
  InputDevice? _firstMatchingInputDevice(
    List<InputDevice> inputDevices,
    List<String> searchTerms,
  ) {
    for (final device in inputDevices) {
      final searchableText = '${device.label} ${device.id}'.toLowerCase();

      for (final searchTerm in searchTerms) {
        if (searchableText.contains(searchTerm)) {
          return device;
        }
      }
    }

    return null;
  }

  // ==========================================================================
  // _audioLogValue
  // ==========================================================================
  //
  // Purpose:
  //   Sanitizes free-form audio-device text so one diagnostic value cannot
  //   accidentally break the pipe-delimited TP_AUDIO log format.
  //
  // ==========================================================================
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
      // Timing diagnostic
      _logTiming('recognizer_reused');

      return;
    }

    if (!_bindingsInitialized) {
      sherpa.initBindings();

      _bindingsInitialized = true;

      // Timing diagnostic
      _logTiming('bindings_initialized');
    }

    final modelFiles = await _modelManager.getInstalledFiles();

    final bpeVocabPath = await SherpaBpeVocab.ensureInstalled();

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
      modelType: 'zipformer',
      modelingUnit: 'bpe',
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
  void _processAudio(Uint8List bytes) {
    if (!_timingFirstAudioLogged) {
      _timingFirstAudioLogged = true;

      // Timing diagnostic
      _logTiming('first_audio', detail: 'bytes=${bytes.length}');
    }

    if (!_listening || _recognizer == null || _stream == null) {
      return;
    }

    try {
      final samples = _activeInputChannelCount > 1
          ? _pcm16InterleavedToMonoFloat32(
              bytes,
              channelCount: _activeInputChannelCount,
            )
          : _pcm16ToFloat32(bytes);

      _stream!.acceptWaveform(
        samples: samples,
        sampleRate: _activeInputSampleRate,
      );

      while (_recognizer!.isReady(_stream!)) {
        if (!_timingFirstDecodeLogged) {
          _timingFirstDecodeLogged = true;

          // Timing diagnostic
          _logTiming('first_decode');
        }
        _recognizer!.decode(_stream!);
      }

      final text = _recognizer!.getResult(_stream!).text.trim();

      if (text.isNotEmpty && !_timingFirstResultLogged) {
        _timingFirstResultLogged = true;

        // Timing diagnostic
        _logTiming('first_non_empty_result');
      }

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

    // Timing diagnostic
    _logTiming('stop_completed');

    _timingStopwatch?.stop();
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
