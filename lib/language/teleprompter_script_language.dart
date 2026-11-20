// ============================================================================
// TeleprompterScriptLanguage
// ============================================================================
//
// Purpose:
//   Describes one user-selectable language for teleprompter scripts.
//
//   User-facing language names are deliberately kept out of this model because
//   they belong to application-interface localisation.
//
// ============================================================================
class TeleprompterScriptLanguage {
  final String languageTag;

  const TeleprompterScriptLanguage({required this.languageTag});
}

// ============================================================================
// TeleprompterScriptLanguages
// ============================================================================
//
// Purpose:
//   Defines the teleprompter-script languages currently supported by the
//   application's speech-recognition implementation.
//
// ============================================================================
abstract final class TeleprompterScriptLanguages {
  static const TeleprompterScriptLanguage englishUnitedKingdom =
      TeleprompterScriptLanguage(languageTag: 'en-GB');

  static const TeleprompterScriptLanguage frenchFrance =
      TeleprompterScriptLanguage(languageTag: 'fr-FR');

  static const List<TeleprompterScriptLanguage>
  supportedTeleprompterScriptLanguages = [
    englishUnitedKingdom,
    frenchFrance,
  ];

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
}
