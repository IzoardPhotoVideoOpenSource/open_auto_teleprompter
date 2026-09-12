import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../logging/logging_config.dart';
import '../l10n/app_localizations.dart';
import '../matching/script_matcher.dart';
import '../models/teleprompter_document.dart';
import '../speech/model_download_event.dart';
import '../speech/sherpa_speech_engine.dart';
import '../speech/speech_engine.dart';
import '../speech/speech_event.dart';
import 'teleprompter_view.dart';

// ============================================================================
// TeleprompterSessionView
// ============================================================================
//
// Purpose:
//   Hosts one active teleprompter session.
//
//   The screen receives an already constructed TeleprompterDocument and a
//   resolved, non-null teleprompter-script language. It knows nothing about
//   how the document was obtained or how its language was resolved.
//
// ============================================================================
class TeleprompterSessionView extends StatefulWidget {
  final TeleprompterDocument teleprompterScriptDocument;

  final String teleprompterScriptLanguageTag;

  const TeleprompterSessionView({
    super.key,
    required this.teleprompterScriptDocument,
    required this.teleprompterScriptLanguageTag,
  });

  @override
  State<TeleprompterSessionView> createState() =>
      _TeleprompterSessionViewState();
}

// ============================================================================
// _TeleprompterSessionViewState
// ============================================================================
//
// Purpose:
//   Coordinates the teleprompter document, speech engine, script matcher and
//   teleprompter display.
//
//   Responsibilities:
//     - check/download the speech recognition model;
//     - prepare the speech recognizer;
//     - start and stop microphone recognition;
//     - pass speech transcripts to ScriptMatcher;
//     - expose the matcher's current word to TeleprompterView.
//
// ============================================================================
class _TeleprompterSessionViewState extends State<TeleprompterSessionView> {
  static final Logger _logger = LoggingConfig.createLogger(
    'TeleprompterSessionView',
  );

  late final TeleprompterDocument _teleprompterScriptDocument;

  late final String _teleprompterScriptLanguageTag;

  late final ScriptMatcher _matcher;

  late final SpeechEngine _speechEngine;

  StreamSubscription<SpeechEvent>? _speechSubscription;

  StreamSubscription<ModelDownloadEvent>? _modelDownloadSubscription;

  bool _modelInstalled = false;

  bool _modelDownloading = false;

  bool _speechEngineReady = false;

  bool _speechEnginePreparing = false;

  bool _recognitionRunning = false;

  double _modelDownloadProgress = 0;

  int _currentWordIndex = 0;

  String _statusMessage = '';

  String _errorMessage = '';

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Creates the speech and matching components for this teleprompter
  //   session and begins checking the speech-model installation.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _teleprompterScriptDocument = widget.teleprompterScriptDocument;

    _teleprompterScriptLanguageTag = widget.teleprompterScriptLanguageTag;

    _matcher = ScriptMatcher(document: _teleprompterScriptDocument);

    _currentWordIndex = _matcher.currentWordIndex;

    _speechEngine = SherpaSpeechEngine();

    _speechSubscription = _speechEngine.speechEvents.listen(_handleSpeechEvent);

    _modelDownloadSubscription = _speechEngine.modelDownloadEvents.listen(
      _handleModelDownloadEvent,
    );

    _logger.d(
      'TP_LANGUAGE'
      '|declared=${_teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag}'
      '|effective=$_teleprompterScriptLanguageTag',
    );

    unawaited(_checkModelInstallation());
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Stops recognition and releases subscriptions owned by this screen.
  //
  // ==========================================================================
  @override
  void dispose() {
    unawaited(_speechEngine.stopRecognition());

    unawaited(_speechSubscription?.cancel());

    unawaited(_modelDownloadSubscription?.cancel());

    super.dispose();
  }

  // ==========================================================================
  // _checkModelInstallation
  // ==========================================================================
  //
  // Purpose:
  //   Determines whether the required Sherpa model is already installed.
  //
  //   If the model is available, recognizer preparation begins immediately so
  //   the Start button is not enabled until the speech engine is genuinely
  //   ready.
  //
  // ==========================================================================
  Future<void> _checkModelInstallation() async {
    _logger.d(
      'TP_MODEL|event=check_begin|language=$_teleprompterScriptLanguageTag',
    );

    final installed = await _speechEngine.isModelDownloaded(
      _teleprompterScriptLanguageTag,
    );

    _logger.d('TP_MODEL|event=check_complete|installed=$installed');

    if (!mounted) {
      return;
    }

    setState(() {
      _modelInstalled = installed;
      _errorMessage = '';

      if (!installed) {
        _statusMessage = AppLocalizations.of(context).speechModelRequired;
      }
    });

    if (installed) {
      await _prepareSpeechEngine();
    }
  }

  // ==========================================================================
  // _prepareSpeechEngine
  // ==========================================================================
  //
  // Purpose:
  //   Prepares the persistent speech recognizer before recognition is started.
  //
  //   Preparation is intentionally hidden from the normal user workflow. The
  //   Start button simply remains disabled until preparation has completed.
  //
  // ==========================================================================
  Future<void> _prepareSpeechEngine() async {
    if (_speechEngineReady || _speechEnginePreparing || !_modelInstalled) {
      return;
    }

    setState(() {
      _speechEnginePreparing = true;

      _errorMessage = '';
    });

    final resultCode = await _speechEngine.prepare(
      _teleprompterScriptLanguageTag,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _speechEnginePreparing = false;

      _speechEngineReady = resultCode == SpeechResultCode.ok;

      if (_speechEngineReady) {
        _statusMessage = AppLocalizations.of(context).ready;
      } else {
        _errorMessage = _speechErrorMessage(resultCode);
      }
    });
  }

  // ==========================================================================
  // _downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Starts downloading the speech-recognition model.
  //
  // ==========================================================================
  Future<void> _downloadModel() async {
    if (_modelDownloading) {
      return;
    }

    setState(() {
      _modelDownloading = true;

      _modelDownloadProgress = 0;

      _errorMessage = '';

      _statusMessage = AppLocalizations.of(context).downloadingSpeechModel;
    });

    await _speechEngine.downloadModel(_teleprompterScriptLanguageTag);
  }

  // ==========================================================================
  // _handleModelDownloadEvent
  // ==========================================================================
  //
  // Purpose:
  //   Updates the UI in response to model download progress, completion or
  //   failure.
  //
  // ==========================================================================
  void _handleModelDownloadEvent(ModelDownloadEvent event) {
    if (!mounted) {
      return;
    }

    switch (event.type) {
      case ModelDownloadEventType.started:
        setState(() {
          _modelDownloading = true;

          _modelDownloadProgress = 0;

          _errorMessage = '';

          _statusMessage = AppLocalizations.of(context).downloadingSpeechModel;
        });

      case ModelDownloadEventType.progress:
        setState(() {
          _modelDownloading = true;

          _modelDownloadProgress = event.progressFraction;

          _statusMessage = AppLocalizations.of(context).downloadingSpeechModel;
        });

      case ModelDownloadEventType.completed:
        setState(() {
          _modelDownloading = false;

          _modelDownloadProgress = 1;

          _modelInstalled = true;

          _errorMessage = '';

          _statusMessage = '';
        });

        unawaited(_prepareSpeechEngine());

      case ModelDownloadEventType.failed:
        unawaited(_handleModelDownloadFailure(event));
    }
  }

  // ==========================================================================
  // _handleModelDownloadFailure
  // ==========================================================================
  //
  // Purpose:
  //   Handles a failed model download and determines whether a previously
  //   installed valid model remains available.
  //
  // ==========================================================================
  Future<void> _handleModelDownloadFailure(ModelDownloadEvent event) async {
    final installed = await _speechEngine.isModelDownloaded(
      _teleprompterScriptLanguageTag,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _modelDownloading = false;

      _modelInstalled = installed;

      _errorMessage = _modelDownloadErrorMessage(event.resultCode);

      _statusMessage = '';
    });

    if (installed) {
      unawaited(_prepareSpeechEngine());
    }
  }

  // ==========================================================================
  // _modelDownloadErrorMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts structured model-download result codes into concise user-facing
  //   messages.
  //
  // ==========================================================================
  String _modelDownloadErrorMessage(ModelDownloadResultCode resultCode) {
    switch (resultCode) {
      case ModelDownloadResultCode.ok:
        return '';

      case ModelDownloadResultCode.unsupportedLanguage:
        return AppLocalizations.of(context).unsupportedSpeechLanguage;

      case ModelDownloadResultCode.networkError:
        return AppLocalizations.of(context).speechModelNetworkError;

      case ModelDownloadResultCode.serverError:
        return AppLocalizations.of(context).speechModelServerError;

      case ModelDownloadResultCode.metadataError:
        return AppLocalizations.of(context).speechModelMetadataError;

      case ModelDownloadResultCode.integrityError:
        return AppLocalizations.of(context).speechModelIntegrityError;

      case ModelDownloadResultCode.installError:
        return AppLocalizations.of(context).speechModelInstallError;

      case ModelDownloadResultCode.internalError:
        return AppLocalizations.of(context).speechModelInternalDownloadError;
    }
  }

  // ==========================================================================
  // _speechErrorMessage
  // ==========================================================================
  //
  // Purpose:
  //   Converts speech-engine result codes into concise user-facing messages.
  //
  // ==========================================================================
  String _speechErrorMessage(SpeechResultCode resultCode) {
    switch (resultCode) {
      case SpeechResultCode.ok:
        return '';

      case SpeechResultCode.unsupportedLanguage:
        return AppLocalizations.of(context).unsupportedSpeechLanguage;

      case SpeechResultCode.microphonePermissionDenied:
        return AppLocalizations.of(context).microphonePermissionRequired;

      case SpeechResultCode.audioInputError:
        return AppLocalizations.of(context).microphoneCouldNotStart;

      case SpeechResultCode.recognizerError:
        return AppLocalizations.of(context).speechRecognizerCouldNotStart;

      case SpeechResultCode.internalError:
        return AppLocalizations.of(context).internalSpeechRecognitionError;
    }
  }

  // ==========================================================================
  // _startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Resets the matcher to the current teleprompter position and starts
  //   listening for speech.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    if (!_modelInstalled || !_speechEngineReady || _recognitionRunning) {
      return;
    }

    setState(() {
      _errorMessage = '';

      _statusMessage = AppLocalizations.of(context).starting;
    });

    await _speechEngine.startRecognition(_teleprompterScriptLanguageTag);
  }

  // ==========================================================================
  // _stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops microphone recognition while leaving the recognizer prepared for a
  //   subsequent Start.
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
  //   Responds to speech-engine state and transcript events.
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

          _errorMessage = '';

          _statusMessage = AppLocalizations.of(context).listening;
        });

      case SpeechEventType.stopped:
        setState(() {
          _recognitionRunning = false;

          _statusMessage = AppLocalizations.of(context).ready;
        });

      case SpeechEventType.result:
        _handleSpeechResult(event);

      case SpeechEventType.failed:
        setState(() {
          _recognitionRunning = false;

          _statusMessage = '';

          _errorMessage = _speechErrorMessage(event.resultCode);
        });
    }
  }

  // ==========================================================================
  // _handleSpeechResult
  // ==========================================================================
  //
  // Purpose:
  //   Passes recognised speech to ScriptMatcher and updates the teleprompter
  //   position when a match is found.
  //
  //   Detailed matching diagnostics are emitted through the shared logger.
  //
  // ==========================================================================
  void _handleSpeechResult(SpeechEvent event) {
    if (event.text.isEmpty) {
      return;
    }

    final previousWordIndex = _matcher.currentWordIndex;

    final result = _matcher.processTranscript(
      event.text,
      isFinal: event.isFinal,
    );

    final currentWordIndex = _matcher.currentWordIndex;

    final currentWord = _teleprompterScriptDocument.wordAt(currentWordIndex);

    _logger.d(
      'TP_MATCH'
      '|final=${event.isFinal}'
      '|previous=$previousWordIndex'
      '|matched=${result.matched}'
      '|result_index=${result.matched ? currentWordIndex : -1}'
      '|words_used=${result.wordsUsed}'
      '|current=$currentWordIndex'
      '|word=$currentWord'
      '|text=${event.text}',
    );

    if (currentWordIndex == _currentWordIndex) {
      return;
    }

    setState(() {
      _currentWordIndex = currentWordIndex;
    });
  }

  // ==========================================================================
  // _buildModelControls
  // ==========================================================================
  //
  // Purpose:
  //   Builds controls shown when the speech model is not yet available.
  //
  // ==========================================================================
  Widget _buildModelControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_modelDownloading) ...[
          LinearProgressIndicator(
            value: _modelDownloadProgress > 0 ? _modelDownloadProgress : null,
          ),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context).downloadingSpeechModel),
        ] else ...[
          Text(
            AppLocalizations.of(context).speechModelDownloadExplanation,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _downloadModel,
            icon: const Icon(Icons.download),
            label: Text(AppLocalizations.of(context).downloadSpeechModelButton),
          ),
        ],
      ],
    );
  }

  // ==========================================================================
  // _buildRecognitionControls
  // ==========================================================================
  //
  // Purpose:
  //   Builds the Start/Stop controls for an installed speech model.
  //
  // ==========================================================================
  Widget _buildRecognitionControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton.icon(
          onPressed:
              !_modelInstalled || !_speechEngineReady || _recognitionRunning
              ? null
              : _startRecognition,
          icon: const Icon(Icons.mic),
          label: Text(AppLocalizations.of(context).startButton),
        ),
        const SizedBox(width: 16),
        OutlinedButton.icon(
          onPressed: _recognitionRunning ? _stopRecognition : null,
          icon: const Icon(Icons.stop),
          label: Text(AppLocalizations.of(context).stopButton),
        ),
      ],
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the complete teleprompter session UI.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.black,
            width: double.infinity,
            child: TeleprompterView(
              lines: _teleprompterScriptDocument.lines,
              currentWordIndex: _currentWordIndex,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_modelInstalled)
                _buildModelControls()
              else
                _buildRecognitionControls(),
              if (_statusMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(_statusMessage),
              ],
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
