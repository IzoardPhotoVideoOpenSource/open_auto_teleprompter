import 'package:open_auto_teleprompter/models/script_line.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TeleprompterDocumentContent content(String text) {
    return TeleprompterDocumentContent(
      sourceText: text,
      lines: [
        ScriptLine(
          text: text,
          words: text.split(' '),
          startWordIndex: 0,
          type: ScriptLineType.spoken,
          isCoHost: false,
        ),
      ],
    );
  }

  test('empty document starts uninitialized with non-null empty content', () {
    final document = TeleprompterDocument.empty();

    expect(document.state, TeleprompterDocumentState.uninitialized);
    expect(document.sourceText, isEmpty);
    expect(document.lines, isEmpty);
    expect(document.words, isEmpty);
    expect(document.wordCount, 0);
    expect(document.hasContent, isFalse);
  });

  test(
    'existing constructed documents are ready without changing behaviour',
    () {
      final document = TeleprompterDocument(
        sourceText: 'Original words',
        lines: [
          ScriptLine(
            text: 'Original words',
            words: const ['Original', 'words'],
            startWordIndex: 0,
            type: ScriptLineType.spoken,
            isCoHost: false,
          ),
        ],
      );

      expect(document.state, TeleprompterDocumentState.ready);
      expect(document.words, ['Original', 'words']);
    },
  );

  test(
    'successful load preserves document identity and swaps whole content',
    () {
      final document = TeleprompterDocument.empty();
      final initialLines = document.lines;

      document.beginLoading();
      expect(document.state, TeleprompterDocumentState.initializing);
      expect(document.lines, same(initialLines));

      document.completeLoading(content('One two'));
      expect(document.state, TeleprompterDocumentState.ready);
      expect(document.sourceText, 'One two');
      expect(document.words, ['One', 'two']);
      expect(document.normalizedWords, ['one', 'two']);
      expect(document.lineIndexForWord(1), 0);
      expect(document.lines, isNot(same(initialLines)));

      final previousWords = document.words;
      document.beginLoading();
      expect(document.words, same(previousWords));

      document.completeLoading(content('Three four'));
      expect(document.state, TeleprompterDocumentState.ready);
      expect(document.words, ['Three', 'four']);
      expect(previousWords, ['One', 'two']);
    },
  );

  test('failed load retains old snapshot and allows retry', () {
    final document = TeleprompterDocument.empty();
    document.beginLoading();
    document.completeLoading(content('Kept content'));

    final originalWords = document.words;
    document.beginLoading();
    document.failLoading();
    expect(document.state, TeleprompterDocumentState.error);
    expect(document.words, same(originalWords));

    document.beginLoading();
    document.completeLoading(content('New content'));
    expect(document.state, TeleprompterDocumentState.ready);
    expect(document.words, ['New', 'content']);
  });

  test('invalid transitions are rejected without modifying state', () {
    final document = TeleprompterDocument.empty();

    expect(
      () => document.completeLoading(content('Invalid')),
      throwsStateError,
    );
    expect(() => document.failLoading(), throwsStateError);
    expect(document.state, TeleprompterDocumentState.uninitialized);

    document.beginLoading();
    expect(() => document.beginLoading(), throwsStateError);
    document.completeLoading(content('Usable'));

    document.dispose();
    expect(document.state, TeleprompterDocumentState.disposed);
    expect(() => document.beginLoading(), throwsStateError);
    expect(
      () => document.completeLoading(content('Invalid')),
      throwsStateError,
    );
    expect(() => document.dispose(), throwsStateError);
    expect(document.words, ['Usable']);
  });
}
