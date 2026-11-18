import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../logging/logging_config.dart';
import '../l10n/app_localizations.dart';
import '../matching/script_matcher.dart';
import '../models/teleprompter_document.dart';
import '../matching/teleprompter_reading_rate_estimator.dart';
import '../matching/teleprompter_speech_gap_estimator.dart';
import '../speech/teleprompter_speech_activity_snapshot.dart';
import '../speech/model_download_event.dart';
import '../speech/sherpa_speech_engine.dart';
import '../speech/speech_engine.dart';
import '../speech/speech_event.dart';
import '../speech/teleprompter_script_hotwords.dart';
import '../settings/teleprompter_display_settings.dart';
import 'teleprompter_transport_overlay.dart';
import 'teleprompter_view.dart';
import 'teleprompter_velocity_controller.dart';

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
//   The optional onRunningChanged callback lets the application shell enter an
//   immersive presentation state while recognition is running.
//
// ============================================================================
class TeleprompterSessionView extends StatefulWidget {
  final TeleprompterDocument teleprompterScriptDocument;

  final String teleprompterScriptLanguageTag;

  final ValueChanged<bool>? onRunningChanged;

  const TeleprompterSessionView({
    super.key,
    required this.teleprompterScriptDocument,
    required this.teleprompterScriptLanguageTag,
    this.onRunningChanged,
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
//   Coordinates the teleprompter document, speech engine, script matcher,
//   transport state, and teleprompter display.
//
//   Responsibilities:
//     - check/download the speech recognition model;
//     - prepare the speech recognizer;
//     - start and pause microphone recognition;
//     - pass speech transcripts to ScriptMatcher;
//     - expose the matcher's current word to TeleprompterView;
//     - pause and reveal controls when the running teleprompter is tapped;
//     - keep the display awake only while recognition is running and visible;
//     - coordinate swipe-to-reposition transport while preserving immersion;
//     - provide explicit start/end/seek transport positioning.
//
// ============================================================================
// Manual repositioning waits for both scroll selection and recognition stop.
// An explicit phase replaces a nullable word index used only as a flag.
enum _ManualRepositionPhase { inactive, scrolling, awaitingRecognitionStop }

class _TeleprompterSessionViewState extends State<TeleprompterSessionView> {
  static final Logger _logger = LoggingConfig.createLogger(
    'TeleprompterSessionView',
  );

  late final TeleprompterDocument _teleprompterScriptDocument;

  late final String _teleprompterScriptLanguageTag;

  late final ScriptMatcher _matcher;

  late final SpeechEngine _speechEngine;

  late final AppLifecycleListener _appLifecycleListener;

  final TeleprompterDisplaySettings _teleprompterDisplaySettings =
      TeleprompterDisplaySettings();

  // These subscriptions are created during initState and all cancelled
  // during dispose. An initially empty collection avoids nullable fields.
  final List<StreamSubscription<Object>> _speechEventSubscriptions = [];

  bool _modelCheckComplete = false;

  bool _modelInstalled = false;

  bool _modelDownloading = false;

  bool _speechEngineReady = false;

  bool _speechEnginePreparing = false;

  bool _recognitionRunning = false;

  bool _recognitionStarting = false;

  // A newly selected script starts once the required speech model is ready.
  // Explicit pauses and later resumes never trigger another automatic start.
  bool _initialStartPending = true;

  _ManualRepositionPhase _manualRepositionPhase =
      _ManualRepositionPhase.inactive;

  bool get _manualRepositioning =>
      _manualRepositionPhase != _ManualRepositionPhase.inactive;

  bool _appVisible = true;

  bool _controlsVisible = true;

  bool _hasStartedOnce = false;

  double _modelDownloadProgress = 0;

  int _currentWordIndex = 0;

  int _teleprompterPositionRequestId = 0;

  final TeleprompterVelocityController _velocityController =
      TeleprompterVelocityController();

  // Monotonic, per-recognition-session timing. A stationary position does not
  // prove that the presenter is speaking; correlate with other diagnostics.
  final Stopwatch _followDiagnosticsClock = Stopwatch();
  final TeleprompterReadingRateEstimator _readingRateEstimator =
      TeleprompterReadingRateEstimator();
  final TeleprompterSpeechGapEstimator _speechGapEstimator =
      TeleprompterSpeechGapEstimator();
  int _lastGapLogMs = -1000;
  int _lastPositionAdvanceMs = 0;
  bool _positionStallReported = false;
  static const int _positionStallThresholdMs = 1500;

  TeleprompterDisplayPreferences _displayPreferences =
      const TeleprompterDisplayPreferences();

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

    _appLifecycleListener = AppLifecycleListener(
      onHide: _handleAppHidden,
      onResume: _handleAppResumed,
    );

    _teleprompterScriptDocument = widget.teleprompterScriptDocument;

    _teleprompterScriptLanguageTag = widget.teleprompterScriptLanguageTag;

    _matcher = ScriptMatcher(document: _teleprompterScriptDocument);

    _currentWordIndex = _matcher.currentWordIndex;

    final teleprompterScriptHotwords = TeleprompterScriptHotwords()
        .buildInitialismHotwords(_teleprompterScriptDocument);

    final teleprompterScriptHotwordCount = teleprompterScriptHotwords.isEmpty
        ? 0
        : teleprompterScriptHotwords.split('/').length;

    _logger.fine(
      'TP_HOTWORDS'
      '|event=derived_from_teleprompter_script'
      '|hotword_count=$teleprompterScriptHotwordCount'
      '|hotwords=${teleprompterScriptHotwords.isEmpty ? "<none>" : teleprompterScriptHotwords}',
    );

    _speechEngine = SherpaSpeechEngine(
      teleprompterScriptHotwords: teleprompterScriptHotwords,
    );

    _speechEventSubscriptions.addAll([
      _speechEngine.speechEvents.listen(_handleSpeechEvent),
      _speechEngine.speechActivitySnapshots.listen(
        _handleSpeechActivitySnapshot,
      ),
      _speechEngine.modelDownloadEvents.listen(_handleModelDownloadEvent),
    ]);

    _logger.fine(
      'TP_LANGUAGE'
      '|declared=${_teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag}'
      '|effective=$_teleprompterScriptLanguageTag',
    );

    unawaited(_loadDisplayPreferences());

    unawaited(_checkModelInstallation());
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Stops recognition and releases subscriptions owned by this session.
  //
  // ==========================================================================
  @override
  void dispose() {
    _appLifecycleListener.dispose();

    WakelockPlus.disable();

    unawaited(
      _speechEngine.dispose().catchError((Object error, StackTrace trace) {
        _logger.warning('TP_AUDIO|event=dispose_failed|error=$error');
      }),
    );

    for (final subscription in _speechEventSubscriptions) {
      unawaited(subscription.cancel());
    }

    super.dispose();
  }

  // ==========================================================================
  // _handleAppHidden
  // ==========================================================================
  //
  // Purpose:
  //   Releases the screen wakelock when the application is no longer visible.
  //
  //   Recognition state is left unchanged. If recognition is still running
  //   when the application returns to the foreground, the wakelock is restored.
  //
  // ==========================================================================
  void _handleAppHidden() {
    _appVisible = false;

    unawaited(WakelockPlus.disable());
  }

  // ==========================================================================
  // _handleAppResumed
  // ==========================================================================
  //
  // Purpose:
  //   Restores the screen wakelock when the application returns to the
  //   foreground and speech recognition is still running.
  //
  // ==========================================================================
  void _handleAppResumed() {
    _appVisible = true;

    if (_recognitionRunning) {
      unawaited(WakelockPlus.enable());
    }
  }

  // ==========================================================================
  // _loadDisplayPreferences
  // ==========================================================================
  //
  // Purpose:
  //   Loads the user's persistent teleprompter presentation preferences.
  //
  // ==========================================================================
  Future<void> _loadDisplayPreferences() async {
    try {
      final displayPreferences = await _teleprompterDisplaySettings.load();

      if (!mounted) {
        return;
      }

      setState(() {
        _displayPreferences = displayPreferences;
        _teleprompterPositionRequestId++;
      });
    } catch (_) {
      // Keep safe in-memory defaults if preferences cannot be read.
    }
  }

  // ==========================================================================
  // _updateFontSize
  // ==========================================================================
  //
  // Purpose:
  //   Applies a font-size change immediately while paused.
  //
  // ==========================================================================
  void _updateFontSize(double fontSize) {
    setState(() {
      _displayPreferences = _displayPreferences.copyWith(fontSize: fontSize);
    });
  }

  // ==========================================================================
  // _updateTextWidthFraction
  // ==========================================================================
  //
  // Purpose:
  //   Applies a text-width change immediately while paused.
  //
  // ==========================================================================
  void _updateTextWidthFraction(double textWidthFraction) {
    setState(() {
      _displayPreferences = _displayPreferences.copyWith(
        textWidthFraction: textWidthFraction,
      );
    });
  }

  // ==========================================================================
  // _updateMirrorText
  // ==========================================================================
  //
  // Purpose:
  //   Applies horizontal mirroring and persists it immediately.
  //
  // ==========================================================================
  void _updateMirrorText(bool mirrorText) {
    setState(() {
      _displayPreferences = _displayPreferences.copyWith(
        mirrorText: mirrorText,
      );
    });

    unawaited(_saveDisplayPreferences());
  }

  // ==========================================================================
  // _updateShowCurrentWordIndicator
  // ==========================================================================
  //
  // Purpose:
  //   Shows or hides the optional visual indicator for the recognizer's current
  //   spoken-word position and persists the choice immediately.
  //
  // ==========================================================================
  void _updateShowCurrentWordIndicator(bool showCurrentWordIndicator) {
    setState(() {
      _displayPreferences = _displayPreferences.copyWith(
        showCurrentWordIndicator: showCurrentWordIndicator,
      );
    });

    unawaited(_saveDisplayPreferences());
  }

  // ==========================================================================
  // _saveDisplayPreferences
  // ==========================================================================
  //
  // Purpose:
  //   Persists the current teleprompter presentation preferences.
  //
  //   Slider movement updates the UI continuously, but persistence is deferred
  //   until the drag ends so SharedPreferences is not written on every frame.
  //
  // ==========================================================================
  Future<void> _saveDisplayPreferences() async {
    try {
      await _teleprompterDisplaySettings.save(_displayPreferences);
    } catch (_) {
      // Display settings are non-critical. Keep current in-memory values.
    }
  }

  // ==========================================================================
  // _checkModelInstallation
  // ==========================================================================
  //
  // Purpose:
  //   Determines whether the required Sherpa model is already installed.
  //
  //   If the model is available, recognizer preparation begins immediately so
  //   Resume remains disabled until the speech engine is genuinely ready.
  //
  // ==========================================================================
  Future<void> _checkModelInstallation() async {
    _logger.fine(
      'TP_MODEL'
      '|event=check_begin'
      '|language=$_teleprompterScriptLanguageTag',
    );

    final installed = await _speechEngine.isModelDownloaded(
      _teleprompterScriptLanguageTag,
    );

    _logger.fine(
      'TP_MODEL'
      '|event=check_complete'
      '|installed=$installed',
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _modelCheckComplete = true;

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

    if (_speechEngineReady && _initialStartPending) {
      _initialStartPending = false;
      unawaited(_startRecognition());
    }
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
  //   Starts speech recognition from the matcher's current teleprompter
  //   position.
  //
  //   The overlay remains visible until the speech engine confirms that
  //   recognition has started. At that point the take becomes immersive.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    if (!_modelInstalled ||
        !_speechEngineReady ||
        _recognitionRunning ||
        _recognitionStarting) {
      return;
    }

    setState(() {
      _recognitionStarting = true;

      _errorMessage = '';

      _statusMessage = AppLocalizations.of(context).starting;
    });

    await _speechEngine.startRecognition(_teleprompterScriptLanguageTag);
  }

  // ==========================================================================
  // _pauseRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Pauses recognition while preserving matcher and teleprompter position.
  //
  //   Controls are revealed before the asynchronous microphone shutdown
  //   completes so the user's tap gets an immediate visual response.
  //
  // ==========================================================================
  Future<void> _pauseRecognition() async {
    if (!_recognitionRunning) {
      return;
    }

    _velocityController.stop();
    setState(() {
      _controlsVisible = true;
    });

    widget.onRunningChanged?.call(false);

    await _speechEngine.stopRecognition();
  }

  // ==========================================================================
  // _handleTeleprompterTap
  // ==========================================================================
  //
  // Purpose:
  //   Implements the teleprompter-specific interaction rule:
  //
  //     Any tap on a running teleprompter pauses the take and reveals controls.
  //
  //   Tapping while already paused has no transport effect.
  //
  // ==========================================================================
  void _handleTeleprompterTap() {
    if (_recognitionRunning && !_manualRepositioning) {
      unawaited(_pauseRecognition());
    }
  }

  // ==========================================================================
  // _handleManualScrollStart
  // ==========================================================================
  //
  // Purpose:
  //   Begins a temporary manual transport operation while the teleprompter is
  //   running.
  //
  //   Recognition is stopped so speech results cannot fight the user's scroll.
  //   The teleprompter remains immersive and its normal pause controls stay
  //   hidden.
  //
  // ==========================================================================
  void _handleManualScrollStart() {
    if (!_recognitionRunning || _manualRepositioning) {
      return;
    }

    _velocityController.stop();
    setState(() {
      _manualRepositionPhase = _ManualRepositionPhase.scrolling;

      _controlsVisible = false;
    });

    _logger.fine(
      'TP_TRANSPORT'
      '|event=manual_scroll_begin'
      '|current=$_currentWordIndex',
    );

    unawaited(_speechEngine.stopRecognition());
  }

  // ==========================================================================
  // _handleManualScrollEnd
  // ==========================================================================
  //
  // Purpose:
  //   Synchronises ScriptMatcher and the teleprompter's logical word position
  //   to the spoken word nearest the centre of the screen after a manual scroll.
  //
  //   Recognition resumes automatically once the speech engine has confirmed
  //   that the previous recognition session has stopped.
  //
  // ==========================================================================
  void _handleManualScrollEnd(int wordIndex) {
    if (!_manualRepositioning || _teleprompterScriptDocument.wordCount == 0) {
      return;
    }

    final previousWordIndex = _currentWordIndex;
    final selectedWordIndex = _applyTeleprompterPosition(
      wordIndex,
      // Align the selected word with the reading row, as transport seeking
      // does, so its underline is visible before speaking resumes.
      repositionView: true,
    );

    setState(() {
      _manualRepositionPhase = _ManualRepositionPhase.awaitingRecognitionStop;
    });

    _logger.fine(
      'TP_TRANSPORT'
      '|event=manual_scroll_end'
      '|previous=$previousWordIndex'
      '|current=$selectedWordIndex'
      '|view_repositioned=true',
    );

    _resumeAfterManualRepositionIfReady();
  }

  // ==========================================================================
  // _resumeAfterManualRepositionIfReady
  // ==========================================================================
  //
  // Purpose:
  //   Restarts recognition only after both halves of manual repositioning are
  //   complete:
  //
  //     - the user's scroll has settled and selected a new word; and
  //     - the previous recognition session has emitted its stopped event.
  //
  //   This avoids racing speech-engine stop and start operations.
  //
  // ==========================================================================
  void _resumeAfterManualRepositionIfReady() {
    if (!_manualRepositioning ||
        _manualRepositionPhase !=
            _ManualRepositionPhase.awaitingRecognitionStop ||
        _recognitionRunning ||
        _recognitionStarting) {
      return;
    }

    unawaited(_startRecognition());
  }

  // ==========================================================================
  // _applyTeleprompterPosition
  // ==========================================================================
  //
  // Keep speech matching and the displayed current-word underline in sync for
  // both transport seeks and touch repositioning. Reposition the viewport at
  // the reading row so the selected word is visible before recognition resumes.
  //
  // ==========================================================================
  int _applyTeleprompterPosition(
    int wordIndex, {
    required bool repositionView,
  }) {
    final maximumWordIndex = _teleprompterScriptDocument.wordCount - 1;
    final selectedWordIndex = wordIndex.clamp(0, maximumWordIndex).toInt();

    _matcher.setCurrentWordIndex(selectedWordIndex);
    setState(() {
      _currentWordIndex = selectedWordIndex;
      if (repositionView) {
        _teleprompterPositionRequestId++;
      }
    });

    return selectedWordIndex;
  }

  // ==========================================================================
  // _setTeleprompterPosition
  // ==========================================================================
  //
  // Purpose:
  //   Moves both ScriptMatcher and TeleprompterView to an explicit spoken-word
  //   position while the session is paused.
  //
  // ==========================================================================
  void _setTeleprompterPosition(int wordIndex) {
    if (_recognitionRunning ||
        _recognitionStarting ||
        _teleprompterScriptDocument.wordCount == 0) {
      return;
    }

    final previousWordIndex = _currentWordIndex;
    final selectedWordIndex = _applyTeleprompterPosition(
      wordIndex,
      repositionView: true,
    );

    _logger.fine(
      'TP_TRANSPORT'
      '|event=seek'
      '|previous=$previousWordIndex'
      '|current=$selectedWordIndex',
    );
  }

  // ==========================================================================
  // _jumpToStart
  // ==========================================================================
  //
  // Purpose:
  //   Moves the paused teleprompter to its first spoken word.
  //
  // ==========================================================================
  void _jumpToStart() {
    _setTeleprompterPosition(0);
  }

  // ==========================================================================
  // _jumpToEnd
  // ==========================================================================
  //
  // Purpose:
  //   Moves the paused teleprompter to its final spoken word.
  //
  // ==========================================================================
  void _jumpToEnd() {
    _setTeleprompterPosition(_teleprompterScriptDocument.wordCount - 1);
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
        _velocityController.start();
        _followDiagnosticsClock
          ..reset()
          ..start();
        _lastPositionAdvanceMs = 0;
        _positionStallReported = false;
        _readingRateEstimator.reset();
        _lastGapLogMs = -1000;
        _speechGapEstimator.reset(
          confirmedWordIndex: _matcher.currentWordIndex,
        );
        _logger.fine(
          'TP_PACE|event=session_start'
          '|fallback_wpm=${_readingRateEstimator.defaultWordsPerMinute}',
        );

        if (_appVisible) {
          unawaited(WakelockPlus.enable());
        }

        setState(() {
          _recognitionStarting = false;

          _recognitionRunning = true;

          _manualRepositionPhase = _ManualRepositionPhase.inactive;

          _hasStartedOnce = true;

          _controlsVisible = false;

          _errorMessage = '';

          _statusMessage = AppLocalizations.of(context).listening;
        });

        widget.onRunningChanged?.call(true);

      case SpeechEventType.stopped:
        _velocityController.stop();
        _followDiagnosticsClock.stop();

        if (_manualRepositioning) {
          setState(() {
            _recognitionStarting = false;

            _recognitionRunning = false;

            _controlsVisible = false;

            _statusMessage = AppLocalizations.of(context).ready;
          });

          _resumeAfterManualRepositionIfReady();

          return;
        }

        unawaited(WakelockPlus.disable());

        setState(() {
          _recognitionStarting = false;

          _recognitionRunning = false;

          _controlsVisible = true;

          _statusMessage = AppLocalizations.of(context).ready;
        });

        widget.onRunningChanged?.call(false);

      case SpeechEventType.result:
        if (!_manualRepositioning) {
          _handleSpeechResult(event);
        }

      case SpeechEventType.failed:
        _velocityController.stop();
        _followDiagnosticsClock.stop();

        unawaited(WakelockPlus.disable());

        setState(() {
          _recognitionStarting = false;

          _recognitionRunning = false;

          _manualRepositionPhase = _ManualRepositionPhase.inactive;

          _controlsVisible = true;

          _statusMessage = '';

          _errorMessage = _speechErrorMessage(event.resultCode);
        });

        widget.onRunningChanged?.call(false);
    }
  }

  // ==========================================================================
  // _handleSpeechActivitySnapshot
  // ==========================================================================
  //
  // Diagnostic hypothesis only: count sustained VAD speech after an observed
  // recognition gap begins. Silence and new speech runs suspend/rebase the
  // active proposal. No scroll or matcher updates occur here.
  // ==========================================================================
  void _handleSpeechActivitySnapshot(
    TeleprompterSpeechActivitySnapshot snapshot,
  ) {
    if (!_recognitionRunning || _manualRepositioning) return;

    _velocityController.observeSpeechActivity(
      speechDetected: snapshot.speechDetected,
      elapsedMs: _followDiagnosticsClock.elapsedMilliseconds,
    );

    _speechGapEstimator.observeActivity(
      sustainedSpeechMilliseconds: snapshot.sustainedSpeechMilliseconds,
      speechDetected: snapshot.speechDetected,
      speechRunId: snapshot.speechRunId,
    );

    final elapsedMs = _followDiagnosticsClock.elapsedMilliseconds;
    final noAdvanceMs = elapsedMs - _lastPositionAdvanceMs;
    if (noAdvanceMs < _positionStallThresholdMs) return;

    // Anchor at the point a gap is observed, not at the last match.
    if (!_speechGapEstimator.gapActive) {
      _speechGapEstimator.beginGap();
      _logger.fine(
        'TP_FALLBACK_ESTIMATE'
        '|event=gap_begin'
        '|elapsed_ms=$elapsedMs'
        '|confirmed_word=${_matcher.currentWordIndex}'
        '|no_advance_ms=$noAdvanceMs'
        '|mode=diagnostic_only',
      );
    }

    // Evaluate on each snapshot; only logging is throttled.
    final estimate = _speechGapEstimator.estimate(
      wordsPerMinute: _readingRateEstimator.wordsPerMinute,
      wordCount: _teleprompterScriptDocument.wordCount,
    );
    if (elapsedMs - _lastGapLogMs < 1000) return;
    _lastGapLogMs = elapsedMs;
    _logger.fine(
      'TP_FALLBACK_ESTIMATE'
      '|event=snapshot'
      '|elapsed_ms=$elapsedMs'
      '|no_advance_ms=$noAdvanceMs'
      '|confirmed_word=${_matcher.currentWordIndex}'
      '|estimated_word=${estimate.estimatedWordIndex}'
      '|estimated_words=${estimate.estimatedWords.toStringAsFixed(2)}'
      '|speech_during_gap_ms=${estimate.speechDuringGapMs}'
      '|vad_speech_detected=${snapshot.speechDetected}'
      '|speech_run_id=${snapshot.speechRunId}'
      '|would_authorize=${estimate.proposalAuthorized}'
      '|reason=${estimate.reason}'
      '|rate_wpm=${_readingRateEstimator.wordsPerMinute.toStringAsFixed(1)}'
      '|mode=diagnostic_only',
    );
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

    final elapsedMs = _followDiagnosticsClock.elapsedMilliseconds;
    final deltaWords = currentWordIndex - previousWordIndex;
    final noAdvanceMs = elapsedMs - _lastPositionAdvanceMs;

    if (deltaWords > 0) {
      if (_positionStallReported) {
        final estimateBeforeRecovery = _speechGapEstimator.estimate(
          wordsPerMinute: _readingRateEstimator.wordsPerMinute,
          wordCount: _teleprompterScriptDocument.wordCount,
        );
        final peakAuthorized = _speechGapEstimator.highestAuthorizedWordIndex;
        _logger.fine(
          'TP_FALLBACK_ESTIMATE'
          '|event=recovery'
          '|elapsed_ms=$elapsedMs'
          '|confirmed_before=$previousWordIndex'
          '|active_estimated_word=${estimateBeforeRecovery.estimatedWordIndex}'
          '|active_authorized=${estimateBeforeRecovery.proposalAuthorized}'
          '|peak_authorized_word=${peakAuthorized ?? -1}'
          '|actual_word=$currentWordIndex'
          '|peak_error_words=${peakAuthorized == null ? "na" : peakAuthorized - currentWordIndex}'
          '|mode=diagnostic_only',
        );
        _logger.fine(
          'TP_FOLLOW'
          '|event=position_stall_end'
          '|elapsed_ms=$elapsedMs'
          '|no_advance_ms=$noAdvanceMs'
          '|jump_words=$deltaWords'
          '|previous=$previousWordIndex'
          '|current=$currentWordIndex',
        );
        _logger.fine(
          'TP_PACE|event=stall_end'
          '|duration_ms=$noAdvanceMs'
          '|estimated_words=${_readingRateEstimator.estimatedWordsSinceMatch(noAdvanceMs).toStringAsFixed(1)}'
          '|rate_wpm=${_readingRateEstimator.wordsPerMinute.toStringAsFixed(1)}'
          '|learned=${_readingRateEstimator.hasLearnedRate}'
          '|actual_jump_words=$deltaWords',
        );
        _positionStallReported = false;
      }
      _lastPositionAdvanceMs = elapsedMs;
    } else if (!_positionStallReported &&
        noAdvanceMs >= _positionStallThresholdMs) {
      // Observed at a result event, not at the instant the threshold elapsed.
      _positionStallReported = true;
      _logger.fine(
        'TP_FOLLOW'
        '|event=position_stall_observed'
        '|elapsed_ms=$elapsedMs'
        '|no_advance_ms=$noAdvanceMs'
        '|current=$currentWordIndex',
      );
      _logger.fine(
        'TP_PACE|event=stall_start'
        '|duration_ms=$noAdvanceMs'
        '|estimated_words=${_readingRateEstimator.estimatedWordsSinceMatch(noAdvanceMs).toStringAsFixed(1)}'
        '|rate_wpm=${_readingRateEstimator.wordsPerMinute.toStringAsFixed(1)}'
        '|learned=${_readingRateEstimator.hasLearnedRate}',
      );
    }

    if (deltaWords > 0) {
      _speechGapEstimator.confirm(wordIndex: currentWordIndex);
      _readingRateEstimator.observeConfirmedPosition(
        wordIndex: currentWordIndex,
        elapsedMs: elapsedMs,
      );
    }

    final firstVelocityAnchor =
        result.matched && _velocityController.confirmedWordIndex == null;
    if (result.matched && (deltaWords > 0 || firstVelocityAnchor)) {
      _velocityController.observeConfirmedWord(
        wordIndex: currentWordIndex,
        elapsedMs: elapsedMs,
      );
    }

    _logger.fine(
      'TP_MATCH'
      '|elapsed_ms=$elapsedMs'
      '|no_advance_ms=${elapsedMs - _lastPositionAdvanceMs}'
      '|delta_words=$deltaWords'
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
  //   Builds the temporary model-management overlay shown when speech support
  //   is not yet available.
  //
  // ==========================================================================
  Widget _buildModelControls() {
    final localizations = AppLocalizations.of(context);

    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.black.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(20),
          elevation: 8,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_modelDownloading) ...[
                    LinearProgressIndicator(
                      value: _modelDownloadProgress > 0
                          ? _modelDownloadProgress
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(localizations.downloadingSpeechModel),
                  ] else if (_modelCheckComplete) ...[
                    Text(
                      localizations.speechModelDownloadExplanation,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _downloadModel,
                      icon: const Icon(Icons.download),
                      label: Text(localizations.downloadSpeechModelButton),
                    ),
                  ] else ...[
                    const CircularProgressIndicator(),
                  ],
                  if (_errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the teleprompter as an immersive display with controls layered on
  //   top only while the session is paused.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final canSeek = !_recognitionRunning && !_recognitionStarting;

    final canResume =
        _modelInstalled &&
        _speechEngineReady &&
        !_recognitionRunning &&
        !_recognitionStarting;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: Colors.black,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _handleTeleprompterTap,
            child: TeleprompterView(
              teleprompterScriptDocument: _teleprompterScriptDocument,
              currentWordIndex: _currentWordIndex,
              positionRequestId: _teleprompterPositionRequestId,
              velocityFollowingActive:
                  _recognitionRunning &&
                  !_manualRepositioning &&
                  !_controlsVisible,
              velocityController: _velocityController,
              velocityElapsedMilliseconds: () =>
                  _followDiagnosticsClock.elapsedMilliseconds,
              velocityBaseWordsPerMinute: () =>
                  _readingRateEstimator.wordsPerMinute,
              fontSize: _displayPreferences.fontSize,
              textWidthFraction: _displayPreferences.textWidthFraction,
              mirrorText: _displayPreferences.mirrorText,
              showCurrentWordIndicator:
                  _displayPreferences.showCurrentWordIndicator,
              manualScrollingEnabled:
                  _recognitionRunning || _manualRepositioning,
              manualRepositioning: _manualRepositioning,
              onManualScrollStart: _handleManualScrollStart,
              onManualScrollEnd: _handleManualScrollEnd,
            ),
          ),
        ),
        if (!_modelInstalled) _buildModelControls(),
        if (_modelInstalled && _controlsVisible)
          TeleprompterTransportOverlay(
            currentWordIndex: _currentWordIndex,
            wordCount: _teleprompterScriptDocument.wordCount,
            hasStartedOnce: _hasStartedOnce,
            canSeek: canSeek,
            canResume: canResume,
            statusMessage: _statusMessage,
            errorMessage: _errorMessage,
            fontSize: _displayPreferences.fontSize,
            textWidthFraction: _displayPreferences.textWidthFraction,
            mirrorText: _displayPreferences.mirrorText,
            showCurrentWordIndicator:
                _displayPreferences.showCurrentWordIndicator,
            onFontSizeChanged: _updateFontSize,
            onFontSizeChangeEnd: (_) {
              unawaited(_saveDisplayPreferences());
            },
            onTextWidthFractionChanged: _updateTextWidthFraction,
            onTextWidthFractionChangeEnd: (_) {
              unawaited(_saveDisplayPreferences());
            },
            onMirrorTextChanged: _updateMirrorText,
            onShowCurrentWordIndicatorChanged: _updateShowCurrentWordIndicator,
            onSeek: _setTeleprompterPosition,
            onJumpToStart: _jumpToStart,
            onJumpToEnd: _jumpToEnd,
            onResume: () {
              unawaited(_startRecognition());
            },
          ),
      ],
    );
  }
}
