import 'package:open_auto_teleprompter/models/script_line.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/parsing/script_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = ScriptParser();

  test('plain spoken lines contribute to global word indexing', () {
    final document = parser.parse(
      'One two three.\n'
      'Four five six.',
    );

    expect(document.wordCount, 6);

    expect(document.lines.length, 2);

    expect(document.lines[0].type, ScriptLineType.spoken);

    expect(document.lines[0].startWordIndex, 0);

    expect(document.lines[1].startWordIndex, 3);

    expect(document.words, ['One', 'two', 'three.', 'Four', 'five', 'six.']);
  });

  test('stage directions are displayed but excluded from word indexing', () {
    final document = parser.parse(
      'One two three.\n'
      ':::stage\n'
      'Pause and look at camera two.\n'
      ':::\n'
      'Four five six.',
    );

    expect(document.wordCount, 6);

    expect(document.lines.length, 3);

    expect(document.lines[1].type, ScriptLineType.stageDirection);

    expect(document.lines[1].text, 'Pause and look at camera two.');

    expect(document.lines[1].words, isEmpty);

    expect(document.lines[1].startWordIndex, 3);

    expect(document.lines[2].startWordIndex, 3);
  });

  test('stage blocks are non-spoken but bracketed text remains spoken', () {
    final document = parser.parse(
      'Before.\n'
      ':::stage\n'
      'Pause here for three seconds.\n'
      ':::\n'
      '[This is ordinary spoken text.]\n'
      'After.',
    );

    expect(document.lines[1].type, ScriptLineType.stageDirection);
    expect(document.lines[1].words, isEmpty);
    expect(document.lines[2].type, ScriptLineType.spoken);
    expect(document.lines[2].words, isNotEmpty);
    expect(document.lines[2].startWordIndex, 1);
    expect(document.wordCount, 7);
  });

  test('blank lines are preserved as spacers', () {
    final document = parser.parse(
      'First paragraph.\n'
      '\n'
      'Second paragraph.',
    );

    expect(document.lines.length, 3);

    expect(document.lines[1].type, ScriptLineType.spacer);

    expect(document.lines[1].words, isEmpty);
  });

  test('legacy co-host markers are preserved', () {
    final document = parser.parse(
      'Presenter speaks.\n'
      '>> Co-host speaks.\n'
      '@Alex: Another speaker line.',
    );

    expect(document.lines[0].isCoHost, isFalse);

    expect(document.lines[1].isCoHost, isTrue);

    expect(document.lines[2].isCoHost, isTrue);
  });

  test('multiple stage-direction lines remain non-matchable', () {
    final document = parser.parse(
      'Before stage.\n'
      ':::stage\n'
      'Pause.\n'
      'Change camera.\n'
      ':::\n'
      'After stage.',
    );

    expect(document.lines.length, 4);

    expect(document.lines[1].type, ScriptLineType.stageDirection);

    expect(document.lines[2].type, ScriptLineType.stageDirection);

    expect(document.lines[1].words, isEmpty);

    expect(document.lines[2].words, isEmpty);

    expect(document.lines[3].startWordIndex, 2);
  });

  test('unterminated stage-direction block extends to end of document', () {
    final document = parser.parse(
      'Spoken text.\n'
      ':::stage\n'
      'Pause here.\n'
      'Change camera.',
    );

    expect(document.lines.length, 3);

    expect(document.lines[0].type, ScriptLineType.spoken);

    expect(document.lines[1].type, ScriptLineType.stageDirection);

    expect(document.lines[2].type, ScriptLineType.stageDirection);

    expect(document.lines[1].words, isEmpty);

    expect(document.lines[2].words, isEmpty);

    expect(document.wordCount, 2);

    expect(document.lines[1].startWordIndex, 2);

    expect(document.lines[2].startWordIndex, 2);
  });

  test('blank lines inside stage directions remain spacers', () {
    final document = parser.parse(
      'Before.\n'
      ':::stage\n'
      'First direction.\n'
      '\n'
      'Second direction.\n'
      ':::\n'
      'After.',
    );

    expect(document.lines.length, 5);

    expect(document.lines[1].type, ScriptLineType.stageDirection);

    expect(document.lines[2].type, ScriptLineType.spacer);

    expect(document.lines[3].type, ScriptLineType.stageDirection);

    expect(document.wordCount, 2);

    expect(document.lines[4].startWordIndex, 1);
  });

  test('document freezes nested line words and derived content', () {
    final mutableWords = <String>['One', 'two'];
    final mutableLines = <ScriptLine>[
      ScriptLine(
        text: 'One two',
        words: mutableWords,
        startWordIndex: 0,
        type: ScriptLineType.spoken,
        isCoHost: false,
      ),
    ];
    final document = TeleprompterDocument(
      sourceText: 'One two',
      lines: mutableLines,
    );

    mutableWords[0] = 'Changed';
    mutableLines.clear();

    expect(document.words, ['One', 'two']);
    expect(document.lines.single.words, ['One', 'two']);
    expect(document.normalizedWords, ['one', 'two']);
    expect(document.lineIndexForWord(1), 0);
    expect(document.lineForWord(1), same(document.lines.single));
    expect(
      () => document.lines.single.words.add('three'),
      throwsUnsupportedError,
    );
    expect(() => document.words.add('three'), throwsUnsupportedError);
  });

  test('parser produces the same content for ready and staged documents', () {
    const source = 'One two\n\n:::stage\nPause here.\n:::';
    final readyDocument = parser.parse(source);
    final stagedDocument = TeleprompterDocument.empty();

    stagedDocument.beginLoading();
    stagedDocument.completeLoading(parser.parseContent(source));

    expect(readyDocument.state, TeleprompterDocumentState.ready);
    expect(stagedDocument.state, TeleprompterDocumentState.ready);
    expect(stagedDocument.sourceText, readyDocument.sourceText);
    expect(stagedDocument.words, readyDocument.words);
    expect(stagedDocument.normalizedWords, readyDocument.normalizedWords);
    expect(stagedDocument.lines.length, readyDocument.lines.length);
    expect(
      stagedDocument.lineIndexForWord(1),
      readyDocument.lineIndexForWord(1),
    );
  });

  test('parser can be reused without retaining previous document state', () {
    final firstDocument = parser.parse('One two three.');

    final secondDocument = parser.parse('Four five.');

    expect(firstDocument.wordCount, 3);

    expect(secondDocument.wordCount, 2);

    expect(secondDocument.lines.length, 1);

    expect(secondDocument.lines[0].startWordIndex, 0);
  });
}
