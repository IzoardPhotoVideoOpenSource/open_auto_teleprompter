import 'package:flutter/services.dart';

import 'speech_engine.dart';
import 'speech_event.dart';

// ============================================================================
// AndroidSpeechEngine
// ============================================================================
//
// Purpose:
//   Implements SpeechEngine using the native Android/Kotlin speech layer.
//
//   Commands are sent from Dart to Kotlin through a MethodChannel.
//
//   Asynchronous events are returned from Kotlin to Dart through an
//   EventChannel.
//
//   The Kotlin implementation currently uses:
//
//     • Android AudioRecord
//     • GatedSpeechService
//     • Vosk
//     • ModelManager
//
//   None of those implementation details need to be visible to the rest of
//   the Flutter application.
//
// ============================================================================
class AndroidSpeechEngine implements SpeechEngine {
  // --------------------------------------------------------------------------
  // Native method channel
  // --------------------------------------------------------------------------
  //
  // Carries commands from Flutter to MainActivity.kt.
  //
  static const _methodChannel = MethodChannel('auto_teleprompter/native');

  // --------------------------------------------------------------------------
  // Native event channel
  // --------------------------------------------------------------------------
  //
  // Carries asynchronous speech events from Kotlin back to Flutter.
  //
  static const _eventChannel = EventChannel('auto_teleprompter/speech_events');

  // --------------------------------------------------------------------------
  // Typed speech-event stream
  // --------------------------------------------------------------------------
  //
  // Native platform Maps are converted into SpeechEvent objects here so that
  // the rest of the application receives strongly typed Dart data.
  //
  late final Stream<SpeechEvent> _events = _eventChannel
      .receiveBroadcastStream()
      .map(SpeechEvent.fromPlatform);

  // ==========================================================================
  // events
  // ==========================================================================
  //
  // Purpose:
  //   Exposes native Kotlin speech events as strongly typed SpeechEvent
  //   objects.
  //
  // ==========================================================================
  @override
  Stream<SpeechEvent> get events => _events;

  // ==========================================================================
  // isModelDownloaded
  // ==========================================================================
  //
  // Purpose:
  //   Calls the Android isModelDownloaded method and returns whether the Vosk
  //   model for the requested language is available locally.
  //
  // ==========================================================================
  @override
  Future<bool> isModelDownloaded(String language) async {
    final downloaded = await _methodChannel.invokeMethod<bool>(
      'isModelDownloaded',
      {'language': language},
    );

    return downloaded ?? false;
  }

  // ==========================================================================
  // downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Requests that the Android ModelManager download and install the Vosk
  //   model associated with the requested language.
  //
  //   Download progress is reported separately through the events stream.
  //
  // ==========================================================================
  @override
  Future<void> downloadModel(String language) async {
    await _methodChannel.invokeMethod('downloadModel', {'language': language});
  }

  // ==========================================================================
  // startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Requests that the Android speech layer start continuous recognition for
  //   the specified language.
  //
  // ==========================================================================
  @override
  Future<void> startRecognition(String language) async {
    await _methodChannel.invokeMethod('startRecognition', {
      'language': language,
    });
  }

  // ==========================================================================
  // stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Requests that the Android speech layer stop microphone capture and Vosk
  //   recognition.
  //
  // ==========================================================================
  @override
  Future<void> stopRecognition() async {
    await _methodChannel.invokeMethod('stopRecognition');
  }
}
