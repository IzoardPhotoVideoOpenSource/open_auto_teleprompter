import 'teleprompter_document.dart';

// Selection is independent of the document's loading lifecycle. In
// particular, "nothing selected" is not represented by an empty document.
sealed class TeleprompterScriptSelection {
  const TeleprompterScriptSelection();
}

final class NoTeleprompterScriptSelected extends TeleprompterScriptSelection {
  const NoTeleprompterScriptSelected();
}

// Selection always contains a document and its resolved language together.
final class SelectedTeleprompterScript extends TeleprompterScriptSelection {
  final TeleprompterDocument teleprompterScriptDocument;
  final String teleprompterScriptLanguageTag;

  const SelectedTeleprompterScript({
    required this.teleprompterScriptDocument,
    required this.teleprompterScriptLanguageTag,
  });

  SelectedTeleprompterScript withLanguageTag(String languageTag) {
    return SelectedTeleprompterScript(
      teleprompterScriptDocument: teleprompterScriptDocument,
      teleprompterScriptLanguageTag: languageTag,
    );
  }
}
