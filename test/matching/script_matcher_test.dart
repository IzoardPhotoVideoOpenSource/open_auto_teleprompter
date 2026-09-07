import 'package:flutter_test/flutter_test.dart';

import 'package:auto_teleprompter/matching/script_matcher.dart';

void main() {
  // ==========================================================================
  // ScriptMatcher tests
  // ==========================================================================

  group('ScriptMatcher', () {
    test('tracks consecutive interim words', () {
      final matcher = ScriptMatcher();

      matcher.loadScript('this is a simple test');

      expect(matcher.processTranscript('this', isFinal: false).index, 0);

      expect(matcher.processTranscript('this is', isFinal: false).index, 1);

      expect(matcher.processTranscript('this is a', isFinal: false).index, 2);

      expect(matcher.currentWord, 'a');
    });

    test('allows a nearby skipped word', () {
      final matcher = ScriptMatcher();

      matcher.loadScript('this is a simple test');

      matcher.processTranscript('this', isFinal: false);

      final result = matcher.processTranscript('a', isFinal: false);

      expect(result.index, 2);
      expect(matcher.currentWord, 'a');
    });

    test('uses final multi-word result to advance', () {
      final matcher = ScriptMatcher();

      matcher.loadScript('this is a simple test');

      matcher.setCurrentWordIndex(1);

      final result = matcher.processTranscript('a simple test', isFinal: true);

      expect(result.index, 4);
      expect(matcher.currentWord, 'test');
    });

    test('can move onto the next script line', () {
      final matcher = ScriptMatcher();

      matcher.loadScript(
        'this is the first line\n'
        'this is the second line',
      );

      matcher.setCurrentWordIndex(4);

      final result = matcher.processTranscript('this is', isFinal: true);

      expect(result.index, 6);
      expect(matcher.currentWord, 'is');
    });

    test('skips co-host lines', () {
      final matcher = ScriptMatcher();

      matcher.loadScript(
        'hello there\n'
        '>> this belongs to somebody else\n'
        'welcome back',
      );

      matcher.setCurrentWordIndex(1);

      final result = matcher.processTranscript('welcome', isFinal: false);

      expect(result.index, 8);
      expect(matcher.currentWord, 'welcome');
    });

    test('does not jump far ahead on a single common word', () {
      final matcher = ScriptMatcher(lookaheadWindow: 10);

      matcher.loadScript(
        'one two three four five six seven '
        'eight nine the end',
      );

      matcher.setCurrentWordIndex(0);

      final result = matcher.processTranscript('the', isFinal: false);

      expect(result.matched, false);
      expect(matcher.currentWordIndex, 0);
    });

    test('reset returns tracking to initial state', () {
      final matcher = ScriptMatcher();

      matcher.loadScript('one two three');

      matcher.processTranscript('one', isFinal: false);

      matcher.reset();

      expect(matcher.currentWordIndex, -1);

      expect(matcher.currentWord, null);
    });
  });
}
