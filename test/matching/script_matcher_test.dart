import 'package:open_auto_teleprompter/matching/script_matcher.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/parsing/script_parser.dart';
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

    test('British script matches American recognition spelling', () {
      final document = _createDocument(
        'The camera and display use different colour systems.',
      );
      final matcher = ScriptMatcher(document: document);
      matcher.setCurrentWordIndex(document.words.indexOf('display'));

      final result = matcher.processTranscript(
        'DIFFERENT COLOR SYSTEMS',
        isFinal: false,
      );

      expect(result.matched, isTrue);
      expect(result.wordsUsed, 3);
      expect(matcher.currentWordIndex, document.words.indexOf('systems.'));
      expect(document.wordAt(6), 'colour');
      expect(document.normalizedWordAt(6), 'color');
    });

    test('American script matches British recognition spelling', () {
      final matcher = _createMatcher(
        'We organize the color program in the center.',
      );

      final result = matcher.processTranscript(
        'ORGANISE THE COLOUR PROGRAMME IN THE CENTRE',
        isFinal: true,
      );

      expect(result.matched, isTrue);
      expect(matcher.currentWord, 'center.');
    });

    test('French document does not apply English spelling equivalents', () {
      final document = ScriptParser().parse('Le programme est au centre.');
      // The document is constructed with an explicit regional tag to ensure
      // future multilingual models don't inherit English transformations.
      final frenchDocument = TeleprompterDocument(
        sourceText: document.sourceText,
        lines: document.lines,
        declaredTeleprompterScriptLanguageTag: 'fr-CA',
      );

      expect(frenchDocument.normalizedWordAt(1), 'programme');
      expect(frenchDocument.normalizedWordAt(4), 'centre');
      expect(document.normalizedWordAt(1), 'program');
    });

    test('equivalence also supports a distant recovery phrase', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'The opening words establish the current reading position. '
        'Some other sentences explain the camera and its operation. '
        'More words make this a sufficiently long passage to recover. '
        'The display uses different colour systems in its output.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('incorrect text', isFinal: false);
      elapsed = const Duration(seconds: 2);

      final result = matcher.processTranscript(
        'DIFFERENT COLOR SYSTEMS IN',
        isFinal: false,
      );

      expect(result.matched, isTrue);
      expect(result.wordsUsed, 4);
      expect(matcher.currentWordIndex, document.words.indexOf('in'));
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

    test(
      'recovers on a distinctive three-word phrase before a fourth word',
      () {
        var elapsed = Duration.zero;
        final document = _createDocument(
          'A LUT can help but it is not necessarily the same thing as a '
          'colour space transform. '
          'In DaVinci Resolve we might transform Rec.2020 into Rec.2100 HLG '
          'or use ST2084 for a PQ delivery.',
        );
        final matcher = ScriptMatcher(
          document: document,
          recoveryElapsedTime: () => elapsed,
        );
        matcher.setCurrentWordIndex(document.words.indexOf('transform.'));
        matcher.processTranscript('indiving she', isFinal: false);
        elapsed = const Duration(seconds: 2);

        // Sherpa produced RESOLVE WE MIGHT before it recognised TRANSFORM.
        final result = matcher.processTranscript(
          'INDIVING SHE RESOLVE WE MIGHT',
          isFinal: false,
        );

        expect(result.matched, isTrue);
        expect(result.wordsUsed, 3);
        expect(matcher.currentWordIndex, document.words.indexOf('might'));
      },
    );

    test('three-word recovery rejects repeated distant evidence', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'Starting passage has enough words to establish the position. '
        'Several other words separate the first and second examples. '
        'Resolve we might encounter an unusual expression here. '
        'Many more words lead to the next example in the passage. '
        'Resolve we might continue with another example today.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('unrecognised', isFinal: false);
      elapsed = const Duration(seconds: 2);

      final result = matcher.processTranscript(
        'RESOLVE WE MIGHT',
        isFinal: false,
      );

      expect(result.matched, isFalse);
      expect(matcher.currentWordIndex, 0);
    });

    test('French repeated phrase overlapping current position blocks distant recovery', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'Bonjour et bienvenue dans cette courte démonstration. '
        'Nous allons vérifier que le téléprompteur suit correctement ma voix '
        'en français. Les images sont lumineuses, les couleurs sont '
        'naturelles et le résultat est agréable à regarder. '
        'Je peux parler lentement, puis accélérer légèrement sans perdre '
        'le fil de mon texte. Maintenant, je fais une courte pause. '
        'Après cette pause, je reprends la lecture pour vérifier que le '
        'défilement continue normalement. Enfin, je termine ce petit essai.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );

      // The recognizer has reached "que" near the beginning. Its growing
      // transcript contains "vérifier que le", but the same three words
      // occur again much later. The first occurrence starts one word behind
      // the current position and must not be ignored as an ambiguity.
      matcher.setCurrentWordIndex(10);
      matcher.processTranscript('unrecognised', isFinal: false);
      elapsed = const Duration(seconds: 2);

      final result = matcher.processTranscript(
        'BONJOUR EST BIENVENU DANS CETTE COURTE DÉMONSTRATION '
        'NOUS AVONS VÉRIFIER QUE LE TÉLÉPOMPTEUR SOIT CORRE',
        isFinal: false,
      );

      expect(matcher.currentWordIndex, lessThanOrEqualTo(13));
      expect(result.index, lessThanOrEqualTo(13));
    });

    test('three common short words cannot trigger distant recovery', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'An opening sentence sets the place for the presenter. '
        'Many other words intervene before the phrase at the end. '
        'For a PQ delivery additional transforms are available.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('unrecognised', isFinal: false);
      elapsed = const Duration(seconds: 2);

      final result = matcher.processTranscript('FOR A PQ', isFinal: false);

      expect(result.matched, isFalse);
      expect(matcher.currentWordIndex, 0);
    });

    test(
      'recovers past misrecognised EOTF terms using nearby ordinary words',
      () {
        var elapsed = Duration.zero;
        final document = _createDocument(
          'Opening words before the challenging technical passage. '
          'Several ordinary sentences follow before the acronyms begin. '
          'The camera and monitor can display images in different ways. '
          'In DaVinci Resolve we might transform Rec.2020 into Rec.2100 HLG '
          'or use ST2084 for a PQ delivery. '
          'The EOTF OETF and OOTF describe different stages of the signal '
          'and confusing these terms can lead to unexpected brightness.',
        );
        final matcher = ScriptMatcher(
          document: document,
          recoveryElapsedTime: () => elapsed,
        );

        // Simulate continued recognition without any usable local match.
        expect(
          matcher
              .processTranscript(
                'unrecognised technical speech',
                isFinal: false,
              )
              .matched,
          isFalse,
        );
        elapsed = const Duration(seconds: 2);

        final result = matcher.processTranscript(
          'PIQUA DELIVERY THE EOT F O E T F AND O O T F '
          'DESCRIBE DIFFERENT STAGES OF THE SIGNAL',
          isFinal: false,
        );

        expect(result.matched, isTrue);
        expect(result.wordsUsed, 4);
        expect(matcher.currentWordIndex, document.words.indexOf('signal'));
        expect(matcher.currentWordIndex, greaterThan(10));
      },
    );

    test('does not widen search before the recovery delay', () {
      var elapsed = Duration.zero;
      final matcher = _createMatcher(
        'Alpha beta gamma delta epsilon zeta eta theta iota kappa '
        'lambda mu nu xi omicron pi rho sigma tau upsilon '
        'distinctive passage appears here at last.',
      );
      // Using a separate matcher with injectable time keeps the test
      // deterministic without waiting in real time.
      final controlled = ScriptMatcher(
        document: matcher.document,
        recoveryElapsedTime: () => elapsed,
      );
      controlled.processTranscript('unknown speech', isFinal: false);
      elapsed = const Duration(milliseconds: 1400);
      final result = controlled.processTranscript(
        'distinctive passage appears here',
        isFinal: false,
      );
      expect(result.matched, isFalse);
      expect(controlled.currentWordIndex, 0);
    });

    test('rejects ambiguous repeated phrases in the wider window', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'Beginning words provide a position anchor for the speaker. '
        'Many other words appear here before the repeated text. '
        'Describe different stages of the signal and then continue. '
        'Several intervening phrases occupy the following lines of text. '
        'Describe different stages of the signal and then continue.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('unknown speech', isFinal: false);
      elapsed = const Duration(seconds: 3);
      final result = matcher.processTranscript(
        'DESCRIBE DIFFERENT STAGES OF THE SIGNAL',
        isFinal: false,
      );
      expect(result.matched, isFalse);
      expect(matcher.currentWordIndex, 0);
    });

    test('nearby duplicate also blocks an otherwise unique distant recovery', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'Describe different stages of the signal in our opening words. '
        'Many intervening words help the presenter move on with this passage. '
        'The camera and the monitor should agree on output transforms. '
        'Describe different stages of the signal once again at the end.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('unknown', isFinal: false);
      elapsed = const Duration(seconds: 2);
      final result = matcher.processTranscript(
        'DESCRIBE DIFFERENT STAGES OF THE SIGNAL',
        isFinal: false,
      );
      // The same four-word sequences exist near the current position and
      // farther ahead, so the wider recovery search must reject them.
      expect(matcher.currentWordIndex, lessThanOrEqualTo(10));
      expect(result.index, lessThanOrEqualTo(10));
    });

    test(
      'recent final evidence takes precedence over stale earlier phrases',
      () {
        var elapsed = Duration.zero;
        final document = _createDocument(
          'Starting point with other words we might mention. '
          'Some ordinary words occupy the space between these ideas. '
          'Even more ordinary speech carries on for a while. '
          'The EOTF and OETF describe different stages of the signal.',
        );
        final matcher = ScriptMatcher(
          document: document,
          recoveryElapsedTime: () => elapsed,
        );
        matcher.processTranscript('unrelated recognition', isFinal: false);
        elapsed = const Duration(seconds: 2);
        final result = matcher.processTranscript(
          'WE MIGHT PEKIU DELIVERY E O T F '
          'DESCRIBE DIFFERENT STAGES OF THE SIGNAL',
          isFinal: true,
        );
        expect(result.matched, isTrue);
        expect(matcher.currentWordIndex, document.words.indexOf('signal.'));
      },
    );

    test(
      'nearby plural wording prevents a jump to a repeated singular phrase',
      () {
        final document = _createDocument(
          'The aim is to keep the presenters place even when one or two '
          'unfamiliar expressions are missed. The words before and after '
          'an unfamiliar expression often tell us enough to continue safely.',
        );
        final matcher = ScriptMatcher(document: document);
        final firstUnfamiliar = document.words.indexOf('unfamiliar');
        final firstExpressions = document.words.indexOf('expressions');
        final secondExpression = document.words.indexOf('expression');

        matcher.setCurrentWordIndex(firstUnfamiliar);
        final result = matcher.processTranscript(
          'UNFAMILIAR EXPRESSION',
          isFinal: false,
        );

        expect(result.matched, isTrue);
        expect(result.index, firstExpressions);
        expect(result.index, isNot(secondExpression));
        expect(matcher.currentWordIndex, firstExpressions);
      },
    );

    test('a genuinely distant exact phrase still matches without nearby variant', () {
      final document = _createDocument(
        'An ordinary opening passage describes a familiar concept before '
        'another unrelated thought. At last an unfamiliar expression appears.',
      );
      final matcher = ScriptMatcher(document: document);
      matcher.setCurrentWordIndex(document.words.indexOf('another'));

      final result = matcher.processTranscript(
        'UNFAMILIAR EXPRESSION',
        isFinal: false,
      );

      expect(result.matched, isTrue);
      expect(result.index, document.words.indexOf('expression'));
    });

    test('manual seek clears accumulated recovery time', () {
      var elapsed = Duration.zero;
      final document = _createDocument(
        'One two three four five six seven eight nine ten '
        'eleven twelve thirteen fourteen fifteen sixteen '
        'distinctive recovery phrase comes now.',
      );
      final matcher = ScriptMatcher(
        document: document,
        recoveryElapsedTime: () => elapsed,
      );
      matcher.processTranscript('unknown speech', isFinal: false);
      elapsed = const Duration(seconds: 5);
      matcher.setCurrentWordIndex(0);
      // The first result after seeking establishes a new timing anchor.
      final result = matcher.processTranscript(
        'distinctive recovery phrase comes',
        isFinal: false,
      );
      expect(result.matched, isFalse);
      expect(matcher.currentWordIndex, 0);
    });
    test(
      'silent non-spoken boundary prevents late final hypothesis crossing',
      () {
        final document = _createDocument(
          'We are finishing the previous passage.\n\n'
          ':::stage\nIdent Video\n:::\n\n'
          '## Introduction\n'
          'We are opening the next passage.',
        );
        final matcher = ScriptMatcher(document: document);
        final previousEnd =
            document.lines.first.startWordIndex +
            document.lines.first.words.length -
            1;
        matcher.setCurrentWordIndex(previousEnd);

        // A late hypothesis from the previous utterance can contain a phrase
        // that also occurs in the following passage.
        const lateResult = 'We are opening the next passage';
        final guarded = matcher.processTranscript(
          lateResult,
          isFinal: true,
          maximumWordIndex: previousEnd,
        );
        // Reconfirmation of the final word is allowed; crossing the boundary
        // into the next passage is not.
        expect(guarded.index, lessThanOrEqualTo(previousEnd));
        expect(matcher.currentWordIndex, previousEnd);

        // The restriction is per recognition event, not a permanent barrier.
        final resumed = matcher.processTranscript(lateResult, isFinal: false);
        expect(resumed.matched, isTrue);
        expect(matcher.currentWordIndex, greaterThan(previousEnd));
      },
    );
  });
}
