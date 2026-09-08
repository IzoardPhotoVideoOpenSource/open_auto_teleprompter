import 'model_download_event.dart';
import 'speech_event.dart';

// ============================================================================
// SpeechEngine
// ============================================================================
//
// Purpose:
//   Defines the platform-independent interface used by Auto Teleprompter for
//   speech recognition and speech-model management.
//
//   Speech recognition and model download operations deliberately use
//   separate event streams:
//
//       speechEvents
//           Recognition lifecycle, transcripts and recognition failures.
//
//       modelDownloadEvents
//           Model-download lifecycle, progress and download failures.
//
//   This separation prevents unrelated model-management state from becoming
//   mixed with live speech-recognition state.
//
// ============================================================================
abstract class SpeechEngine {
  // ==========================================================================
  // speechEvents
  // ==========================================================================
  //
  // Purpose:
  //   Provides events associated with live speech recognition.
  //
  // ==========================================================================
  Stream<SpeechEvent> get speechEvents;

  // ==========================================================================
  // modelDownloadEvents
  // ==========================================================================
  //
  // Purpose:
  //   Provides events associated with speech-model download and installation.
  //
  // ==========================================================================
  Stream<ModelDownloadEvent> get modelDownloadEvents;

  // ==========================================================================
  // isModelDownloaded
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a complete usable speech-recognition model is installed
  //   for the requested language.
  //
  // ==========================================================================
  Future<bool> isModelDownloaded(String language);

  // ==========================================================================
  // downloadModel
  // ==========================================================================
  //
  // Purpose:
  //   Downloads and installs the speech-recognition model required for the
  //   requested language.
  //
  //   Progress and failure information is reported through
  //   modelDownloadEvents.
  //
  // ==========================================================================
  Future<void> downloadModel(String language);

  // ==========================================================================
  // startRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Starts live speech recognition using the requested language.
  //
  //   Recognition results and failures are reported through speechEvents.
  //
  // ==========================================================================
  Future<void> startRecognition(String language);

  // ==========================================================================
  // stopRecognition
  // ==========================================================================
  //
  // Purpose:
  //   Stops live speech recognition.
  //
  // ==========================================================================
  Future<void> stopRecognition();
}
