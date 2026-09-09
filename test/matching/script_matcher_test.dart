import 'package:auto_teleprompter/matching/script_matcher.dart';
import 'package:auto_teleprompter/models/teleprompter_document.dart';
import 'package:auto_teleprompter/parsing/script_parser.dart';
import 'package:flutter_test/flutter_test.dart';

// ============================================================================
// _createDocument
// ============================================================================
//
// Purpose:
//   Creates a TeleprompterDocument from source text for matcher tests.
//
//   Parsing is deliberately performed outside ScriptMatcher because the
//   matcher is now only a consumer of an already constructed document.
//
// ============================================================================
TeleprompterDocument _createDocument(String source) {
  return ScriptParser().parse(source);
}

// ============================================================================
// _createMatcher
// ============================================================================
//
// Purpose:
//   Creates a ScriptMatcher and its associated TeleprompterDocument.
//
//   The document can be retained separately by tests that need to inspect
//   document structure or word indexes.
//
// ============================================================================
ScriptMatcher _createMatcher(
  String source, {
  int lookaheadWindow = 10,
  bool skipCoHostLines = true,
}) {
  final document = _createDocument(source);

  return ScriptMatcher(
    document: document,
    lookaheadWindow: lookaheadWindow,
    skipCoHostLines: skipCoHostLines,
  );
}

void main() {
  group('ScriptMatcher', () {
    test('starts at first matchable word', () {
      final matcher = _createMatcher('One two three.');

      expect(matcher.currentWordIndex, 0);

      expect(matcher.currentWord, 'One');
    });

    test('interim result matches nearby single word', () {
      final matcher = _createMatcher('One two three four five.');

      final result = matcher.processTranscript('three', isFinal: false);

      expect(result.matched, isTrue);

      expect(result.index, 2);

      expect(result.wordsUsed, 1);

      expect(matcher.currentWordIndex, 2);
    });

    test('final result prefers multi-word sequence', () {
      final matcher = _createMatcher('One two three four five six.');

      final result = matcher.processTranscript('one two three', isFinal: true);

      expect(result.matched, isTrue);

      expect(result.index, 2);

      expect(result.wordsUsed, 3);

      expect(matcher.currentWordIndex, 2);
    });

    test('can recover after words are omitted', () {
      final matcher = _createMatcher(
        'One two three four five six seven eight.',
      );

      matcher.processTranscript('one two three', isFinal: true);

      expect(matcher.currentWordIndex, 2);

      final result = matcher.processTranscript(
        'six seven eight',
        isFinal: true,
      );

      expect(result.matched, isTrue);

      expect(result.index, 7);

      expect(result.wordsUsed, 3);

      expect(matcher.currentWord, 'eight.');
    });

    test('unrelated speech does not move current position', () {
      final matcher = _createMatcher('One two three four five.');

      matcher.processTranscript('one two three', isFinal: true);

      expect(matcher.currentWordIndex, 2);

      final result = matcher.processTranscript(
        'completely unrelated words',
        isFinal: true,
      );

      expect(result.matched, isFalse);

      expect(matcher.currentWordIndex, 2);
    });

    test('matching is insensitive to case punctuation and diacritics', () {
      final matcher = _createMatcher('The café serves crème brûlée today.');

      final result = matcher.processTranscript(
        'CAFE SERVES CREME',
        isFinal: true,
      );

      expect(result.matched, isTrue);

      expect(result.index, 3);

      expect(matcher.currentWord, 'crème');
    });

    test('stage directions do not interfere with matching', () {
      final document = _createDocument(
        'Before the pause.\n'
        ':::stage\n'
        'Pause and look at camera two.\n'
        ':::\n'
        'Continue with the script.',
      );

      final matcher = ScriptMatcher(document: document);

      expect(document.words, [
        'Before',
        'the',
        'pause.',
        'Continue',
        'with',
        'the',
        'script.',
      ]);

      matcher.processTranscript('before the pause', isFinal: true);

      expect(matcher.currentWordIndex, 2);

      final result = matcher.processTranscript(
        'continue with the',
        isFinal: true,
      );

      expect(result.matched, isTrue);

      expect(result.index, 5);

      expect(matcher.currentWord, 'the');
    });

    test('co-host line is skipped by default', () {
      final document = _createDocument(
        'Presenter starts here.\n'
        '>> Co host speaks here.\n'
        'Presenter continues again.',
      );

      final matcher = ScriptMatcher(document: document);

      matcher.processTranscript('presenter starts here', isFinal: true);

      expect(matcher.currentWordIndex, 2);

      final result = matcher.processTranscript(
        'presenter continues again',
        isFinal: true,
      );

      expect(result.matched, isTrue);

      expect(matcher.currentWord, 'again.');

      expect(matcher.currentWordIndex, 10);
    });

    test('co-host line can participate when skipping is disabled', () {
      final document = _createDocument(
        'Presenter starts here.\n'
        '>> Co host speaks here.\n'
        'Presenter continues again.',
      );

      final matcher = ScriptMatcher(document: document, skipCoHostLines: false);

      matcher.processTranscript('presenter starts here', isFinal: true);

      final result = matcher.processTranscript('co host speaks', isFinal: true);

      expect(result.matched, isTrue);

      expect(result.wordsUsed, 3);

      expect(matcher.currentWord, 'speaks');
    });

    test('reset returns to first matchable word', () {
      final matcher = _createMatcher('One two three four five.');

      matcher.processTranscript('three four five', isFinal: true);

      expect(matcher.currentWordIndex, 4);

      matcher.reset();

      expect(matcher.currentWordIndex, 0);

      expect(matcher.currentWord, 'One');
    });

    test('setCurrentWordIndex changes matching position', () {
      final matcher = _createMatcher('One two three four five.');

      matcher.setCurrentWordIndex(3);

      expect(matcher.currentWordIndex, 3);

      expect(matcher.currentWord, 'four');
    });
    test('interim multi-word result can recover from delayed recognition', () {
      final document = _createDocument(
        'This is a test of the auto teleprompter.\n'
        'The words should follow me as I speak.',
      );

      final matcher = ScriptMatcher(document: document);

      final result = matcher.processTranscript(
        'TER THE WORDS SHOULD',
        isFinal: false,
      );

      expect(result.matched, isTrue);

      expect(result.wordsUsed, 3);

      expect(matcher.currentWord, 'should');

      expect(matcher.currentWordIndex, 10);
    });
    test('final result searches earlier multi-word sequences for recovery', () {
      final document = _createDocument(
        'This is a test of the auto teleprompter.\n'
        'The words should follow me as I speak.',
      );

      final matcher = ScriptMatcher(document: document);

      final result = matcher.processTranscript(
        'TER THE WORDS SHOULD FOLLOW ME AS I SPEAK',
        isFinal: true,
      );

      expect(result.matched, isTrue);

      expect(result.wordsUsed, 3);

      expect(matcher.currentWordIndex, greaterThan(0));
    });
  });
}
