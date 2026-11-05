import 'package:auto_teleprompter/models/script_line.dart';
import 'package:auto_teleprompter/teleprompter/teleprompter_velocity_controller.dart';
import 'package:auto_teleprompter/teleprompter/teleprompter_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final words = List<String>.generate(120, (index) => 'word$index');
  final lines = [
    ScriptLine(
      text: words.join(' '),
      words: words,
      startWordIndex: 0,
      type: ScriptLineType.spoken,
      isCoHost: false,
    ),
  ];

  double offset(WidgetTester tester) {
    return tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
  }

  testWidgets('position-driven mode does not scroll without a word update', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            lines: lines,
            currentWordIndex: 3,
            spokenWordCount: words.length,
            fontSize: 30,
          ),
        ),
      ),
    );
    await tester.pump();
    final originalOffset = offset(tester);

    await tester.pump(const Duration(seconds: 2));

    expect(offset(tester), closeTo(originalOffset, 0.001));
  });

  testWidgets('stage directions traverse at normal physical speed', (
    tester,
  ) async {
    final firstWords = List<String>.generate(12, (i) => 'start$i');
    final secondWords = List<String>.generate(12, (i) => 'finish$i');
    final stageLines = List<String>.generate(
      8,
      (i) => 'Stage direction $i: pause and adjust the camera framing.',
    );
    final documentLines = <ScriptLine>[
      ScriptLine(
        text: firstWords.join(' '),
        words: firstWords,
        startWordIndex: 0,
        type: ScriptLineType.spoken,
        isCoHost: false,
      ),
      for (final stageText in stageLines)
        ScriptLine(
          text: stageText,
          words: const [],
          startWordIndex: firstWords.length,
          type: ScriptLineType.stageDirection,
          isCoHost: false,
        ),
      ScriptLine(
        text: secondWords.join(' '),
        words: secondWords,
        startWordIndex: firstWords.length,
        type: ScriptLineType.spoken,
        isCoHost: false,
      ),
    ];

    final controller = TeleprompterVelocityController()..start();
    var elapsedMs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            lines: documentLines,
            currentWordIndex: 11,
            spokenWordCount: 24,
            followMode: TeleprompterFollowMode.velocityDriven,
            velocityFollowingActive: true,
            velocityController: controller,
            velocityElapsedMilliseconds: () => elapsedMs,
            velocityBaseWordsPerMinute: () => 120,
            fontSize: 30,
          ),
        ),
      ),
    );
    controller.observeConfirmedWord(wordIndex: 11, elapsedMs: 0);
    elapsedMs = 100;
    await tester.pump(const Duration(milliseconds: 100));
    final before = offset(tester);

    elapsedMs = 1100;
    await tester.pump(const Duration(seconds: 1));
    final travelled = offset(tester) - before;

    // Eight displayed stage directions should not be crossed in the time
    // allocated to a single spoken-word interval.
    expect(travelled, greaterThan(0));
    expect(travelled, lessThan(100));
    expect(controller.confirmedWordIndex, 11);
  });

  testWidgets('silence traverses stage direction but not normal prose', (tester) async {
    final intro = List<String>.generate(12, (i) => 'intro$i');
    final outro = List<String>.generate(12, (i) => 'outro$i');
    final gapLines = <ScriptLine>[
      ScriptLine(text: intro.join(' '), words: intro, startWordIndex: 0,
          type: ScriptLineType.spoken, isCoHost: false),
      for (var i = 0; i < 6; i++)
        ScriptLine(text: 'Stage direction $i: adjust camera and lighting',
            words: const [], startWordIndex: 12,
            type: ScriptLineType.stageDirection, isCoHost: false),
      ScriptLine(text: '', words: const [], startWordIndex: 12,
          type: ScriptLineType.spacer, isCoHost: false),
      ScriptLine(text: outro.join(' '), words: outro, startWordIndex: 12,
          type: ScriptLineType.spoken, isCoHost: false),
    ];
    Future<double> runPause(List<ScriptLine> testLines, int confirmed) async {
      final controller = TeleprompterVelocityController()..start();
      var elapsedMs = 0;
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TeleprompterView(
          lines: testLines, currentWordIndex: confirmed,
          spokenWordCount: 24, followMode: TeleprompterFollowMode.velocityDriven,
          velocityFollowingActive: true, velocityController: controller,
          velocityElapsedMilliseconds: () => elapsedMs,
          velocityBaseWordsPerMinute: () => 120, fontSize: 30,
        ))),
      );
      controller.observeConfirmedWord(wordIndex: confirmed, elapsedMs: 0);
      elapsedMs = 100;
      await tester.pump(const Duration(milliseconds: 100));
      final initial = offset(tester);
      controller.observeSpeechActivity(speechDetected: false, elapsedMs: 100);
      // Long stage-direction blocks may require substantially more than
      // 17 seconds at the deliberately bounded physical scroll rate.
      // Allow the transition to finish before asserting that it stays put.
      for (var i = 0; i < 240; i++) {
        elapsedMs += 100;
        await tester.pump(const Duration(milliseconds: 100));
      }
      final travelled = offset(tester) - initial;
      final atStop = offset(tester);
      for (var i = 0; i < 30; i++) {
        elapsedMs += 100;
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(offset(tester), closeTo(atStop, 0.1));
      return travelled;
    }

    final stageTravel = await runPause(gapLines, 11);
    expect(stageTravel, greaterThan(30));
    await tester.pumpWidget(const SizedBox.shrink());

    // The recogniser may fail to confirm the last one or two spoken words.
    // Sustained silence still permits a transition, but not from farther
    // back in the passage.
    final oneMissed = await runPause(gapLines, 10);
    expect(oneMissed, greaterThan(30));
    await tester.pumpWidget(const SizedBox.shrink());
    final twoMissed = await runPause(gapLines, 9);
    expect(twoMissed, greaterThan(30));
    await tester.pumpWidget(const SizedBox.shrink());
    final threeMissed = await runPause(gapLines, 8);
    expect(threeMissed, closeTo(0, 0.1));
    await tester.pumpWidget(const SizedBox.shrink());

    final proseTravel = await runPause(lines, 10);
    expect(proseTravel, closeTo(0, 0.1));
  });

  testWidgets('velocity anchor uses viewport centre, not legacy reading band', (
    tester,
  ) async {
    Future<double> anchoredOffset(double readingPosition) async {
      final controller = TeleprompterVelocityController()..start();
      var elapsedMs = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeleprompterView(
              lines: lines,
              currentWordIndex: 30,
              spokenWordCount: words.length,
              followMode: TeleprompterFollowMode.velocityDriven,
              velocityFollowingActive: true,
              velocityController: controller,
              velocityElapsedMilliseconds: () => elapsedMs,
              velocityBaseWordsPerMinute: () => 120,
              readingPosition: readingPosition,
              fontSize: 30,
            ),
          ),
        ),
      );
      controller.observeConfirmedWord(wordIndex: 30, elapsedMs: 0);
      elapsedMs = 100;
      await tester.pump(const Duration(milliseconds: 100));
      return offset(tester);
    }

    final offsetAtLegacyBand = await anchoredOffset(0.30);
    await tester.pumpWidget(const SizedBox.shrink());
    final offsetAtOtherBand = await anchoredOffset(0.70);

    // Changing the legacy follower's band must not move the velocity anchor:
    // both runs position the confirmed word at the physical screen centre.
    expect(offsetAtLegacyBand, closeTo(offsetAtOtherBand, 1));
  });

  testWidgets('first recognition does not reposition the centred opening text', (
    tester,
  ) async {
    final controller = TeleprompterVelocityController()..start();
    var elapsedMs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            lines: lines,
            currentWordIndex: 0,
            spokenWordCount: words.length,
            followMode: TeleprompterFollowMode.velocityDriven,
            velocityFollowingActive: true,
            velocityController: controller,
            velocityElapsedMilliseconds: () => elapsedMs,
            velocityBaseWordsPerMinute: () => 120,
            readingPosition: 0.30,
            fontSize: 30,
          ),
        ),
      ),
    );
    await tester.pump();
    final initialOffset = offset(tester);

    // Simulate a first ASR match several words into the opening passage.
    // With zero elapsed time, only the anchor may act; it must not jump.
    controller.observeConfirmedWord(wordIndex: 2, elapsedMs: 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(offset(tester), closeTo(initialOffset, 0.1));
  });

  testWidgets('velocity mode advances visually while match stays stationary', (
    tester,
  ) async {
    final controller = TeleprompterVelocityController()..start();
    var elapsedMs = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            lines: lines,
            currentWordIndex: 3,
            spokenWordCount: words.length,
            followMode: TeleprompterFollowMode.velocityDriven,
            velocityFollowingActive: true,
            velocityController: controller,
            velocityElapsedMilliseconds: () => elapsedMs,
            velocityBaseWordsPerMinute: () => 120,
            fontSize: 30,
          ),
        ),
      ),
    );

    controller.observeConfirmedWord(wordIndex: 3, elapsedMs: 0);
    elapsedMs = 100;
    await tester.pump(const Duration(milliseconds: 100));
    final anchorOffset = offset(tester);

    elapsedMs = 1100;
    await tester.pump(const Duration(seconds: 1));
    final advancedOffset = offset(tester);

    expect(advancedOffset, greaterThan(anchorOffset));
    expect(controller.confirmedWordIndex, 3);

    // Even a later confirmed match only changes the velocity command;
    // it does not teleport the display directly to that new position.
    controller.observeConfirmedWord(wordIndex: 40, elapsedMs: 1200);
    elapsedMs = 1216;
    await tester.pump(const Duration(milliseconds: 16));
    expect((offset(tester) - advancedOffset).abs(), lessThan(50));

    controller.stop();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            lines: lines,
            currentWordIndex: 40,
            spokenWordCount: words.length,
            followMode: TeleprompterFollowMode.velocityDriven,
            velocityFollowingActive: false,
            velocityController: controller,
            velocityElapsedMilliseconds: () => elapsedMs,
            velocityBaseWordsPerMinute: () => 120,
            fontSize: 30,
          ),
        ),
      ),
    );
    final stoppedOffset = offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(offset(tester), closeTo(stoppedOffset, 0.001));
  });
}
