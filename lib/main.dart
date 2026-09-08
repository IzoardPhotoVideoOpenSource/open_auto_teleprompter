import 'dart:async';

import 'package:flutter/material.dart';

import 'matching/script_matcher.dart';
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
//   Entry point for Auto Teleprompter.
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
//   Provides the top-level Flutter application configuration.
//
// ============================================================================
class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Creates the application and displays the teleprompter screen.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Teleprompter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TeleprompterScreen(),
    );
  }
}

// ============================================================================
// TeleprompterScreen
// ============================================================================
//
// Purpose:
//   Provides the current development user interface for:
//
//       • speech-model installation
//       • speech recognition
//       • script matching
//       • teleprompter rendering
//       • model-download diagnostics
//       • speech diagnostics
//
//   The UI is intentionally simple at this stage. Speech recognition,
//   matching and rendering are already separated into their own components.
//
// ============================================================================
class TeleprompterScreen extends StatefulWidget {
  const TeleprompterScreen({super.key});

  // ==========================================================================
  // createState
  // ==========================================================================
  //
  // Purpose:
  //   Creates the mutable state used by the teleprompter screen.
  //
  // ==========================================================================
  @override
  State<TeleprompterScreen> createState() => _TeleprompterScreenState();
}

// ============================================================================
// _TeleprompterScreenState
// ============================================================================
//
// Purpose:
//   Coordinates the speech engine, script matcher and teleprompter view.
//
//   Speech and model-download events are deliberately handled through
//   separate subscriptions.
//
// ============================================================================
class _TeleprompterScreenState extends State<TeleprompterScreen> {
  static const String _language = 'en-GB';

  static const String _testScript =
      'This is a test of the auto teleprompter.\n'
      'The words should follow me as I speak.\n'
      'I am now testing native voice controlled prompting.\n'
      'The matcher should keep track of my position in the script.';

  final SpeechEngine _speechEngine = SherpaSpeechEngine();

  final ScriptMatcher _matcher = ScriptMatcher();

  StreamSubscription<SpeechEvent>? _speechEventSubscription;

  StreamSubscription<ModelDownloadEvent>? _modelDownloadEventSubscription;

  bool _modelInstalled = false;

  bool _modelDownloadInProgress = false;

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
  //   Initializes the matcher, subscribes to both engine event streams and
  //   determines whether the speech model is already installed.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _matcher.loadScript(_testScript);

    _speechEventSubscription = _speechEngine.speechEvents.listen(
      _handleSpeechEvent,
    );

    _modelDownloadEventSubscription = _speechEngine.modelDownloadEvents.listen(
      _handleModelDownloadEvent,
    );

    _checkModelInstallation();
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
    _speechEventSubscription?.cancel();

    _modelDownloadEventSubscription?.cancel();

    super.dispose();
  }

  // ==========================================================================
  // _checkModelInstallation
  // ==========================================================================
  //
  // Purpose:
  //   Determines whether a verified speech model is currently installed.
  //
  // ==========================================================================
  Future<void> _checkModelInstallation() async {
    final installed = await _speechEngine.isModelDownloaded(_language);

    if (!mounted) {
      return;
    }

    setState(() {
      _modelInstalled = installed;
    });
  }

  // ==========================================================================
  // _downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Starts installation of the speech-recognition model when no model is
  //   currently available.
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
  //   Downloads and transactionally replaces the currently installed model.
  //
  //   The existing model is deliberately NOT deleted first. If the new model
  //   fails download or verification, the existing verified model remains
  //   available.
  //
  // ==========================================================================
  Future<void> _redownloadModel() async {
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
  // _startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Resets script matching and starts live speech recognition.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    if (!_modelInstalled || _recognitionRunning) {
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
  //   Stops live speech recognition.
  //
  // ==========================================================================
  Future<void> _stopRecognition() async {
    if (!_recognitionRunning) {
      return;
    }

    await _speechEngine.stopRecognition();
  }

  // ==========================================================================
  // _handleSpeechEvent
  // ==========================================================================
  //
  // Purpose:
  //   Handles events associated only with live speech recognition.
  //
  //   Recognition transcripts are sent to ScriptMatcher, whose resulting
  //   global word position drives TeleprompterView.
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
        final match = _matcher.processTranscript(
          event.text,
          isFinal: event.isFinal,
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

          if (match.matched) {
            _matchedWordIndex = match.index;

            _matchedWord = _matcher.currentWord ?? '';
          }
        });

        break;

      case SpeechEventType.failed:
        setState(() {
          _speechResultCode = event.resultCode;

          _speechMessage = event.message;
        });

        break;
    }
  }

  // ==========================================================================
  // _handleModelDownloadEvent
  // ==========================================================================
  //
  // Purpose:
  //   Handles events associated only with speech-model download and
  //   installation.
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

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;

          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;
        });

        break;

      case ModelDownloadEventType.progress:
        setState(() {
          _modelDownloadInProgress = true;

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;

          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;
        });

        break;

      case ModelDownloadEventType.completed:
        setState(() {
          _modelDownloadInProgress = false;

          _modelInstalled = true;

          _modelDownloadResultCode = event.resultCode;

          _modelDownloadMessage = event.message;

          _downloadedBytes = event.downloaded;

          _downloadTotalBytes = event.total;
        });

        break;

      case ModelDownloadEventType.failed:
        _handleModelDownloadFailure(event);

        break;
    }
  }

  // ==========================================================================
  // _handleModelDownloadFailure
  // ==========================================================================
  //
  // Purpose:
  //   Updates the UI after a model download has failed.
  //
  //   Because model replacement is transactional, a failed re-download may
  //   leave the previous model fully usable. The installed-model state is
  //   therefore checked again rather than assumed to be false.
  //
  // ==========================================================================
  Future<void> _handleModelDownloadFailure(ModelDownloadEvent event) async {
    final installed = await _speechEngine.isModelDownloaded(_language);

    if (!mounted) {
      return;
    }

    setState(() {
      _modelDownloadInProgress = false;

      _modelInstalled = installed;

      _modelDownloadResultCode = event.resultCode;

      _modelDownloadMessage = event.message;

      _downloadedBytes = event.downloaded;

      _downloadTotalBytes = event.total;
    });
  }

  // ==========================================================================
  // _modelDownloadUserMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts model-download result codes into concise user-facing guidance.
  //
  //   Detailed technical information remains available in
  //   _modelDownloadMessage.
  //
  // ==========================================================================
  String _modelDownloadUserMessage() {
    switch (_modelDownloadResultCode) {
      case ModelDownloadResultCode.ok:
        return _modelDownloadMessage;

      case ModelDownloadResultCode.unsupportedLanguage:
        return 'The selected language is not supported by the current '
            'speech model.';

      case ModelDownloadResultCode.networkError:
        return 'The speech model could not be downloaded. '
            'Check your internet connection and try again.';

      case ModelDownloadResultCode.serverError:
        return 'The speech-model server returned an error. '
            'Please try again later.';

      case ModelDownloadResultCode.metadataError:
        return 'The speech model could not be verified because its '
            'published model information was unavailable or invalid.';

      case ModelDownloadResultCode.integrityError:
        if (_modelInstalled) {
          return 'The downloaded model failed its integrity check. '
              'The existing verified model has been kept.';
        }

        return 'The downloaded model failed its integrity check and was '
            'not installed. Please retry the download.';

      case ModelDownloadResultCode.installError:
        if (_modelInstalled) {
          return 'The replacement model could not be installed. '
              'The existing verified model has been kept.';
        }

        return 'The speech model could not be installed.';

      case ModelDownloadResultCode.internalError:
        return 'An unexpected model-management error occurred.';
    }
  }

  // ==========================================================================
  // _speechUserMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts speech-recognition result codes into concise user-facing
  //   guidance.
  //
  // ==========================================================================
  String _speechUserMessage() {
    switch (_speechResultCode) {
      case SpeechResultCode.ok:
        return _speechMessage;

      case SpeechResultCode.unsupportedLanguage:
        return 'The selected language is not supported by the current '
            'speech recognizer.';

      case SpeechResultCode.microphonePermissionDenied:
        return 'Microphone access is required for speech recognition.';

      case SpeechResultCode.audioInputError:
        return 'The microphone could not be used for speech recognition.';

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
  //   Formats a byte count as a short megabyte value for display.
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
  //   Builds the current development teleprompter UI.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final downloadProgress = _downloadTotalBytes > 0
        ? _downloadedBytes / _downloadTotalBytes
        : 0.0;

    final modelHasError =
        _modelDownloadResultCode != ModelDownloadResultCode.ok;

    final speechHasError = _speechResultCode != SpeechResultCode.ok;

    return Scaffold(
      appBar: AppBar(title: const Text('Auto Teleprompter')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // =============================================================
              // Model status
              // =============================================================

              Text(
                _modelInstalled
                    ? 'Speech model: installed'
                    : 'Speech model: not installed',
              ),

              const SizedBox(height: 8),

              if (_modelDownloadInProgress) ...[
                LinearProgressIndicator(
                  value: _downloadTotalBytes > 0
                      ? downloadProgress.clamp(0.0, 1.0)
                      : null,
                ),

                const SizedBox(height: 6),

                if (_downloadTotalBytes > 0)
                  Text(
                    '${_formatMegabytes(_downloadedBytes)} MB / '
                    '${_formatMegabytes(_downloadTotalBytes)} MB',
                  ),

                const SizedBox(height: 8),
              ],

              // =============================================================
              // Model controls
              // =============================================================
              Row(
                children: [
                  if (!_modelInstalled)
                    ElevatedButton(
                      onPressed: _modelDownloadInProgress
                          ? null
                          : _downloadModel,
                      child: const Text('Download speech model'),
                    ),

                  if (_modelInstalled)
                    ElevatedButton(
                      onPressed: _modelDownloadInProgress || _recognitionRunning
                          ? null
                          : _redownloadModel,
                      child: const Text('Re-download speech model'),
                    ),
                ],
              ),

              if (_modelDownloadMessage.isNotEmpty) ...[
                const SizedBox(height: 8),

                Text(
                  _modelDownloadUserMessage(),
                  style: TextStyle(
                    color: modelHasError
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),
              ],

              if (modelHasError) ...[
                const SizedBox(height: 8),

                ElevatedButton(
                  onPressed: _modelDownloadInProgress ? null : _redownloadModel,
                  child: const Text('Retry'),
                ),

                const SizedBox(height: 6),

                Text(
                  'Technical detail: '
                  '$_modelDownloadMessage',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],

              const Divider(height: 28),

              // =============================================================
              // Recognition controls
              // =============================================================
              Row(
                children: [
                  ElevatedButton(
                    onPressed:
                        _modelInstalled &&
                            !_recognitionRunning &&
                            !_modelDownloadInProgress
                        ? _startRecognition
                        : null,
                    child: const Text('Start'),
                  ),

                  const SizedBox(width: 12),

                  ElevatedButton(
                    onPressed: _recognitionRunning ? _stopRecognition : null,
                    child: const Text('Stop'),
                  ),
                ],
              ),

              if (_speechMessage.isNotEmpty || speechHasError) ...[
                const SizedBox(height: 8),

                Text(
                  _speechUserMessage(),
                  style: TextStyle(
                    color: speechHasError
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),

                if (speechHasError && _speechMessage.isNotEmpty) ...[
                  const SizedBox(height: 4),

                  Text(
                    'Technical detail: '
                    '$_speechMessage',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],

              const SizedBox(height: 12),

              // =============================================================
              // Recognition diagnostics
              // =============================================================
              Text(
                'Partial result: '
                '${_partialResult.isEmpty ? '—' : _partialResult}',
              ),

              const SizedBox(height: 4),

              Text(
                'Final result: '
                '${_finalResult.isEmpty ? '—' : _finalResult}',
              ),

              const SizedBox(height: 12),

              // =============================================================
              // Teleprompter
              // =============================================================
              Expanded(
                child: TeleprompterView(
                  lines: _matcher.lines,
                  currentWordIndex: _matchedWordIndex,
                  readingPosition: 0.30,
                ),
              ),

              const SizedBox(height: 8),

              // =============================================================
              // Matcher diagnostics
              // =============================================================
              if (_matchedWordIndex >= 0)
                Text(
                  'Matched word: '
                  '$_matchedWord '
                  '(index $_matchedWordIndex)',
                )
              else
                const Text('No script position matched yet.'),
            ],
          ),
        ),
      ),
    );
  }
}
