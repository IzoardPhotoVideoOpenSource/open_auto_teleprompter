import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'matching/script_matcher.dart';
import 'speech/sherpa_speech_engine.dart';
import 'speech/speech_engine.dart';
import 'speech/speech_event.dart';
import 'teleprompter/teleprompter_view.dart';

import 'speech/sherpa_model_probe.dart';

// ============================================================================
// Application entry point
// ============================================================================
//
// Purpose:
//   Starts the Flutter application and installs AutoTeleprompterApp as the
//   root widget.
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
//   At this stage the application displays the native speech-recognition and
//   script-matching test screen.
//
// ============================================================================
class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Creates the Material application and selects SpeechTestScreen as the
  //   initial screen.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Teleprompter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const SpeechTestScreen(),
    );
  }
}

// ============================================================================
// SpeechTestScreen
// ============================================================================
//
// Purpose:
//   Provides a temporary development interface for testing:
//
//     • Native Vosk speech recognition.
//     • Flutter <-> Kotlin communication.
//     • Speech-to-script matching.
//
//   This screen will eventually be replaced by the real teleprompter UI.
//
// ============================================================================
class SpeechTestScreen extends StatefulWidget {
  const SpeechTestScreen({super.key});

  // ==========================================================================
  // createState
  // ==========================================================================
  //
  // Purpose:
  //   Creates the mutable state associated with SpeechTestScreen.
  //
  // ==========================================================================
  @override
  State<SpeechTestScreen> createState() => _SpeechTestScreenState();
}

// ============================================================================
// _SpeechTestScreenState
// ============================================================================
//
// Purpose:
//   Coordinates:
//
//     • The platform-independent SpeechEngine.
//     • Asynchronous speech events.
//     • Vosk model management.
//     • The ScriptMatcher.
//     • Temporary diagnostic UI state.
//
//   This class does NOT communicate directly with MethodChannel or
//   EventChannel. Those Android-specific details are encapsulated inside
//   AndroidSpeechEngine.
//
// ============================================================================
class _SpeechTestScreenState extends State<SpeechTestScreen> {
  // --------------------------------------------------------------------------
  // Recognition language
  // --------------------------------------------------------------------------

  static const String _language = 'en-GB';

  // --------------------------------------------------------------------------
  // Test script
  // --------------------------------------------------------------------------
  //
  // Used to verify that recognised speech can be converted into a current
  // script position before we implement the actual teleprompter display.
  //
  static const String _testScript = '''
This is a test of the auto teleprompter.
The words should follow me as I speak.
I am now testing native voice controlled prompting.
The matcher should keep track of my position in the script.
''';

  String? _sherpaStatus;

  // --------------------------------------------------------------------------
  // Speech engine
  // --------------------------------------------------------------------------
  //
  // The rest of this class depends only on the SpeechEngine interface.
  //
  // AndroidSpeechEngine currently implements that interface using the native
  // Kotlin/Vosk speech layer.
  //
  final SpeechEngine _speechEngine = SherpaSpeechEngine();

  // --------------------------------------------------------------------------
  // Script matcher
  // --------------------------------------------------------------------------
  //
  // Converts speech-recognition results into a position within the known
  // teleprompter script.
  //
  final ScriptMatcher _matcher = ScriptMatcher();

  // --------------------------------------------------------------------------
  // Speech event subscription
  // --------------------------------------------------------------------------

  StreamSubscription<SpeechEvent>? _eventSubscription;

  // --------------------------------------------------------------------------
  // Vosk model state
  // --------------------------------------------------------------------------

  bool _modelDownloaded = false;
  bool _checkingModel = true;
  bool _downloading = false;

  double? _downloadProgress;

  // --------------------------------------------------------------------------
  // Speech-recognition state
  // --------------------------------------------------------------------------

  bool _listening = false;

  String _partialText = '';
  String _finalText = '';

  String? _error;

  // --------------------------------------------------------------------------
  // Script-matching state
  // --------------------------------------------------------------------------

  int _matchedWordIndex = -1;
  String? _matchedWord;

  //Temporary method to test the sherpa voice engine
  Future<void> _testSherpa() async {
    setState(() {
      _sherpaStatus = 'Testing Sherpa recognizer...';
    });

    try {
      await SherpaModelProbe.run();

      if (!mounted) return;

      setState(() {
        _sherpaStatus = 'Sherpa recognizer created successfully';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sherpaStatus = 'Sherpa test failed: $e';
      });
    }
  }

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Performs one-time screen initialisation.
  //
  //   This:
  //
  //     1. Loads the test script into ScriptMatcher.
  //     2. Subscribes to SpeechEngine events.
  //     3. Checks whether the required Vosk model is installed.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _matcher.loadScript(_testScript);

    _listenForSpeechEvents();
    _checkModel();
  }

  // ==========================================================================
  // _listenForSpeechEvents
  // ==========================================================================
  //
  // Purpose:
  //   Subscribes to the strongly typed event stream exposed by SpeechEngine.
  //
  //   Platform-specific EventChannel data has already been converted into
  //   SpeechEvent objects by AndroidSpeechEngine.
  //
  // ==========================================================================
  void _listenForSpeechEvents() {
    _eventSubscription = _speechEngine.events.listen(
      _handleSpeechEvent,

      onError: (Object error) {
        if (!mounted) return;

        setState(() {
          _error = error.toString();
        });
      },
    );
  }

  // ==========================================================================
  // _handleSpeechEvent
  // ==========================================================================
  //
  // Purpose:
  //   Processes asynchronous events received from SpeechEngine.
  //
  //   Recognition results are also passed to ScriptMatcher so that the
  //   current position within the test script can be determined.
  //
  // ==========================================================================
  void _handleSpeechEvent(SpeechEvent event) {
    if (!mounted) return;

    switch (event.type) {
      // ----------------------------------------------------------------------
      // Recognition started
      // ----------------------------------------------------------------------

      case SpeechEventType.started:
        setState(() {
          _listening = true;
          _error = null;
        });
        break;

      // ----------------------------------------------------------------------
      // Recognition stopped
      // ----------------------------------------------------------------------

      case SpeechEventType.stopped:
        setState(() {
          _listening = false;
        });
        break;

      // ----------------------------------------------------------------------
      // Recognition result
      // ----------------------------------------------------------------------

      case SpeechEventType.result:
        final String text = event.text ?? '';

        final match = _matcher.processTranscript(text, isFinal: event.isFinal);

        setState(() {
          if (event.isFinal) {
            _finalText = text;
            _partialText = '';
          } else {
            _partialText = text;
          }

          if (match.matched) {
            _matchedWordIndex = match.index;

            _matchedWord = _matcher.currentWord;
          }
        });

        break;

      // ----------------------------------------------------------------------
      // Vosk model download progress
      // ----------------------------------------------------------------------

      case SpeechEventType.downloadProgress:
        final double? progress = event.downloadFraction;

        if (progress != null) {
          setState(() {
            _downloadProgress = progress;
          });
        }

        break;

      // ----------------------------------------------------------------------
      // Native speech error
      // ----------------------------------------------------------------------

      case SpeechEventType.error:
        setState(() {
          _error = event.message ?? 'Unknown speech error';
        });

        break;

      // ----------------------------------------------------------------------
      // Unknown event
      // ----------------------------------------------------------------------

      case SpeechEventType.unknown:
        break;
    }
  }

  // ==========================================================================
  // _checkModel
  // ==========================================================================
  //
  // Purpose:
  //   Asks SpeechEngine whether the Vosk model required for the selected
  //   language is already installed.
  //
  // ==========================================================================
  Future<void> _checkModel() async {
    try {
      final bool downloaded = await _speechEngine.isModelDownloaded(_language);

      if (!mounted) return;

      setState(() {
        _modelDownloaded = downloaded;

        _checkingModel = false;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _checkingModel = false;
        _error = e.message;
      });
    }
  }

  // ==========================================================================
  // _downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Requests that SpeechEngine download and install the Vosk model required
  //   for the selected language.
  //
  //   Download progress arrives asynchronously as SpeechEvent objects.
  //
  // ==========================================================================
  Future<void> _downloadModel() async {
    setState(() {
      _downloading = true;
      _downloadProgress = null;
      _error = null;
    });

    try {
      await _speechEngine.downloadModel(_language);

      if (!mounted) return;

      setState(() {
        _modelDownloaded = true;
        _downloading = false;
        _downloadProgress = 1.0;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _downloading = false;
        _error = e.message;
      });
    }
  }

  // ==========================================================================
  // _startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Resets script tracking and starts continuous speech recognition.
  //
  //   Starting a new recognition session always begins tracking again from the
  //   beginning of the current test script.
  //
  // ==========================================================================
  Future<void> _startRecognition() async {
    _matcher.reset();

    setState(() {
      _error = null;

      _partialText = '';
      _finalText = '';

      _matchedWordIndex = -1;
      _matchedWord = null;
    });

    try {
      await _speechEngine.startRecognition(_language);
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    }
  }

  // ==========================================================================
  // _stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops active native speech recognition.
  //
  // ==========================================================================
  Future<void> _stopRecognition() async {
    try {
      await _speechEngine.stopRecognition();
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    }
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Releases Flutter-side resources when the screen is removed.
  //
  //   In particular, the SpeechEngine event subscription is cancelled so that
  //   this state object cannot receive events after destruction.
  //
  // ==========================================================================
  @override
  void dispose() {
    _eventSubscription?.cancel();

    super.dispose();
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the temporary development interface used to test both native
  //   speech recognition and speech-to-script matching.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auto Teleprompter')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Text(
              'Native Vosk Speech Test',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Vosk model status
            // ----------------------------------------------------------------
            if (_checkingModel)
              const Text('Checking English model...')
            else if (_modelDownloaded)
              const Text('English model: installed')
            else
              const Text('English model: not installed'),

            const SizedBox(height: 12),

            // ----------------------------------------------------------------
            // Model download controls
            // ----------------------------------------------------------------
            if (!_modelDownloaded)
              ElevatedButton(
                onPressed: _downloading ? null : _downloadModel,

                child: Text(
                  _downloading ? 'Downloading...' : 'Download English model',
                ),
              ),

            if (_downloading && _downloadProgress != null) ...[
              const SizedBox(height: 12),

              LinearProgressIndicator(value: _downloadProgress),
            ],

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Recognition controls
            // ----------------------------------------------------------------
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _modelDownloaded && !_listening
                        ? _startRecognition
                        : null,

                    child: const Text('Start recognition'),
                  ),
                ),

                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: _testSherpa,
                  child: const Text('Test Sherpa recognizer'),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: _listening ? _stopRecognition : null,

                    child: const Text('Stop'),
                  ),
                ),
              ],
            ),

            if (_sherpaStatus != null) ...[
              const SizedBox(height: 8),
              Text(_sherpaStatus!),
            ],

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Recognition state
            // ----------------------------------------------------------------
            Text(
              _listening ? 'Listening' : 'Not listening',

              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Partial recognition result
            // ----------------------------------------------------------------
            const Text('Partial result:'),

            const SizedBox(height: 8),

            Text(
              _partialText.isEmpty ? '—' : _partialText,

              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Final recognition result
            // ----------------------------------------------------------------
            const Text('Final result:'),

            const SizedBox(height: 8),

            Text(
              _finalText.isEmpty ? '—' : _finalText,

              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 32),

            const Divider(),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Test script
            // ----------------------------------------------------------------
            Text(
              'Script Matching Test',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 420,

              child: TeleprompterView(
                lines: _matcher.lines,
                currentWordIndex: _matchedWordIndex,
                readingPosition: 0.30,
              ),
            ),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // Current matched position
            // ----------------------------------------------------------------
            Text(
              _matchedWordIndex >= 0
                  ? 'Matched word $_matchedWordIndex: $_matchedWord'
                  : 'No script position matched yet',

              style: Theme.of(context).textTheme.titleMedium,
            ),

            // ----------------------------------------------------------------
            // Error display
            // ----------------------------------------------------------------
            if (_error != null) ...[
              const SizedBox(height: 24),

              Text('Error: $_error', style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }
}
