import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import 'logging/logging_config.dart';
import 'matching/script_matcher.dart';
import 'models/teleprompter_document.dart';
import 'parsing/script_parser.dart';
import 'speech/model_download_event.dart';
import 'speech/sherpa_speech_engine.dart';
import 'speech/speech_engine.dart';
import 'speech/speech_event.dart';
import 'teleprompter/teleprompter_view.dart';

// ============================================================================
// main
// ============================================================================
//
// Purpose:
//   Application entry point.
//
// ============================================================================
void main() {
  runApp(const AutoTeleprompterApp());
}

// ============================================================================
// AutoTeleprompterApp
// ============================================================================
//
// Purpose:
//   Defines the root Flutter application.
//
// ============================================================================
class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the application-level Material configuration.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Teleprompter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: const TeleprompterScreen(),
    );
  }
}

// ============================================================================
// TeleprompterScreen
// ============================================================================
//
// Purpose:
//   Hosts the current teleprompter development and diagnostic interface.
//
//   This screen currently coordinates:
//
//       • TeleprompterDocument
//       • ScriptMatcher
//       • speech recognition
//       • speech-model management
//       • TeleprompterView
//
//   The document is owned directly by this application layer. ScriptMatcher
//   receives a reference to the document and performs matching only.
//
// ============================================================================
class TeleprompterScreen extends StatefulWidget {
  const TeleprompterScreen({super.key});

  @override
  State<TeleprompterScreen> createState() => _TeleprompterScreenState();
}

// ============================================================================
// _TeleprompterScreenState
// ============================================================================
//
// Purpose:
//   Maintains the runtime state of the current teleprompter screen.
//
// ============================================================================
class _TeleprompterScreenState extends State<TeleprompterScreen> {
  static final Logger _logger = LoggingConfig.createLogger(
    'TeleprompterScreen',
  );

  static const String _language = 'en-GB';

  static const String _testScript =
      'This is a test of the auto teleprompter.\n'
      'The words should follow me as I speak.\n'
      '\n'
      ':::stage\n'
      'Pause briefly and look directly at the camera.\n'
      ':::\n'
      '\n'
      'I am now testing native voice controlled prompting.\n'
      'The matcher should keep track of my position in the script.';

  final SpeechEngine _speechEngine = SherpaSpeechEngine();

  late final TeleprompterDocument _document;

  late final ScriptMatcher _matcher;

  StreamSubscription<SpeechEvent>? _speechEventSubscription;

  StreamSubscription<ModelDownloadEvent>? _modelDownloadEventSubscription;

  bool _modelInstalled = false;

  bool _modelDownloadInProgress = false;

  bool _speechEngineReady = false;

  bool _speechEnginePreparing = false;

  bool _recognitionRunning = false;

  int _downloadedBytes = 0;

  int _downloadTotalBytes = 0;

  String _partialResult = '';

  String _finalResult = '';

  int _matchedWordIndex = -1;

  String _matchedWord = '';

  SpeechResultCode _speechResultCode = SpeechResultCode.ok;

  String _speechMessage = '';

  ModelDownloadResultCode _modelDownloadResultCode = ModelDownloadResultCode.ok;

  String _modelDownloadMessage = '';

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Builds the initial TeleprompterDocument, creates its ScriptMatcher,
  //   subscribes to speech/model event streams, and checks model availability.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    final parser = ScriptParser();

    _document = parser.parse(_testScript);

    _matcher = ScriptMatcher(document: _document);

    _speechEventSubscription = _speechEngine.speechEvents.listen(
      _handleSpeechEvent,
    );

    _modelDownloadEventSubscription = _speechEngine.modelDownloadEvents.listen(
      _handleModelDownloadEvent,
    );

    unawaited(_checkModelInstallation());
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Releases stream subscriptions when the screen is destroyed.
  //
  // ==========================================================================
  @override
  void dispose() {
    unawaited(_speechEventSubscription?.cancel());

    unawaited(_modelDownloadEventSubscription?.cancel());

    super.dispose();
  }

  // ============================================================================
  // _checkModelInstallation
  // ============================================================================
  //
  // Purpose:
  //   Checks speech-model availability and silently prepares the recognition
  //   engine when the model is already installed.
  //
  // ============================================================================
  Future<void> _checkModelInstallation() async {
    final installed = await _speechEngine.isModelDownloaded(_language);

    if (!mounted) {
      return;
    }

    setState(() {
      _modelInstalled = installed;

      if (!installed) {
        _speechEngineReady = false;
      }
    });

    if (installed) {
      await _prepareSpeechEngine();
    }
  }

  // ============================================================================
  // _prepareSpeechEngine
  // ============================================================================
  //
  // Purpose:
  //   Silently prepares the speech engine once its model is available.
  //
  //   Preparation is an application prerequisite rather than a user-visible
  //   activity. The Start control remains disabled until preparation succeeds.
  //
  // ============================================================================
  Future<void> _prepareSpeechEngine() async {
    if (!_modelInstalled || _speechEnginePreparing || _speechEngineReady) {
      return;
    }

    setState(() {
      _speechEnginePreparing = true;
    });

    final resultCode = await _speechEngine.prepare(_language);

    if (!mounted) {
      return;
    }

    setState(() {
      _speechEnginePreparing = false;

      _speechEngineReady = resultCode == SpeechResultCode.ok;
    });
  }

  // ==========================================================================
  // _downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Starts downloading the speech-recognition model.
  //
  //   Result state is driven by ModelDownloadEvent rather than exceptions
  //   returned to this UI layer.
  //
  // ==========================================================================
  Future<void> _downloadModel() async {
    if (_modelDownloadInProgress) {
      return;
    }

    setState(() {
      _modelDownloadInProgress = true;

      _downloadedBytes = 0;
      _downloadTotalBytes = 0;

      _modelDownloadResultCode = ModelDownloadResultCode.ok;

      _modelDownloadMessage = '';
    });

    await _speechEngine.downloadModel(_language);
  }

  // ==========================================================================
  // _redownloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Requests a fresh verified copy of the currently installed model.
  //
  //   The existing verified model is deliberately NOT deleted first.
  //   Transactional installation in SherpaModelManager ensures it is retained
  //   if the replacement download fails.
  //
  // ==========================================================================
  Future<void> _redownloadModel() async {
    await _downloadModel();
  }

  // ==========================================================================
  // _startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Resets matcher/diagnostic state and starts speech recognition.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    if (_recognitionRunning) {
      return;
    }

    _matcher.reset();

    setState(() {
      _partialResult = '';
      _finalResult = '';

      _matchedWordIndex = -1;
      _matchedWord = '';

      _speechResultCode = SpeechResultCode.ok;

      _speechMessage = '';
    });

    await _speechEngine.startRecognition(_language);
  }

  // ==========================================================================
  // _stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops the active speech-recognition session.
  //
  // ==========================================================================
  Future<void> _stopRecognition() async {
    await _speechEngine.stopRecognition();
  }

  // ==========================================================================
  // _handleSpeechEvent
  // ==========================================================================
  //
  // Purpose:
  //   Processes speech-engine lifecycle, recognition and failure events.
  //
  //   Recognition text is passed to ScriptMatcher. Document content itself is
  //   never obtained through the matcher.
  //
  // ==========================================================================
  void _handleSpeechEvent(SpeechEvent event) {
    if (!mounted) {
      return;
    }

    switch (event.type) {
      case SpeechEventType.started:
        setState(() {
          _recognitionRunning = true;

          _speechResultCode = event.resultCode;

          _speechMessage = event.message;
        });

        break;

      case SpeechEventType.stopped:
        setState(() {
          _recognitionRunning = false;

          _speechResultCode = event.resultCode;

          _speechMessage = event.message;
        });

        break;

      case SpeechEventType.result:
        final previousWordIndex = _matcher.currentWordIndex;

        final matchResult = _matcher.processTranscript(
          event.text,
          isFinal: event.isFinal,
        );

        _logger.d(
          'TP_MATCH'
          '|final=${event.isFinal}'
          '|previous=$previousWordIndex'
          '|matched=${matchResult.matched}'
          '|result_index=${matchResult.index}'
          '|words_used=${matchResult.wordsUsed}'
          '|current=${_matcher.currentWordIndex}'
          '|word=${_matcher.currentWord ?? ''}'
          '|text=${event.text}',
        );

        setState(() {
          _speechResultCode = event.resultCode;

          _speechMessage = event.message;

          if (event.isFinal) {
            _finalResult = event.text;

            _partialResult = '';
          } else {
            _partialResult = event.text;
          }

          if (matchResult.matched) {
            _matchedWordIndex = matchResult.index;

            _matchedWord = _document.wordAt(matchResult.index) ?? '';
          }
        });

        break;

      case SpeechEventType.failed:
        setState(() {
          _recognitionRunning = false;

          _speechResultCode = event.resultCode;

          _speechMessage = _speechUserMessage(event);
        });

        break;
    }
  }

  // ==========================================================================
  // _handleModelDownloadEvent
  // ==========================================================================
  //
  // Purpose:
  //   Processes model-download lifecycle, progress and failure events.
  //
  // ==========================================================================
  void _handleModelDownloadEvent(ModelDownloadEvent event) {
    if (!mounted) {
      return;
    }

    switch (event.type) {
      case ModelDownloadEventType.started:
        setState(() {
          _modelDownloadInProgress = true;

          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;
        });

        break;

      case ModelDownloadEventType.progress:
        setState(() {
          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;
        });

        break;

      case ModelDownloadEventType.completed:
        setState(() {
          _modelDownloadInProgress = false;

          _modelInstalled = true;

          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;
        });

        //Start preparing the speech engine with this model
        unawaited(_prepareSpeechEngine());

        break;

      case ModelDownloadEventType.failed:
        unawaited(_handleModelDownloadFailure(event));

        break;
    }
  }

  // ==========================================================================
  // _handleModelDownloadFailure
  // ==========================================================================
  //
  // Purpose:
  //   Handles a failed model download and re-checks whether a previous verified
  //   model remains installed.
  //
  //   This is important for transactional re-downloads: failure of the new
  //   download must not imply that the existing model has been lost.
  //
  // ==========================================================================
  Future<void> _handleModelDownloadFailure(ModelDownloadEvent event) async {
    final existingModelStillInstalled = await _speechEngine.isModelDownloaded(
      _language,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _modelDownloadInProgress = false;

      _modelInstalled = existingModelStillInstalled;

      _downloadedBytes = event.downloaded;

      _downloadTotalBytes = event.total;

      _modelDownloadResultCode = event.resultCode;

      _modelDownloadMessage = _modelDownloadUserMessage(
        event,
        existingModelStillInstalled: existingModelStillInstalled,
      );
    });
  }

  // ==========================================================================
  // _modelDownloadUserMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts model-download result codes into useful user-facing guidance.
  //
  // ==========================================================================
  String _modelDownloadUserMessage(
    ModelDownloadEvent event, {
    required bool existingModelStillInstalled,
  }) {
    switch (event.resultCode) {
      case ModelDownloadResultCode.ok:
        return event.message;

      case ModelDownloadResultCode.unsupportedLanguage:
        return 'No speech model is available for the selected language.';

      case ModelDownloadResultCode.networkError:
        return 'The speech model could not be downloaded. '
            'Check your internet connection and try again.';

      case ModelDownloadResultCode.serverError:
        return 'The speech-model server returned an error. '
            'Please try again.';

      case ModelDownloadResultCode.metadataError:
        return 'The speech-model information could not be verified. '
            'Please try again.';

      case ModelDownloadResultCode.integrityError:
        if (existingModelStillInstalled) {
          return 'The downloaded model failed its integrity check. '
              'The existing verified model has been kept.';
        }

        return 'The downloaded model failed its integrity check. '
            'Please download it again.';

      case ModelDownloadResultCode.installError:
        if (existingModelStillInstalled) {
          return 'The replacement model could not be installed. '
              'The existing verified model has been kept.';
        }

        return 'The speech model could not be installed. '
            'Please try again.';

      case ModelDownloadResultCode.internalError:
        return 'An unexpected error occurred while downloading '
            'the speech model.';
    }
  }

  // ==========================================================================
  // _speechUserMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts speech result codes into useful user-facing guidance.
  //
  // ==========================================================================
  String _speechUserMessage(SpeechEvent event) {
    switch (event.resultCode) {
      case SpeechResultCode.ok:
        return event.message;

      case SpeechResultCode.unsupportedLanguage:
        return 'Speech recognition is not available for the selected language.';

      case SpeechResultCode.microphonePermissionDenied:
        return 'Microphone permission is required for voice-controlled '
            'prompting.';

      case SpeechResultCode.audioInputError:
        return 'The microphone audio stream could not be started or read.';

      case SpeechResultCode.recognizerError:
        return 'The speech recognizer encountered an error.';

      case SpeechResultCode.internalError:
        return 'An unexpected speech-recognition error occurred.';
    }
  }

  // ==========================================================================
  // _formatMegabytes
  // ==========================================================================
  //
  // Purpose:
  //   Formats a byte count as a compact megabyte value for download progress.
  //
  // ==========================================================================
  String _formatMegabytes(int bytes) {
    final megabytes = bytes / (1024 * 1024);

    return megabytes.toStringAsFixed(1);
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the current development teleprompter interface.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final downloadHasError =
        _modelDownloadResultCode != ModelDownloadResultCode.ok;

    final speechHasError = _speechResultCode != SpeechResultCode.ok;

    final downloadProgress = _downloadTotalBytes > 0
        ? (_downloadedBytes / _downloadTotalBytes).clamp(0.0, 1.0).toDouble()
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Auto Teleprompter')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _modelInstalled
                    ? 'Speech model installed'
                    : 'Speech model not installed',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 8),

              if (_modelDownloadInProgress) ...[
                LinearProgressIndicator(value: downloadProgress),

                const SizedBox(height: 8),

                if (_downloadTotalBytes > 0)
                  Text(
                    '${_formatMegabytes(_downloadedBytes)} MB'
                    ' / '
                    '${_formatMegabytes(_downloadTotalBytes)} MB',
                  ),

                const SizedBox(height: 8),
              ],

              if (!_modelDownloadInProgress)
                FilledButton(
                  onPressed: _modelInstalled
                      ? _redownloadModel
                      : _downloadModel,
                  child: Text(
                    _modelInstalled
                        ? 'Re-download speech model'
                        : 'Download speech model',
                  ),
                ),

              if (_modelDownloadMessage.isNotEmpty) ...[
                const SizedBox(height: 8),

                Text(
                  _modelDownloadMessage,
                  style: TextStyle(
                    color: downloadHasError
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),
              ],

              if (downloadHasError && !_modelDownloadInProgress) ...[
                const SizedBox(height: 8),

                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _modelInstalled
                          ? _redownloadModel
                          : _downloadModel,
                      child: const Text('Retry'),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Technical detail: '
                        '${_modelDownloadResultCode.name}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],

              const Divider(height: 32),

              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          !_modelInstalled ||
                              !_speechEngineReady ||
                              _recognitionRunning
                          ? null
                          : _startRecognition,
                      child: const Text('Start'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: OutlinedButton(
                      onPressed: _recognitionRunning ? _stopRecognition : null,
                      child: const Text('Stop'),
                    ),
                  ),
                ],
              ),

              if (_speechMessage.isNotEmpty) ...[
                const SizedBox(height: 8),

                Text(
                  _speechMessage,
                  style: TextStyle(
                    color: speechHasError
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),
              ],

              const SizedBox(height: 8),

              Text(
                'Partial: '
                '${_partialResult.isEmpty ? '—' : _partialResult}',
              ),

              Text(
                'Final: '
                '${_finalResult.isEmpty ? '—' : _finalResult}',
              ),

              const Divider(height: 24),

              Expanded(
                child: TeleprompterView(
                  lines: _document.lines,
                  currentWordIndex: _matcher.currentWordIndex,
                  readingPosition: 0.30,
                ),
              ),

              const Divider(height: 16),

              Text(
                _matchedWordIndex >= 0
                    ? 'Matched word '
                          '$_matchedWordIndex: '
                          '$_matchedWord'
                    : 'No script position matched yet.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
