import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

// ============================================================================
// TeleprompterScriptLanguageLocalizations
// ============================================================================
//
// Purpose:
//   Converts teleprompter-script language tags into names appropriate for the
//   current application-interface locale.
//
//   This keeps teleprompter-script language identity independent from UI
//   localisation.
//
// ============================================================================
abstract final class TeleprompterScriptLanguageLocalizations {
  static String displayNameForLanguageTag(
    BuildContext context,
    String teleprompterScriptLanguageTag,
  ) {
    final localizations = AppLocalizations.of(context);

    switch (teleprompterScriptLanguageTag) {
      case 'en-GB':
        return localizations.teleprompterScriptLanguageEnglishUnitedKingdom;

      case 'fr-FR':
        return localizations.teleprompterScriptLanguageFrenchFrance;

      default:
        return teleprompterScriptLanguageTag;
    }
  }
}
