import 'dart:async';
import 'dart:convert';

import 'package:permission_handler/permission_handler.dart';
import 'package:vosk_flutter_service/vosk_flutter_service.dart';

import 'speech_engine.dart';
import 'speech_event.dart';

// ============================================================================
// VoskSpeechEngine
// ============================================================================
//
// Purpose:
//   Implements SpeechEngine directly in Dart using vosk_flutter_service.
//
//   This replaces the Auto Teleprompter application's custom:
//
//     • Flutter MethodChannel
//     • Flutter EventChannel
//     • MainActivity speech bridge
//     • GatedSpeechService.kt
//     • ModelManager.kt
//     • VoskModels.kt
//
//   The Flutter plugin still contains its own Android/native implementation,
//   but no application-specific Kotlin code is required.
//
// ============================================================================
class VoskSpeechEngine implements SpeechEngine {
  // --------------------------------------------------------------------------
  // Vosk configuration
  // --------------------------------------------------------------------------

  static const int _sampleRate = 16000;

  static const String _englishModelName = 'vosk-model-small-en-us-0.15';

  static const String _englishModelUrl =
      'https://alphacephei.com/vosk/models/'
      'vosk-model-small-en-us-0.15.zip';

  // --------------------------------------------------------------------------
  // Vosk objects
  // --------------------------------------------------------------------------

  final VoskFlutterPlugin _vosk = VoskFlutterPlugin.instance();

  final ModelLoader _modelLoader = ModelLoader();

  Model? _model;
  Recognizer? _recognizer;
  SpeechService? _speechService;

  // --------------------------------------------------------------------------
  // Recognition stream subscriptions
  // --------------------------------------------------------------------------

  StreamSubscription<String>? _partialSubscription;
  StreamSubscription<String>? _resultSubscription;

  // --------------------------------------------------------------------------
  // Application event stream
  // --------------------------------------------------------------------------

  final StreamController<SpeechEvent> _eventController =
      StreamController<SpeechEvent>.broadcast();

  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  bool _listening = false;
  String? _loadedModelName;

  // ==========================================================================
  // events
  // ==========================================================================
  //
  // Purpose:
  //   Exposes recognition, model and error events through the common
  //   SpeechEngine interface.
  //
  // ==========================================================================
  @override
  Stream<SpeechEvent> get events => _eventController.stream;

  // ==========================================================================
  // isModelDownloaded
  // ==========================================================================
  //
  // Purpose:
  //   Determines whether the Vosk model required for the requested language
  //   has already been downloaded and extracted into application storage.
  //
  // ==========================================================================
  @override
  Future<bool> isModelDownloaded(String language) async {
    final modelName = _modelNameForLanguage(language);

    return _modelLoader.isModelAlreadyLoaded(modelName);
  }

  // ==========================================================================
  // downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Downloads and extracts the Vosk model required for the selected
  //   language.
  //
  //   ModelLoader performs the network download and extraction itself.
  //
  //   At present ModelLoader does not expose byte-by-byte download progress,
  //   so this engine emits only start and completion progress events.
  //
  // ==========================================================================
  @override
  Future<void> downloadModel(String language) async {
    final modelName = _modelNameForLanguage(language);

    final modelUrl = _modelUrlForLanguage(language);

    try {
      _eventController.add(
        const SpeechEvent(
          type: SpeechEventType.downloadProgress,
          downloaded: 0,
          total: 1,
        ),
      );

      await _modelLoader.loadFromNetwork(modelUrl);

      final downloaded = await _modelLoader.isModelAlreadyLoaded(modelName);

      if (!downloaded) {
        throw StateError(
          'The Vosk model download completed '
          'but the model could not be found.',
        );
      }

      _eventController.add(
        const SpeechEvent(
          type: SpeechEventType.downloadProgress,
          downloaded: 1,
          total: 1,
        ),
      );
    } catch (error) {
      _emitError('Model download failed: $error');

      rethrow;
    }
  }

  // ==========================================================================
  // startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Starts continuous microphone recognition.
  //
  //   The method:
  //
  //     1. Requests microphone permission in Dart.
  //     2. Checks that the required model exists.
  //     3. Loads the Vosk model if necessary.
  //     4. Creates the Vosk recognizer.
  //     5. Creates the plugin SpeechService.
  //     6. Subscribes to partial and final recognition streams.
  //     7. Starts microphone recognition.
  //
  // ==========================================================================
  @override
  Future<void> startRecognition(String language) async {
    if (_listening) {
      return;
    }

    try {
      final permissionGranted = await _requestMicrophonePermission();

      if (!permissionGranted) {
        throw StateError('Microphone permission was denied.');
      }

      final modelName = _modelNameForLanguage(language);

      final downloaded = await _modelLoader.isModelAlreadyLoaded(modelName);

      if (!downloaded) {
        throw StateError('The speech model is not downloaded.');
      }

      await _ensureSpeechService(modelName);

      final service = _speechService;

      if (service == null) {
        throw StateError(
          'The Vosk speech service '
          'could not be created.',
        );
      }

      await service.start(
        onRecognitionError: (Object error) {
          _emitError('Speech recognition error: $error');
        },
      );

      _listening = true;

      _eventController.add(const SpeechEvent(type: SpeechEventType.started));
    } catch (error) {
      _emitError('Unable to start recognition: $error');

      rethrow;
    }
  }

  // ==========================================================================
  // stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops microphone recognition while retaining the loaded model and
  //   recognizer so that a subsequent start can be fast.
  //
  // ==========================================================================
  @override
  Future<void> stopRecognition() async {
    if (!_listening) {
      return;
    }

    try {
      await _speechService?.stop();
    } finally {
      _listening = false;

      _eventController.add(const SpeechEvent(type: SpeechEventType.stopped));
    }
  }

  // ==========================================================================
  // _ensureSpeechService
  // ==========================================================================
  //
  // Purpose:
  //   Lazily creates the Vosk Model, Recognizer and SpeechService required for
  //   microphone recognition.
  //
  //   Existing objects are reused when the same model is requested again.
  //
  // ==========================================================================
  Future<void> _ensureSpeechService(String modelName) async {
    if (_speechService != null && _loadedModelName == modelName) {
      return;
    }

    await _releaseSpeechObjects();

    final modelPath = await _modelLoader.modelPath(modelName);

    final model = await _vosk.createModel(modelPath);

    final recognizer = await _vosk.createRecognizer(
      model: model,
      sampleRate: _sampleRate,
    );

    final speechService = await _vosk.initSpeechService(recognizer);

    _model = model;
    _recognizer = recognizer;
    _speechService = speechService;
    _loadedModelName = modelName;

    _partialSubscription = speechService.onPartial().listen(
      _handlePartialResult,
      onError: (Object error) {
        _emitError(
          'Partial-result stream error: '
          '$error',
        );
      },
    );

    _resultSubscription = speechService.onResult().listen(
      _handleFinalResult,
      onError: (Object error) {
        _emitError('Result stream error: $error');
      },
    );
  }

  // ==========================================================================
  // _handlePartialResult
  // ==========================================================================
  //
  // Purpose:
  //   Converts the raw Vosk partial-result JSON into a SpeechEvent containing
  //   only the recognised text required by the rest of the application.
  //
  //   Example Vosk input:
  //
  //       {"partial":"this is a test"}
  //
  // ==========================================================================
  void _handlePartialResult(String json) {
    final text = _extractJsonText(json, 'partial');

    if (text.isEmpty) {
      return;
    }

    _eventController.add(
      SpeechEvent(type: SpeechEventType.result, text: text, isFinal: false),
    );
  }

  // ==========================================================================
  // _handleFinalResult
  // ==========================================================================
  //
  // Purpose:
  //   Converts a completed Vosk recognition result into the common
  //   SpeechEvent representation.
  //
  //   Example Vosk input:
  //
  //       {"text":"this is a test"}
  //
  // ==========================================================================
  void _handleFinalResult(String json) {
    final text = _extractJsonText(json, 'text');

    if (text.isEmpty) {
      return;
    }

    _eventController.add(
      SpeechEvent(type: SpeechEventType.result, text: text, isFinal: true),
    );
  }

  // ==========================================================================
  // _extractJsonText
  // ==========================================================================
  //
  // Purpose:
  //   Safely extracts a text field from the JSON strings returned by Vosk.
  //
  // ==========================================================================
  String _extractJsonText(String json, String field) {
    try {
      final decoded = jsonDecode(json);

      if (decoded is Map<String, dynamic>) {
        return decoded[field]?.toString().trim() ?? '';
      }
    } catch (_) {
      // Invalid recognition JSON is simply ignored.
    }

    return '';
  }

  // ==========================================================================
  // _requestMicrophonePermission
  // ==========================================================================
  //
  // Purpose:
  //   Handles Android/iOS microphone permission entirely from Dart.
  //
  // ==========================================================================
  Future<bool> _requestMicrophonePermission() async {
    var status = await Permission.microphone.status;

    if (status.isGranted) {
      return true;
    }

    status = await Permission.microphone.request();

    return status.isGranted;
  }

  // ==========================================================================
  // _modelNameForLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Maps application language identifiers to Vosk model names.
  //
  //   As in the existing Android implementation, en-GB and en-US currently
  //   use the same small US-English Vosk model.
  //
  // ==========================================================================
  String _modelNameForLanguage(String language) {
    switch (language) {
      case 'en-GB':
      case 'en-US':
        return _englishModelName;

      default:
        throw ArgumentError(
          'Unsupported recognition '
          'language: $language',
        );
    }
  }

  // ==========================================================================
  // _modelUrlForLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Returns the download URL associated with the selected speech model.
  //
  // ==========================================================================
  String _modelUrlForLanguage(String language) {
    switch (language) {
      case 'en-GB':
      case 'en-US':
        return _englishModelUrl;

      default:
        throw ArgumentError(
          'Unsupported recognition '
          'language: $language',
        );
    }
  }

  // ==========================================================================
  // _emitError
  // ==========================================================================
  //
  // Purpose:
  //   Converts an internal engine error into the application's common
  //   SpeechEvent format.
  //
  // ==========================================================================
  void _emitError(String message) {
    _eventController.add(
      SpeechEvent(type: SpeechEventType.error, message: message),
    );
  }

  // ==========================================================================
  // _releaseSpeechObjects
  // ==========================================================================
  //
  // Purpose:
  //   Releases stream subscriptions and the plugin SpeechService before
  //   changing recognition models.
  //
  // ==========================================================================
  Future<void> _releaseSpeechObjects() async {
    await _partialSubscription?.cancel();
    await _resultSubscription?.cancel();

    _partialSubscription = null;
    _resultSubscription = null;

    await _speechService?.dispose();
    _speechService = null;

    await _recognizer?.dispose();
    _recognizer = null;

    _model?.dispose();
    _model = null;

    _loadedModelName = null;
    _listening = false;
  }
}
