import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/models/teleprompter_script_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unselected state contains no placeholder document or language', () {
    const TeleprompterScriptSelection selection =
        NoTeleprompterScriptSelected();

    expect(selection, isA<NoTeleprompterScriptSelected>());
  });

  test('selected state keeps document and language together', () {
    final document = TeleprompterDocument.empty();
    final selection = SelectedTeleprompterScript(
      teleprompterScriptDocument: document,
      teleprompterScriptLanguageTag: 'en-GB',
    );

    expect(selection.teleprompterScriptDocument, same(document));
    expect(selection.teleprompterScriptLanguageTag, 'en-GB');
  });

  test('language refresh preserves the selected document identity', () {
    final document = TeleprompterDocument.empty();
    final initialSelection = SelectedTeleprompterScript(
      teleprompterScriptDocument: document,
      teleprompterScriptLanguageTag: 'en-GB',
    );

    final refreshedSelection = initialSelection.withLanguageTag('fr-FR');

    expect(refreshedSelection.teleprompterScriptDocument, same(document));
    expect(refreshedSelection.teleprompterScriptLanguageTag, 'fr-FR');
    expect(initialSelection.teleprompterScriptLanguageTag, 'en-GB');
  });
}
