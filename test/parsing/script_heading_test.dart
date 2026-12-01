import 'package:open_auto_teleprompter/models/script_line.dart';
import 'package:open_auto_teleprompter/parsing/script_parser.dart';
import 'package:flutter_test/flutter_test.dart';

// ============================================================================
// ScriptParser Markdown heading tests
// ============================================================================
//
// Purpose:
//   Verifies that Markdown headings are represented as visible, non-spoken
//   document content and do not disturb global spoken-word indexing.
//
// ============================================================================
void main() {
  group('ScriptParser Markdown headings', () {
    // ======================================================================
    // Parses a Markdown heading
    // ======================================================================
    //
    // Purpose:
    //   Confirms that the Markdown marker is removed and the resulting line
    //   is classified as a heading containing no spoken words.
    //
    // ======================================================================
    test('parses heading as non-spoken content', () {
      final document = ScriptParser().parse(
        '# Test Heading\n'
        '\n'
        'This is spoken text.',
      );

      final heading = document.lines.first;

      expect(heading.type, ScriptLineType.heading);

      expect(heading.isHeading, isTrue);

      expect(heading.text, 'Test Heading');

      expect(heading.words, isEmpty);
    });

    // ======================================================================
    // Supports Markdown ATX heading levels
    // ======================================================================
    //
    // Purpose:
    //   Confirms that heading markers containing one through six '#'
    //   characters are recognised and removed.
    //
    // ======================================================================
    test('supports heading levels one through six', () {
      final document = ScriptParser().parse(
        '# One\n'
        '## Two\n'
        '### Three\n'
        '#### Four\n'
        '##### Five\n'
        '###### Six',
      );

      expect(document.lines.every((line) => line.isHeading), isTrue);

      expect(document.lines.map((line) => line.text).toList(), [
        'One',
        'Two',
        'Three',
        'Four',
        'Five',
        'Six',
      ]);
    });

    // ======================================================================
    // Heading does not affect spoken word indexing
    // ======================================================================
    //
    // Purpose:
    //   Confirms that headings occupy no positions in the global spoken-word
    //   sequence.
    //
    // ======================================================================
    test('heading does not advance spoken word indexes', () {
      final document = ScriptParser().parse(
        'First spoken line.\n'
        '# Section Heading\n'
        'Second spoken line.',
      );

      final firstSpokenLine = document.lines[0];

      final heading = document.lines[1];

      final secondSpokenLine = document.lines[2];

      expect(firstSpokenLine.startWordIndex, 0);

      expect(firstSpokenLine.words.length, 3);

      expect(heading.isHeading, isTrue);

      expect(heading.startWordIndex, 3);

      expect(heading.words, isEmpty);

      expect(secondSpokenLine.startWordIndex, 3);

      expect(document.words, [
        'First',
        'spoken',
        'line.',
        'Second',
        'spoken',
        'line.',
      ]);
    });

    // ======================================================================
    // Heading syntax inside a stage block
    // ======================================================================
    //
    // Purpose:
    //   Confirms that Markdown-looking text inside a stage-direction block
    //   remains a stage direction rather than becoming a document heading.
    //
    // ======================================================================
    test('heading syntax inside stage block remains stage direction', () {
      final document = ScriptParser().parse(
        ':::stage\n'
        '# Look at camera two\n'
        ':::\n'
        'Continue speaking.',
      );

      expect(document.lines[0].type, ScriptLineType.stageDirection);

      expect(document.lines[0].text, '# Look at camera two');

      expect(document.lines[0].words, isEmpty);

      expect(document.lines[1].type, ScriptLineType.spoken);

      expect(document.lines[1].startWordIndex, 0);
    });
  });
}
