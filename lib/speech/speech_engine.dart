import 'model_download_event.dart';
import 'speech_event.dart';
import 'teleprompter_speech_activity_snapshot.dart';

// ============================================================================
// SpeechEngine
// ============================================================================
//
// Purpose:
//   Defines the common interface implemented by speech-recognition engines.
//
//   Speech recognition has three distinct lifecycle states:
//
//       unprepared
//           The recognizer has not yet been initialized.
//
//       prepared
//           The recognizer is loaded and ready to begin listening.
//
//       listening
//           Audio is actively being captured and recognized.
//
//   Preparation is deliberately separate from startRecognition() so expensive
//   recognizer initialization never occurs as a hidden side effect of the
//   user's Start action.
//
// ============================================================================
abstract class SpeechEngine {
  Stream<SpeechEvent> get speechEvents;

  // Optional diagnostics; never used to gate recognition.
  Stream<TeleprompterSpeechActivitySnapshot> get speechActivitySnapshots;

  Stream<ModelDownloadEvent> get modelDownloadEvents;

  bool get isPrepared;

  Future<bool> isModelDownloaded(String language);

  Future<void> downloadModel(String language);

  Future<SpeechResultCode> prepare(String language);

  Future<void> startRecognition(String language);

  Future<void> stopRecognition();

  /// Permanently releases audio capture, recognizer and event streams.
  Future<void> dispose();
}
