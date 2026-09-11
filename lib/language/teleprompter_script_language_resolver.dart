import '../models/teleprompter_document.dart';

// ============================================================================
// TeleprompterScriptLanguageResolver
// ============================================================================
//
// Purpose:
//   Determines the effective language to use for a teleprompter script.
//
//   An explicitly declared teleprompter-script language takes precedence over
//   the user's default teleprompter-script language.
//
// ============================================================================
abstract final class TeleprompterScriptLanguageResolver {
  static String resolveLanguageTag({
    required TeleprompterDocument teleprompterScriptDocument,
    required String defaultTeleprompterScriptLanguageTag,
  }) {
    final declaredTeleprompterScriptLanguageTag = teleprompterScriptDocument
        .declaredTeleprompterScriptLanguageTag
        ?.trim();

    if (declaredTeleprompterScriptLanguageTag != null &&
        declaredTeleprompterScriptLanguageTag.isNotEmpty) {
      return declaredTeleprompterScriptLanguageTag;
    }

    return defaultTeleprompterScriptLanguageTag.trim();
  }
}
