import '../models/teleprompter_document.dart';

// ============================================================================
// ScriptLoader
// ============================================================================
//
// Purpose:
//   Defines the interface through which the application obtains a complete
//   TeleprompterDocument.
//
//   Implementations are responsible for obtaining script source text from
//   their particular source and converting that text into a
//   TeleprompterDocument.
//
//   Higher levels of the application therefore do not need to know where a
//   script came from or that ScriptParser is involved.
//
//   Returning null indicates that the user cancelled the loading operation.
//
// ============================================================================
abstract class ScriptLoader {
  Future<TeleprompterDocument?> loadScript();
}
