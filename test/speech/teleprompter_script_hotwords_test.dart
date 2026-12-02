import 'package:open_auto_teleprompter/parsing/script_parser.dart';
import 'package:open_auto_teleprompter/speech/teleprompter_script_hotwords.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterScriptHotwords', () {
    final builder = TeleprompterScriptHotwords();
    final parser = ScriptParser();

    test('adds next-word context for a standalone initialism', () {
      final document = parser.parse('HDR video is useful.');

      expect(
        builder.buildInitialismHotwords(document),
        'HDR/H D R/HDR VIDEO/H D R VIDEO',
      );
    });

    test('uses the compound suffix as context', () {
      final document = parser.parse('Use an HDR-capable display.');

      expect(
        builder.buildInitialismHotwords(document),
        'HDR/H D R/HDR CAPABLE/H D R CAPABLE',
      );
    });

    test('uses same-word and following-word context in a compound', () {
      final document = parser.parse('Convert HDR-to-SDR footage.');

      expect(
        builder.buildInitialismHotwords(document),
        'HDR/H D R/HDR TO/H D R TO/'
        'SDR/S D R/SDR FOOTAGE/S D R FOOTAGE',
      );
    });

    test('keeps different contextual phrases for repeated initialisms', () {
      final document = parser.parse('HDR video uses an HDR-capable display.');

      expect(
        builder.buildInitialismHotwords(document),
        'HDR/H D R/HDR VIDEO/H D R VIDEO/'
        'HDR CAPABLE/H D R CAPABLE',
      );
    });

    test('includes two-letter initialisms with context', () {
      final document = parser.parse('TV display and HD footage.');

      expect(
        builder.buildInitialismHotwords(document),
        'TV/T V/TV DISPLAY/T V DISPLAY/'
        'HD/H D/HD FOOTAGE/H D FOOTAGE',
      );
    });

    test('preserves script order while deduplicating', () {
      final document = parser.parse(
        'HDR video SDR conversion HDR video HLG output.',
      );

      expect(
        builder.buildInitialismHotwords(document),
        'HDR/H D R/HDR VIDEO/H D R VIDEO/'
        'SDR/S D R/SDR CONVERSION/S D R CONVERSION/'
        'HLG/H L G/HLG OUTPUT/H L G OUTPUT',
      );
    });

    test('ignores ordinary mixed-case and lowercase words', () {
      final document = parser.parse('Video production uses dynamic range.');

      expect(builder.buildInitialismHotwords(document), isEmpty);
    });

    test('does not take a substring from a longer all-capitals word', () {
      final document = parser.parse('DISPLAY should not become an initialism.');

      expect(builder.buildInitialismHotwords(document), isEmpty);
    });

    test('omits context when an initialism is the final script word', () {
      final document = parser.parse('Finish with HDR');

      expect(builder.buildInitialismHotwords(document), 'HDR/H D R');
    });
  });
}
