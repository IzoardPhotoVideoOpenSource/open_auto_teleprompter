import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:logging/logging.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../logging/logging_config.dart';
import '../l10n/app_localizations.dart';
import '../matching/script_matcher.dart';
import '../models/teleprompter_document.dart';
import '../matching/teleprompter_reading_rate_estimator.dart';
import '../matching/teleprompter_speech_gap_estimator.dart';
import '../speech/teleprompter_speech_activity_snapshot.dart';
import '../speech/audio_input_health.dart';
import '../speech/model_download_event.dart';
import '../speech/sherpa_speech_engine.dart';
import '../speech/speech_event.dart';
import '../speech/teleprompter_script_hotwords.dart';
import '../settings/teleprompter_display_settings.dart';
import '../widgets/application_navigation_menu.dart';
import 'teleprompter_presentation_state.dart';
import 'teleprompter_presentation_status.dart';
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
//
// ============================================================================
class TeleprompterSessionView extends StatefulWidget {
  final TeleprompterDocument teleprompterScriptDocument;

  final String teleprompterScriptLanguageTag;

  final VoidCallback onChangeTeleprompterScript;

  final VoidCallback onOpenSettings;
  final TeleprompterDisplayPreferences displayPreferences;
  final ValueChanged<TeleprompterDisplayPreferences>
  onDisplayPreferencesChanged;
  final VoidCallback onSaveDisplayPreferences;

  const TeleprompterSessionView({
    super.key,
    required this.teleprompterScriptDocument,
    required this.teleprompterScriptLanguageTag,
    required this.onChangeTeleprompterScript,
    required this.onOpenSettings,
    required this.displayPreferences,
    required this.onDisplayPreferencesChanged,
    required this.onSaveDisplayPreferences,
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
//     - pause and reveal controls when the hamburger menu is opened;
//     - keep the display awake only while recognition is running and visible;
//     - coordinate swipe-to-reposition transport while preserving immersion;
//     - coordinate manual script positioning with the matcher.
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

  late final SherpaSpeechEngine _speechEngine;

  late final AppLifecycleListener _appLifecycleListener;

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

  // Display-only observation; never used to control the recognition lifecycle.
  final ValueNotifier<bool> _headerSpeechDetected = ValueNotifier(false);
  AudioInputHealth _inputHealth = AudioInputHealth.inactive;

  // A newly selected script starts once the required speech model is ready.
  // Foreground return can re-arm this while the model is still preparing.
  bool _initialStartPending = true;

  // A dismissal or foreground return during asynchronous microphone shutdown resumes only after
  // the speech engine confirms that the previous session has stopped.
  bool _resumeWhenStopped = false;

  _ManualRepositionPhase _manualRepositionPhase =
      _ManualRepositionPhase.inactive;

  bool get _manualRepositioning =>
      _manualRepositionPhase != _ManualRepositionPhase.inactive;

  bool _appVisible = true;
  bool _nativeActivityVisibilityKnown = false;
  bool _overlaySupported = false;
  int _activityVisibilityRevision = 0;

  // Optional Android overlay rendering surface for this session.
  static const _overlayChannel = MethodChannel(
    'com.izoardphoto.openautoteleprompter/overlay',
  );
  // A replacement session may mount before the previous session is disposed.
  // Only the session that installed the current handler may remove it.
  static Object _overlayHandlerOwner = Object();
  final Object _overlayHandlerToken = Object();
  bool get _androidOverlay =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  TeleprompterPresentationState _presentationState =
      TeleprompterPresentationState.normal;

  // Bound activation even if the native service never acknowledges startup.
  Timer? _overlayActivationTimeout;

  Future<void> _loadOverlayCapabilities() async {
    final revision = _activityVisibilityRevision;
    try {
      final capabilities = await _overlayChannel.invokeMapMethod<String, bool>(
        'capabilities',
      );
      if (!mounted || capabilities == null) {
        return;
      }
      setState(() => _overlaySupported = capabilities['overlay'] == true);
      if (revision == _activityVisibilityRevision &&
          capabilities.containsKey('activityVisible')) {
        _handleNativeActivityVisibility(
          capabilities['activityVisible'] == true,
        );
      }
    } on PlatformException catch (error) {
      _logger.warning('TP_OVERLAY|event=capability_query_failed|error=$error');
    } on MissingPluginException {
      // Conventional presentation remains available without the native host.
    }
  }

  void _handleNativeActivityVisibility(bool visible) {
    _activityVisibilityRevision++;
    _nativeActivityVisibilityKnown = true;
    if (visible) {
      _handleAppResumed();
    } else {
      _handleAppHidden();
    }
  }

  bool _overlayHeaderActionPending = false;

  Future<void> _requestOverlayHeaderAction(String method) async {
    if (_overlayHeaderActionPending ||
        _controlsVisible ||
        _presentationState != TeleprompterPresentationState.overlayVisible) {
      return;
    }
    setState(() => _overlayHeaderActionPending = true);
    try {
      final accepted = await _overlayChannel.invokeMethod<bool>(method);
      if (accepted != true) {
        _logger.warning(
          'TP_OVERLAY|event=header_action_rejected|method=$method',
        );
      }
    } on PlatformException catch (error) {
      _logger.warning(
        'TP_OVERLAY|event=header_action_failed|method=$method|error=$error',
      );
    } on MissingPluginException {
      _logger.warning(
        'TP_OVERLAY|event=header_action_unavailable|method=$method',
      );
    } finally {
      if (mounted) {
        setState(() => _overlayHeaderActionPending = false);
      }
    }
  }

  Future<void> _hideOverlayPresentation() async {
    if (_presentationState != TeleprompterPresentationState.overlayVisible) {
      throw PlatformException(code: 'INVALID_HIDE_STATE');
    }
    _resumeWhenStopped = false;
    _initialStartPending = false;
    _velocityController.stop();
    setState(() {
      _presentationState = _controlsVisible && !_manualRepositioning
          ? TeleprompterPresentationState.overlayHiddenPaused
          : TeleprompterPresentationState.overlayHidden;
      _manualRepositionPhase = _ManualRepositionPhase.inactive;
    });
    if (!await _speechEngine.stopRecognitionConfirmed()) {
      throw PlatformException(code: 'AUDIO_RELEASE_UNCONFIRMED');
    }
    _logger.fine('TP_OVERLAY|event=audio_paused_for_camera');
  }

  Future<bool> _restoreOverlayPresentation() async {
    final previous = _presentationState;
    if (previous != TeleprompterPresentationState.overlayHidden &&
        previous != TeleprompterPresentationState.overlayHiddenPaused) {
      return false;
    }
    setState(
      () => _presentationState = TeleprompterPresentationState.overlayVisible,
    );
    if (previous == TeleprompterPresentationState.overlayHiddenPaused) {
      return false;
    }
    await _startRecognition();
    return _recognitionRunning || _recognitionStarting;
  }

  void _rejectOverlayActivation() {
    if (!mounted ||
        _presentationState != TeleprompterPresentationState.overlayActivating) {
      return;
    }
    _overlayActivationTimeout?.cancel();
    setState(() => _presentationState = TeleprompterPresentationState.normal);
    if (!_appVisible) {
      _handleAppHidden();
    }
  }

  bool get _canStartOverlay =>
      _overlaySupported &&
      _modelInstalled &&
      _speechEngineReady &&
      !_recognitionStarting &&
      _recognitionRunning &&
      !_controlsVisible &&
      !_manualRepositioning &&
      _presentationState == TeleprompterPresentationState.normal &&
      _appVisible;

  Future<void> _startOverlayPresentation() async {
    if (!_canStartOverlay) {
      return;
    }
    final languageCode = Localizations.localeOf(context).languageCode;
    setState(
      () =>
          _presentationState = TeleprompterPresentationState.overlayActivating,
    );
    _overlayActivationTimeout?.cancel();
    _overlayActivationTimeout = Timer(const Duration(seconds: 12), () {
      if (mounted &&
          _presentationState ==
              TeleprompterPresentationState.overlayActivating) {
        _logger.warning('TP_OVERLAY|event=activation_timeout');
        unawaited(_stopOverlayPresentation());
      }
    });
    try {
      final accepted = await _overlayChannel.invokeMethod<bool>(
        'start',
        languageCode,
      );
      if (accepted != true) {
        _rejectOverlayActivation();
      }
    } on PlatformException catch (error) {
      _logger.warning('TP_OVERLAY|event=start_failed|error=$error');
      _rejectOverlayActivation();
    } on MissingPluginException {
      _rejectOverlayActivation();
    }
  }

  Future<void> _stopOverlayPresentation({bool nativeRequested = false}) async {
    if (!nativeRequested && !_presentationState.hasOverlay) {
      return;
    }
    if (!nativeRequested) {
      try {
        if (await _overlayChannel.invokeMethod<bool>('requestStop') == true) {
          return;
        }
      } on PlatformException catch (error) {
        _logger.warning('TP_OVERLAY|event=request_stop_failed|error=$error');
      } on MissingPluginException {
        // No native host in widget tests.
      }
    }
    if (_presentationState == TeleprompterPresentationState.overlayStopping) {
      throw PlatformException(code: 'SHUTDOWN_ALREADY_PENDING');
    }
    _overlayActivationTimeout?.cancel();
    _resumeWhenStopped = false;
    _initialStartPending = false;
    _velocityController.stop();
    setState(() {
      _presentationState = TeleprompterPresentationState.overlayStopping;
      _manualRepositionPhase = _ManualRepositionPhase.inactive;
    });
    if (!await _speechEngine.stopRecognitionConfirmed()) {
      _logger.warning('TP_OVERLAY|event=audio_release_unconfirmed');
      if (nativeRequested) {
        throw PlatformException(code: 'AUDIO_RELEASE_UNCONFIRMED');
      }
      await _overlayChannel.invokeMethod<void>('failClosed');
      return;
    }
    if (mounted) {
      setState(() => _presentationState = TeleprompterPresentationState.normal);
      _resumeNormalPresentation();
    }
  }

  // A newly selected script opens directly in presentation mode. Controls
  // are shown only after an explicit menu action or an actionable startup failure.
  bool _controlsVisible = false;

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

  TeleprompterDisplayPreferences get _displayPreferences =>
      widget.displayPreferences;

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
    if (_androidOverlay) {
      _overlayHandlerOwner = _overlayHandlerToken;
      _overlayChannel.setMethodCallHandler((call) async {
        if (!mounted) {
          throw PlatformException(code: 'SESSION_DISPOSED');
        }
        if (call.method == 'activityVisible') {
          _handleNativeActivityVisibility(call.arguments == true);
        } else if (call.method == 'activated') {
          if (_presentationState ==
              TeleprompterPresentationState.overlayActivating) {
            _overlayActivationTimeout?.cancel();
            setState(
              () => _presentationState =
                  TeleprompterPresentationState.overlayVisible,
            );
          }
        } else if (call.method == 'stopped') {
          await _stopOverlayPresentation(nativeRequested: true);
          return true;
        } else if (call.method == 'hidden') {
          await _hideOverlayPresentation();
          return true;
        } else if (call.method == 'restored') {
          return await _restoreOverlayPresentation();
        }
        return null;
      });
    }

    _appLifecycleListener = AppLifecycleListener(
      onHide: () {
        if (!_nativeActivityVisibilityKnown) {
          _handleAppHidden();
        }
      },
      onResume: () {
        if (!_nativeActivityVisibilityKnown) {
          _handleAppResumed();
        }
      },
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
      _speechEngine.audioHealthEvents.listen((health) {
        if (mounted) {
          setState(() => _inputHealth = health);
        }
      }),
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

    if (_androidOverlay) {
      unawaited(_loadOverlayCapabilities());
    }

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
    _overlayActivationTimeout?.cancel();
    final disposingOverlay =
        _androidOverlay &&
        _presentationState != TeleprompterPresentationState.normal;
    if (_androidOverlay &&
        identical(_overlayHandlerOwner, _overlayHandlerToken)) {
      _overlayChannel.setMethodCallHandler(null);
      _overlayHandlerOwner = Object();
    }
    _velocityController.stop();
    _resumeWhenStopped = false;
    _initialStartPending = false;
    _appLifecycleListener.dispose();

    WakelockPlus.disable();

    unawaited(
      (disposingOverlay ? _disposeOverlaySession() : _speechEngine.dispose())
          .catchError((Object error, StackTrace trace) {
            _logger.warning('TP_AUDIO|event=dispose_failed|error=$error');
          }),
    );

    for (final subscription in _speechEventSubscriptions) {
      unawaited(subscription.cancel());
    }

    _headerSpeechDetected.dispose();
    super.dispose();
  }

  // The native service hides immediately and retains its watchdog until this
  // disposed session explicitly confirms microphone release. Do not touch
  // widget state or the channel handler after disposal.
  Future<void> _disposeOverlaySession() async {
    var released = false;
    try {
      await _overlayChannel.invokeMethod<bool>('beginSessionDisposal');
      released = await _speechEngine.stopRecognitionConfirmed().timeout(
        const Duration(seconds: 10),
      );
      if (!released) {
        await _overlayChannel.invokeMethod<void>('failClosed');
        return;
      }
      await _overlayChannel.invokeMethod<void>('completeSessionDisposal', true);
    } catch (error) {
      _logger.warning('TP_OVERLAY|event=dispose_failed|error=$error');
      if (!released) {
        await _overlayChannel.invokeMethod<void>('failClosed');
      }
    } finally {
      await _speechEngine.dispose();
    }
  }

  // ==========================================================================
  // _handleAppHidden
  // ==========================================================================
  //
  // Purpose:
  //   Releases the screen wakelock when the application is no longer visible.
  //
  //   A genuinely hidden conventional presentation must stop capture.
  //   A native overlay has its own explicit hide/stop lifecycle.
  //
  // ==========================================================================
  void _handleAppHidden() {
    _appVisible = false;

    unawaited(WakelockPlus.disable());
    if (_presentationState == TeleprompterPresentationState.normal) {
      _resumeWhenStopped = false;
      _initialStartPending = false;
      _velocityController.stop();
      setState(() {
        _manualRepositionPhase = _ManualRepositionPhase.inactive;
      });
      if (_recognitionRunning || _recognitionStarting) {
        unawaited(_speechEngine.stopRecognition());
      }
    }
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
    if (!mounted) {
      return;
    }
    final wasVisible = _appVisible;
    setState(() => _appVisible = true);

    if (!wasVisible &&
        _presentationState == TeleprompterPresentationState.normal) {
      _resumeNormalPresentation();
    } else if (_recognitionRunning) {
      unawaited(WakelockPlus.enable());
    }
  }

  // Recognition intent survives a lifecycle interruption. A menu pause
  // does not. Native overlay restoration remains a separate operation.
  void _resumeNormalPresentation() {
    if (!_presentationState.shouldResumeInForeground(
      appVisible: _appVisible,
      menuVisible: _controlsVisible,
    )) {
      return;
    }

    if (!_speechEngineReady) {
      _initialStartPending = true;
      return;
    }

    if (_recognitionRunning || _recognitionStarting) {
      _resumeWhenStopped = true;
      return;
    }

    unawaited(_startRecognition());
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

      if (!_speechEngineReady) {
        _errorMessage = _speechErrorMessage(resultCode);
        _controlsVisible = true;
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
        });

      case ModelDownloadEventType.progress:
        setState(() {
          _modelDownloading = true;

          _modelDownloadProgress = event.progressFraction;
        });

      case ModelDownloadEventType.completed:
        setState(() {
          _modelDownloading = false;

          _modelDownloadProgress = 1;

          _modelInstalled = true;

          _errorMessage = '';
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
  //   A new script starts without showing the overlay. If the engine fails,
  //   the menu is shown so the error and available actions are accessible.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    if (!mounted ||
        _controlsVisible ||
        !_presentationState.allowsRecognition(appVisible: _appVisible) ||
        !_modelInstalled ||
        !_speechEngineReady ||
        _recognitionRunning ||
        _recognitionStarting) {
      return;
    }

    _headerSpeechDetected.value = false;
    setState(() {
      _recognitionStarting = true;

      _errorMessage = '';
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
  //   Menu visibility is controlled separately by the caller.
  //
  // ==========================================================================
  Future<void> _pauseRecognition() async {
    if (!_recognitionRunning) {
      return;
    }

    _velocityController.stop();
    await _speechEngine.stopRecognition();
  }

  void _openPresentationMenu() {
    if (!_recognitionRunning ||
        _manualRepositioning ||
        _controlsVisible ||
        (_presentationState != TeleprompterPresentationState.normal &&
            _presentationState !=
                TeleprompterPresentationState.overlayVisible)) {
      return;
    }
    _resumeWhenStopped = false;
    setState(() => _controlsVisible = true);
    unawaited(_pauseRecognition());
  }

  // Dismissing the menu resumes the current take without requiring a
  // transport button. Never race the speech engine's stop/start lifecycle.
  void _dismissPresentationMenu() {
    if (!_modelInstalled || !_speechEngineReady || _manualRepositioning) {
      return;
    }

    setState(() => _controlsVisible = false);
    if (_recognitionRunning || _recognitionStarting) {
      _resumeWhenStopped = true;
      return;
    }

    unawaited(_startRecognition());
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
    if (_teleprompterScriptDocument.wordCount == 0) {
      return;
    }

    // The paused operational panel has no seek slider. A drag in the script
    // itself must reposition the matcher without restarting recognition.
    if (!_manualRepositioning) {
      if (!_recognitionRunning && !_recognitionStarting) {
        _applyTeleprompterPosition(wordIndex, repositionView: true);
      }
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
        if (!_presentationState.allowsRecognition(appVisible: _appVisible)) {
          unawaited(_speechEngine.stopRecognition());
          return;
        }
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

          _errorMessage = '';
        });

      case SpeechEventType.stopped:
        _velocityController.stop();
        _followDiagnosticsClock.stop();

        if (_manualRepositioning) {
          setState(() {
            _recognitionStarting = false;

            _recognitionRunning = false;

            _controlsVisible = false;
          });

          _resumeAfterManualRepositionIfReady();

          return;
        }

        unawaited(WakelockPlus.disable());

        setState(() {
          _recognitionStarting = false;

          _recognitionRunning = false;
        });

        if (_resumeWhenStopped) {
          _resumeWhenStopped = false;
          if (!_controlsVisible) {
            unawaited(_startRecognition());
          }
        }

      case SpeechEventType.result:
        if (!_manualRepositioning) {
          _handleSpeechResult(event);
        }

      case SpeechEventType.failed:
        if (_presentationState.hasOverlay) {
          unawaited(_stopOverlayPresentation());
        }
        _resumeWhenStopped = false;
        _velocityController.stop();
        _followDiagnosticsClock.stop();

        unawaited(WakelockPlus.disable());

        setState(() {
          _recognitionStarting = false;

          _recognitionRunning = false;

          _manualRepositionPhase = _ManualRepositionPhase.inactive;

          _controlsVisible = true;

          _errorMessage = _speechErrorMessage(event.resultCode);
        });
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
    if (!mounted || !_recognitionRunning || _manualRepositioning) {
      return;
    }

    _headerSpeechDetected.value = snapshot.speechDetected;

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
    if (noAdvanceMs < _positionStallThresholdMs) {
      return;
    }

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
    if (elapsedMs - _lastGapLogMs < 1000) {
      return;
    }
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
  // A final ASR hypothesis can arrive after VAD has detected silence. Do not
  // let stale words from the preceding passage match into the next passage
  // across an explicit stage direction or Markdown heading. This restriction
  // is lifted automatically as soon as VAD detects speech again.
  int? _silentNonSpokenMatchLimit() {
    if (!_velocityController.speechSilenceDetected) {
      return null;
    }

    final currentIndex = _matcher.currentWordIndex;
    final lineIndex = _teleprompterScriptDocument.lineIndexForWord(
      currentIndex,
    );
    if (lineIndex < 0) {
      return null;
    }

    final lines = _teleprompterScriptDocument.lines;
    final currentLine = lines[lineIndex];
    if (!currentLine.isSpoken) {
      return null;
    }

    var containsExplicitTransition = false;
    var index = lineIndex + 1;
    while (index < lines.length && !lines[index].isSpoken) {
      if (lines[index].isStageDirection || lines[index].isHeading) {
        containsExplicitTransition = true;
      }
      index++;
    }

    if (!containsExplicitTransition || index >= lines.length) {
      return null;
    }

    return currentLine.startWordIndex + currentLine.words.length - 1;
  }

  void _handleSpeechResult(SpeechEvent event) {
    if (event.text.isEmpty) {
      return;
    }

    final previousWordIndex = _matcher.currentWordIndex;

    final silentMatchLimit = _silentNonSpokenMatchLimit();
    final result = _matcher.processTranscript(
      event.text,
      isFinal: event.isFinal,
      maximumWordIndex: silentMatchLimit,
    );
    if (silentMatchLimit != null && event.isFinal) {
      _logger.fine(
        'TP_MATCH|event=silent_boundary_guard'
        '|maximum_word=$silentMatchLimit'
        '|current=${_matcher.currentWordIndex}',
      );
    }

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
    return TeleprompterModelDownloadOverlay(
      downloading: _modelDownloading,
      progress: _modelDownloadProgress,
      checkComplete: _modelCheckComplete,
      errorMessage: _errorMessage,
      onDownload: _downloadModel,
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Keeps a stationary header and a separate scrolling viewport in both
  //   presentation modes. Navigation remains layered above both.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final normalPresentation = !_presentationState.hasOverlay;
    final menuEnabled =
        _recognitionRunning &&
        !_manualRepositioning &&
        !_controlsVisible &&
        _modelInstalled &&
        (_presentationState == TeleprompterPresentationState.normal ||
            _presentationState == TeleprompterPresentationState.overlayVisible);
    final status = TeleprompterRecognitionStatus.resolve(
      hasError: _errorMessage.isNotEmpty,
      paused:
          _controlsVisible ||
          _manualRepositioning ||
          !_presentationState.allowsRecognition(appVisible: _appVisible),
      preparing:
          !_modelInstalled || !_speechEngineReady || _recognitionStarting,
      running: _recognitionRunning,
      audioUnavailable:
          _inputHealth == AudioInputHealth.missing ||
          _inputHealth == AudioInputHealth.digitalSilence,
    );
    final menuButton = IconButton(
      key: const Key('presentation-menu-button'),
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      onPressed: menuEnabled ? _openPresentationMenu : null,
      icon: const Icon(Icons.menu),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        TeleprompterPresentationLayout(
          overlay: !normalPresentation,
          preferences: _displayPreferences,
          header: normalPresentation
              ? Row(
                  children: [
                    menuButton,
                    Expanded(
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _headerSpeechDetected,
                        builder: (context, speechDetected, child) =>
                            TeleprompterPresentationStatus(
                              status: status,
                              speechDetected: speechDetected,
                              wordIndex: _currentWordIndex,
                              wordCount: _teleprompterScriptDocument.wordCount,
                            ),
                      ),
                    ),
                    TeleprompterOverlayActivationButton(
                      supported: _overlaySupported,
                      enabled: _canStartOverlay,
                      onActivate: () => unawaited(_startOverlayPresentation()),
                    ),
                  ],
                )
              : Row(
                  children: [
                    menuButton,
                    ValueListenableBuilder<bool>(
                      valueListenable: _headerSpeechDetected,
                      builder: (context, speechDetected, child) =>
                          TeleprompterMicrophoneIndicator(
                            status: status,
                            speechDetected: speechDetected,
                          ),
                    ),
                    const Spacer(),
                    TeleprompterOverlayHeaderActions(
                      enabled:
                          _presentationState ==
                              TeleprompterPresentationState.overlayVisible &&
                          !_controlsVisible &&
                          !_overlayHeaderActionPending,
                      onHide: () =>
                          unawaited(_requestOverlayHeaderAction('requestHide')),
                      onReturn: () => unawaited(
                        _requestOverlayHeaderAction('requestReturn'),
                      ),
                    ),
                  ],
                ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            child: TeleprompterView(
              teleprompterScriptDocument: _teleprompterScriptDocument,
              currentWordIndex: _currentWordIndex,
              positionRequestId: _teleprompterPositionRequestId,
              velocityFollowingActive:
                  _presentationState.allowsRecognition(
                    appVisible: _appVisible,
                  ) &&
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
                  !_controlsVisible &&
                  _presentationState.allowsManualScrolling &&
                  (_recognitionRunning ||
                      _manualRepositioning ||
                      (_speechEngineReady && !_recognitionStarting)),
              manualRepositioning: _manualRepositioning,
              onManualScrollStart: _handleManualScrollStart,
              onManualScrollEnd: _handleManualScrollEnd,
            ),
          ),
        ),
        if (!_modelInstalled) _buildModelControls(),
        if (_modelInstalled && _controlsVisible)
          ApplicationNavigationMenu(
            preferences: _displayPreferences,
            showApplicationActions:
                _presentationState == TeleprompterPresentationState.normal,
            showOverlayOpacity: _overlaySupported,
            menuLabel: AppLocalizations.of(context).applicationMenuTitle,
            displayLabel: AppLocalizations.of(context).displayControlsTooltip,
            loadScriptLabel: AppLocalizations.of(context).openScriptButton,
            canDismiss: _speechEngineReady && !_recognitionStarting,
            errorMessage: _errorMessage,
            onDismiss: _dismissPresentationMenu,
            onLoadScript: widget.onChangeTeleprompterScript,
            onOpenSettings: widget.onOpenSettings,
            onPreferencesChanged: widget.onDisplayPreferencesChanged,
            onSavePreferences: widget.onSaveDisplayPreferences,
          ),
      ],
    );
  }
}

/// Normal presentation only: unsupported platforms have no activation control.
class TeleprompterOverlayActivationButton extends StatelessWidget {
  const TeleprompterOverlayActivationButton({
    super.key,
    required this.supported,
    required this.enabled,
    required this.onActivate,
  });

  final bool supported;
  final bool enabled;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    if (!supported) {
      return const SizedBox.shrink();
    }
    return IconButton(
      key: const Key('overlay-activate-button'),
      tooltip: AppLocalizations.of(context).startOverlayTooltip,
      onPressed: enabled ? onActivate : null,
      icon: const Icon(Icons.open_in_new),
    );
  }
}

/// Overlay-only actions. The native host owns all window transitions.
class TeleprompterOverlayHeaderActions extends StatelessWidget {
  const TeleprompterOverlayHeaderActions({
    super.key,
    required this.enabled,
    required this.onHide,
    required this.onReturn,
  });

  final bool enabled;
  final VoidCallback onHide;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('overlay-hide-button'),
          tooltip: localizations.hideOverlayTooltip,
          onPressed: enabled ? onHide : null,
          icon: const Icon(Icons.visibility_off),
        ),
        IconButton(
          key: const Key('overlay-return-button'),
          tooltip: localizations.returnToNormalTooltip,
          onPressed: enabled ? onReturn : null,
          icon: const Icon(Icons.fullscreen),
        ),
      ],
    );
  }
}

/// Retains the same scrolling child and its state across host changes.
/// The header and viewport have separate backgrounds, avoiding stacked alpha.
class TeleprompterPresentationLayout extends StatelessWidget {
  const TeleprompterPresentationLayout({
    super.key,
    required this.overlay,
    required this.preferences,
    required this.header,
    required this.child,
  });

  final bool overlay;
  final TeleprompterDisplayPreferences preferences;
  final Widget header;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ColoredBox(
          key: const Key('presentation-header-background'),
          color: Colors.black.withValues(
            alpha: preferences.headerBackgroundOpacity(overlay: overlay),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              key: const Key('presentation-header'),
              height: 48,
              width: double.infinity,
              child: header,
            ),
          ),
        ),
        Expanded(
          key: const Key('presentation-viewport'),
          child: ColoredBox(
            key: const Key('presentation-viewport-background'),
            color: Colors.black.withValues(
              alpha: preferences.backgroundOpacity(overlay: overlay),
            ),
            child: ClipRect(child: child),
          ),
        ),
      ],
    );
  }
}

// Model preparation blocks presentation. Use the identical 52% black scrim
// as the presentation menu, so the teleprompter stays visible but subdued.
// Kept separate from download orchestration for focused widget tests.
class TeleprompterModelDownloadOverlay extends StatelessWidget {
  const TeleprompterModelDownloadOverlay({
    super.key,
    required this.downloading,
    required this.progress,
    required this.checkComplete,
    required this.errorMessage,
    required this.onDownload,
  });

  final bool downloading;
  final double progress;
  final bool checkComplete;
  final String errorMessage;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(
          key: Key('teleprompter-model-download-backdrop'),
          color: Color(0x85000000),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Material(
                key: const Key('teleprompter-model-download-panel'),
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                elevation: 14,
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (downloading) ...[
                        Text(
                          localizations.downloadingSpeechModel,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        LinearProgressIndicator(
                          key: const Key('teleprompter-model-progress'),
                          value: progress > 0 ? progress.clamp(0.0, 1.0) : null,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 16),
                        if (progress > 0)
                          Text(
                            '${(progress.clamp(0.0, 1.0) * 100).round()}%',
                            style: theme.textTheme.titleMedium,
                          ),
                      ] else if (checkComplete) ...[
                        Text(
                          localizations.speechModelDownloadExplanation,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: onDownload,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                          icon: const Icon(Icons.download),
                          label: Text(
                            localizations.downloadSpeechModelButton,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ] else ...[
                        const CircularProgressIndicator(),
                      ],
                      if (errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
