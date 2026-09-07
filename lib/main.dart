import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AutoTeleprompterApp());
}

class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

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

class SpeechTestScreen extends StatefulWidget {
  const SpeechTestScreen({super.key});

  @override
  State<SpeechTestScreen> createState() => _SpeechTestScreenState();
}

class _SpeechTestScreenState extends State<SpeechTestScreen> {
  static const _methodChannel =
  MethodChannel('auto_teleprompter/native');

  static const _eventChannel =
  EventChannel('auto_teleprompter/speech_events');

  static const _language = 'en-GB';

  StreamSubscription<dynamic>? _eventSubscription;

  bool _modelDownloaded = false;
  bool _checkingModel = true;
  bool _downloading = false;
  bool _listening = false;

  double? _downloadProgress;

  String _partialText = '';
  String _finalText = '';
  String? _error;

  @override
  void initState() {
    super.initState();

    _listenForSpeechEvents();
    _checkModel();
  }

  void _listenForSpeechEvents() {
    _eventSubscription =
        _eventChannel.receiveBroadcastStream().listen(
          _handleSpeechEvent,
          onError: (Object error) {
            if (!mounted) return;

            setState(() {
              _error = error.toString();
            });
          },
        );
  }

  void _handleSpeechEvent(dynamic event) {
    if (event is! Map) return;

    final type = event['type'];

    if (!mounted) return;

    switch (type) {
      case 'started':
        setState(() {
          _listening = true;
          _error = null;
        });
        break;

      case 'stopped':
        setState(() {
          _listening = false;
        });
        break;

      case 'result':
        final text = event['text']?.toString() ?? '';
        final isFinal = event['isFinal'] == true;

        setState(() {
          if (isFinal) {
            _finalText = text;
            _partialText = '';
          } else {
            _partialText = text;
          }
        });
        break;

      case 'downloadProgress':
        final downloaded = event['downloaded'];
        final total = event['total'];

        if (downloaded is num &&
            total is num &&
            total > 0) {
          setState(() {
            _downloadProgress =
                downloaded.toDouble() / total.toDouble();
          });
        }
        break;

      case 'error':
        setState(() {
          _error =
              event['message']?.toString() ??
                  'Unknown speech error';
        });
        break;
    }
  }

  Future<void> _checkModel() async {
    try {
      final downloaded =
      await _methodChannel.invokeMethod<bool>(
        'isModelDownloaded',
        {'language': _language},
      );

      if (!mounted) return;

      setState(() {
        _modelDownloaded = downloaded ?? false;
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

  Future<void> _downloadModel() async {
    setState(() {
      _downloading = true;
      _downloadProgress = null;
      _error = null;
    });

    try {
      await _methodChannel.invokeMethod(
        'downloadModel',
        {'language': _language},
      );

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

  Future<void> _startRecognition() async {
    setState(() {
      _error = null;
      _partialText = '';
      _finalText = '';
    });

    try {
      await _methodChannel.invokeMethod(
        'startRecognition',
        {'language': _language},
      );
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    }
  }

  Future<void> _stopRecognition() async {
    try {
      await _methodChannel.invokeMethod(
        'stopRecognition',
      );
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    }
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Teleprompter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Native Vosk Speech Test',
              style:
              Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),

            if (_checkingModel)
              const Text('Checking English model...')
            else if (_modelDownloaded)
              const Text('English model: installed')
            else
              const Text('English model: not installed'),

            const SizedBox(height: 12),

            if (!_modelDownloaded)
              ElevatedButton(
                onPressed:
                _downloading ? null : _downloadModel,
                child: Text(
                  _downloading
                      ? 'Downloading...'
                      : 'Download English model',
                ),
              ),

            if (_downloading &&
                _downloadProgress != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _downloadProgress,
              ),
            ],

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                    _modelDownloaded && !_listening
                        ? _startRecognition
                        : null,
                    child:
                    const Text('Start recognition'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                    _listening
                        ? _stopRecognition
                        : null,
                    child: const Text('Stop'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              _listening
                  ? 'Listening'
                  : 'Not listening',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium,
            ),

            const SizedBox(height: 24),

            const Text('Partial result:'),
            const SizedBox(height: 8),
            Text(
              _partialText.isEmpty
                  ? '—'
                  : _partialText,
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 24),

            const Text('Final result:'),
            const SizedBox(height: 8),
            Text(
              _finalText.isEmpty
                  ? '—'
                  : _finalText,
              style: const TextStyle(fontSize: 20),
            ),

            if (_error != null) ...[
              const SizedBox(height: 24),
              Text(
                'Error: $_error',
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}