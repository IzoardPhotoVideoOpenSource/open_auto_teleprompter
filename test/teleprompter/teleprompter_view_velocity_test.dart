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
