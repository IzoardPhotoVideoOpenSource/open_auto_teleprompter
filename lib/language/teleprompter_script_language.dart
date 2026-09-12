// ============================================================================
// TeleprompterScriptLanguage
// ============================================================================
//
// Purpose:
//   Describes one user-selectable language for teleprompter scripts.
//
//   The application uses BCP-47 language tags internally, while the UI uses
//   displayName so users do not need to understand language-tag syntax.
//
// ============================================================================
class TeleprompterScriptLanguage {
  final String languageTag;

  final String displayName;

  const TeleprompterScriptLanguage({
    required this.languageTag,
    required this.displayName,
  });
}

// ============================================================================
// TeleprompterScriptLanguages
// ============================================================================
//
// Purpose:
//   Defines the teleprompter-script languages currently supported by the
//   application's speech-recognition implementation.
//
//   Additional languages can be added here as corresponding speech-model
//   support becomes available.
//
// ============================================================================
abstract final class TeleprompterScriptLanguages {
  static const TeleprompterScriptLanguage englishUnitedKingdom =
      TeleprompterScriptLanguage(
        languageTag: 'en-GB',
        displayName: 'English (UK)',
      );

  static const List<TeleprompterScriptLanguage>
  supportedTeleprompterScriptLanguages = [englishUnitedKingdom];

  // ==========================================================================
  // findByLanguageTag
  // ==========================================================================
  //
  // Purpose:
  //   Returns the supported teleprompter-script language matching a BCP-47
  //   language tag, or null when that language is not currently supported.
  //
  // ==========================================================================
  static TeleprompterScriptLanguage? findByLanguageTag(
    String teleprompterScriptLanguageTag,
  ) {
    for (final teleprompterScriptLanguage
        in supportedTeleprompterScriptLanguages) {
      if (teleprompterScriptLanguage.languageTag ==
          teleprompterScriptLanguageTag) {
        return teleprompterScriptLanguage;
      }
    }

    return null;
  }

  // ==========================================================================
  // displayNameForLanguageTag
  // ==========================================================================
  //
  // Purpose:
  //   Returns a user-facing language name when the language is known.
  //
  //   Unknown tags are returned unchanged so the application can still
  //   describe a teleprompter script that declares a language for which speech
  //   support has not yet been implemented.
  //
  // ==========================================================================
  static String displayNameForLanguageTag(
    String teleprompterScriptLanguageTag,
  ) {
    return findByLanguageTag(teleprompterScriptLanguageTag)?.displayName ??
        teleprompterScriptLanguageTag;
  }
}
