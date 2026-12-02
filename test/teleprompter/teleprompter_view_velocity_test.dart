import 'package:open_auto_teleprompter/models/script_line.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/parsing/script_parser.dart';
import 'package:open_auto_teleprompter/teleprompter/teleprompter_velocity_controller.dart';
import 'package:open_auto_teleprompter/teleprompter/teleprompter_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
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

  final document = TeleprompterDocument(
    sourceText: words.join(' '),
    lines: lines,
  );

  double offset(WidgetTester tester) {
    return tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
  }

  testWidgets('stopped teleprompter does not scroll without recognition', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: document,
            currentWordIndex: 3,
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

  testWidgets('manual scroll highlights selected word at the reading row', (
    tester,
  ) async {
    var selectedWordIndex = 0;
    var positionRequestId = 0;
    var scrollStarts = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: selectedWordIndex,
              positionRequestId: positionRequestId,
              fontSize: 30,
              showCurrentWordIndicator: true,
              manualScrollingEnabled: true,
              onManualScrollStart: () => scrollStarts++,
              onManualScrollEnd: (wordIndex) {
                setState(() {
                  selectedWordIndex = wordIndex;
                  positionRequestId++;
                });
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -550),
    );
    await tester.pumpAndSettle();

    expect(scrollStarts, 1);
    expect(selectedWordIndex, greaterThan(0));
    expect(positionRequestId, 1);

    final spokenLineFinder = find.byType(RichText).last;
    final spokenLine = tester.widget<RichText>(spokenLineFinder);
    final wordSpans = (spokenLine.text as TextSpan).children!.cast<TextSpan>();
    expect(
      wordSpans[selectedWordIndex].style?.decoration,
      TextDecoration.underline,
    );

    // The selected word must also be *visible* at the reading row. A
    // correctly styled span elsewhere in the document is not sufficient.
    final textStart = words
        .take(selectedWordIndex)
        .fold<int>(0, (length, word) => length + word.length + 1);
    final paragraph = tester.renderObject<RenderParagraph>(spokenLineFinder);
    final selectionBoxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: textStart,
        extentOffset: textStart + words[selectedWordIndex].length,
      ),
    );
    expect(selectionBoxes, isNotEmpty);
    final selectedCentre = paragraph.localToGlobal(
      selectionBoxes.first.toRect().center,
    );
    final viewportFinder = find.byType(SingleChildScrollView);
    final viewportTop = tester.getTopLeft(viewportFinder).dy;
    final viewportHeight = tester.getSize(viewportFinder).height;
    final readingRowY = viewportTop + viewportHeight * 0.30;
    expect(selectedCentre.dy, closeTo(readingRowY, 5));

    // The programmed positioning must not be mistaken for a second drag.
    await tester.pump(const Duration(milliseconds: 200));
    expect(scrollStarts, 1);
  });

  testWidgets('cancelled drag during viewport rotation completes once', (
    tester,
  ) async {
    var selectedWordIndex = 10;
    var positionRequestId = 0;
    var scrollStarts = 0;
    var manualRepositioning = false;
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: selectedWordIndex,
              positionRequestId: positionRequestId,
              fontSize: 30,
              showCurrentWordIndicator: true,
              manualScrollingEnabled: true,
              manualRepositioning: manualRepositioning,
              onManualScrollStart: () => setState(() {
                scrollStarts++;
                manualRepositioning = true;
              }),
              onManualScrollEnd: (wordIndex) => setState(() {
                selectedWordIndex = wordIndex;
                positionRequestId++;
                manualRepositioning = false;
              }),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(SingleChildScrollView);
    final gesture = await tester.startGesture(tester.getCenter(viewport));
    await gesture.moveBy(const Offset(0, -50));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, -180));
    await tester.pump();
    expect(scrollStarts, 1);
    expect(manualRepositioning, isTrue);
    await gesture.cancel();
    await tester.binding.setSurfaceSize(const Size(800, 400));
    await tester.pumpAndSettle();
    expect(positionRequestId, 1);
    expect(manualRepositioning, isFalse);

    final spokenText = find.descendant(
      of: find.byType(TeleprompterView),
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(spokenText);
    final start = words
        .take(selectedWordIndex)
        .fold<int>(0, (total, word) => total + word.length + 1);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: start,
        extentOffset: start + words[selectedWordIndex].length,
      ),
    );
    expect(boxes, isNotEmpty);
    final centre = paragraph.localToGlobal(boxes.first.toRect().center);
    final row =
        tester.getTopLeft(viewport).dy + tester.getSize(viewport).height * 0.30;
    expect(centre.dy, closeTo(row, 5));

    // A fresh gesture must still work after the cancellation.
    await tester.drag(viewport, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(scrollStarts, 2);
    expect(positionRequestId, 2);
    expect(manualRepositioning, isFalse);
  });

  testWidgets('backward reposition highlights its selected word', (
    tester,
  ) async {
    var selectedWordIndex = 0;
    var positionRequestId = 0;
    var scrollEnds = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: selectedWordIndex,
              positionRequestId: positionRequestId,
              fontSize: 30,
              showCurrentWordIndicator: true,
              manualScrollingEnabled: true,
              onManualScrollEnd: (wordIndex) {
                scrollEnds++;
                setState(() {
                  selectedWordIndex = wordIndex;
                  positionRequestId++;
                });
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();
    final forwardWordIndex = selectedWordIndex;
    expect(forwardWordIndex, greaterThan(0));

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(scrollEnds, 2);
    expect(selectedWordIndex, lessThan(forwardWordIndex));

    final paragraphFinder = find.byType(RichText).last;
    final richText = tester.widget<RichText>(paragraphFinder);
    final spans = (richText.text as TextSpan).children!.cast<TextSpan>();
    expect(
      spans[selectedWordIndex].style?.decoration,
      TextDecoration.underline,
    );

    final textStart = words
        .take(selectedWordIndex)
        .fold<int>(0, (length, word) => length + word.length + 1);
    final paragraph = tester.renderObject<RenderParagraph>(paragraphFinder);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: textStart,
        extentOffset: textStart + words[selectedWordIndex].length,
      ),
    );
    expect(boxes, isNotEmpty);
    final selectedY = paragraph.localToGlobal(boxes.first.toRect().center).dy;
    final viewportFinder = find.byType(SingleChildScrollView);
    final rowY =
        tester.getTopLeft(viewportFinder).dy +
        tester.getSize(viewportFinder).height * 0.30;
    expect(selectedY, closeTo(rowY, 5));
  });

  testWidgets('fling keeps inertia and selects a word after settling', (
    tester,
  ) async {
    // A short script can reach maxScrollExtent during the drag itself,
    // making it impossible to observe subsequent ballistic movement.
    final longWords = List<String>.generate(1000, (index) => 'word$index');
    final longDocument = TeleprompterDocument(
      sourceText: longWords.join(' '),
      lines: [
        ScriptLine(
          text: longWords.join(' '),
          words: longWords,
          startWordIndex: 0,
          type: ScriptLineType.spoken,
          isCoHost: false,
        ),
      ],
    );
    var selectionCount = 0;
    var selectedWordIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TeleprompterView(
              teleprompterScriptDocument: longDocument,
              currentWordIndex: selectedWordIndex,
              fontSize: 30,
              showCurrentWordIndicator: true,
              manualScrollingEnabled: true,
              onManualScrollEnd: (wordIndex) {
                selectionCount++;
                setState(() => selectedWordIndex = wordIndex);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
      1800,
    );
    final offsetAtRelease = offset(tester);
    // Start the first post-gesture frame before advancing simulated time.
    // Without it the animation's initial timestamp may not be established.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    // Releasing a fling must not stop its movement or select prematurely.
    expect(offset(tester), greaterThan(offsetAtRelease));
    expect(selectionCount, 0);

    await tester.pumpAndSettle();
    expect(selectionCount, 1);
    expect(selectedWordIndex, greaterThan(0));
  });

  testWidgets('slow drag completes promptly after finger release', (
    tester,
  ) async {
    var selectionCount = 0;
    var selectedWordIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: selectedWordIndex,
              fontSize: 30,
              showCurrentWordIndicator: true,
              manualScrollingEnabled: true,
              onManualScrollEnd: (wordIndex) {
                selectionCount++;
                setState(() => selectedWordIndex = wordIndex);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SingleChildScrollView)),
    );
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump(const Duration(milliseconds: 400));
    // No handoff while the presenter is still holding the scroll.
    expect(selectionCount, 0);
    await gesture.up();

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(selectionCount, 1);
    expect(selectedWordIndex, greaterThan(0));
  });

  testWidgets('scroll ending on non-spoken text still selects a word', (
    tester,
  ) async {
    const spokenWordsBefore = ['First', 'passage'];
    const spokenWordsAfter = ['Next', 'passage'];
    final longStageDirection = List.filled(600, 'direction').join(' ');
    final mixedDocument = TeleprompterDocument(
      sourceText: 'First passage\n$longStageDirection\nNext passage',
      lines: [
        const ScriptLine(
          text: 'First passage',
          words: spokenWordsBefore,
          startWordIndex: 0,
          type: ScriptLineType.spoken,
          isCoHost: false,
        ),
        ScriptLine(
          text: longStageDirection,
          words: const [],
          startWordIndex: 2,
          type: ScriptLineType.stageDirection,
          isCoHost: false,
        ),
        const ScriptLine(
          text: 'Next passage',
          words: spokenWordsAfter,
          startWordIndex: 2,
          type: ScriptLineType.spoken,
          isCoHost: false,
        ),
      ],
    );
    var selectionCount = 0;
    var selection = -1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: mixedDocument,
            currentWordIndex: 0,
            fontSize: 30,
            manualScrollingEnabled: true,
            onManualScrollEnd: (wordIndex) {
              selectionCount++;
              selection = wordIndex;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The opening spoken line is above the viewport and the next spoken
    // line is below it. Only the stage direction is visible when we settle.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();

    expect(selectionCount, 1);
    expect(selection, inInclusiveRange(0, 3));
  });

  testWidgets('stale recognition keeps confirmed word in the top ten percent', (
    tester,
  ) async {
    final controller = TeleprompterVelocityController()..start();
    var elapsedMs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: document,
            currentWordIndex: 0,
            velocityFollowingActive: true,
            velocityController: controller,
            velocityElapsedMilliseconds: () => elapsedMs,
            velocityBaseWordsPerMinute: () => 180,
            fontSize: 30,
          ),
        ),
      ),
    );

    controller.observeConfirmedWord(wordIndex: 0, elapsedMs: 0);
    controller.observeSpeechActivity(speechDetected: true, elapsedMs: 0);
    elapsedMs = 100;
    await tester.pump(const Duration(milliseconds: 100));
    final initialOffset = offset(tester);
    final viewportHeight = tester
        .getSize(find.byType(SingleChildScrollView))
        .height;

    // Keep speech activity present but do not deliver any new word matches,
    // reproducing the false-activity/stale-recognition sequence in test 2.
    for (var i = 0; i < 120; i++) {
      elapsedMs += 100;
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(offset(tester), greaterThan(initialOffset));
    expect(
      offset(tester),
      lessThanOrEqualTo(initialOffset + viewportHeight * 0.20 + 2),
    );
    expect(controller.confirmedWordIndex, 0);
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
            teleprompterScriptDocument: TeleprompterDocument(
              sourceText: '',
              lines: documentLines,
            ),
            currentWordIndex: 11,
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

  testWidgets('silence traverses stage direction but not normal prose', (
    tester,
  ) async {
    final intro = List<String>.generate(12, (i) => 'intro$i');
    final outro = List<String>.generate(12, (i) => 'outro$i');
    final gapLines = <ScriptLine>[
      ScriptLine(
        text: intro.join(' '),
        words: intro,
        startWordIndex: 0,
        type: ScriptLineType.spoken,
        isCoHost: false,
      ),
      // A formatting spacer before a genuine stage block must not block it.
      const ScriptLine(
        text: '',
        words: [],
        startWordIndex: 12,
        type: ScriptLineType.spacer,
        isCoHost: false,
      ),
      for (var i = 0; i < 6; i++)
        ScriptLine(
          text: 'Stage direction $i: adjust camera and lighting',
          words: const [],
          startWordIndex: 12,
          type: ScriptLineType.stageDirection,
          isCoHost: false,
        ),
      ScriptLine(
        text: '',
        words: const [],
        startWordIndex: 12,
        type: ScriptLineType.spacer,
        isCoHost: false,
      ),
      // More than one trailing spacer still belongs to the transition.
      const ScriptLine(
        text: '',
        words: [],
        startWordIndex: 12,
        type: ScriptLineType.spacer,
        isCoHost: false,
      ),
      ScriptLine(
        text: outro.join(' '),
        words: outro,
        startWordIndex: 12,
        type: ScriptLineType.spoken,
        isCoHost: false,
      ),
    ];
    Future<double> runPause(List<ScriptLine> testLines, int confirmed) async {
      final controller = TeleprompterVelocityController()..start();
      var elapsedMs = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeleprompterView(
              teleprompterScriptDocument: TeleprompterDocument(
                sourceText: '',
                lines: testLines,
              ),
              currentWordIndex: confirmed,
              velocityFollowingActive: true,
              velocityController: controller,
              velocityElapsedMilliseconds: () => elapsedMs,
              velocityBaseWordsPerMinute: () => 120,
              fontSize: 30,
            ),
          ),
        ),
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
    await tester.pumpWidget(const SizedBox.shrink());

    // The previous implementation treated any non-spoken gap as a stage
    // transition, including an ordinary blank line after spoken prose.
    final parser = ScriptParser();
    final firstParagraph = intro.join(' ');
    final nextParagraph = outro.join(' ');

    final oneSpacer = parser.parse('$firstParagraph\n\n$nextParagraph');
    final oneSpacerTravel = await runPause(oneSpacer.lines, 11);
    expect(oneSpacerTravel, closeTo(0, 0.1));
    await tester.pumpWidget(const SizedBox.shrink());

    final multipleSpacers = parser.parse(
      '$firstParagraph\n\n\n\n$nextParagraph',
    );
    final multipleSpacersTravel = await runPause(multipleSpacers.lines, 10);
    expect(multipleSpacersTravel, closeTo(0, 0.1));
    await tester.pumpWidget(const SizedBox.shrink());

    // Markdown headings, like stage directions, are explicit non-spoken
    // sections which should be traversed even when the presenter is silent.
    final heading = parser.parse(
      '$firstParagraph\n\n## Next section\n\n$nextParagraph',
    );
    final headingTravel = await runPause(heading.lines, 11);
    expect(headingTravel, greaterThan(10));
    await tester.pumpWidget(const SizedBox.shrink());

    final headingWithSpacers = parser.parse(
      '$firstParagraph\n\n\n# New chapter\n\n\n$nextParagraph',
    );
    final headingWithSpacersTravel = await runPause(
      headingWithSpacers.lines,
      10,
    );
    expect(headingWithSpacersTravel, greaterThan(10));
    await tester.pumpWidget(const SizedBox.shrink());

    // This is a layout defect, not a language-dependent VAD behaviour.
    final french = parser.parse(
      '<!-- teleprompter-language: fr-FR -->\n'
      'Maintenant, je fais une courte pause.\n\n'
      'Je reprends la lecture du paragraphe suivant.',
    );
    final frenchTravel = await runPause(french.lines, 5);
    expect(frenchTravel, closeTo(0, 0.1));
    await tester.pumpWidget(const SizedBox.shrink());

    // Use actual :::stage syntax so this verifies parser-to-view semantics.
    final explicitStage = parser.parse(
      '$firstParagraph\n\n:::stage\n'
      'Adjust the camera framing.\n:::'
      '\n\n\n$nextParagraph',
    );
    final explicitStageTravel = await runPause(explicitStage.lines, 11);
    expect(explicitStageTravel, greaterThan(10));
  });

  testWidgets(
    'silent stage transition persists after a late next-passage match',
    (tester) async {
      final intro = List<String>.generate(12, (i) => 'intro$i');
      final outro = List<String>.generate(12, (i) => 'outro$i');
      final testLines = <ScriptLine>[
        ScriptLine(
          text: intro.join(' '),
          words: intro,
          startWordIndex: 0,
          type: ScriptLineType.spoken,
          isCoHost: false,
        ),
        const ScriptLine(
          text: '',
          words: [],
          startWordIndex: 12,
          type: ScriptLineType.spacer,
          isCoHost: false,
        ),
        for (var i = 0; i < 6; i++)
          ScriptLine(
            text: 'Stage direction $i: prepare the next scene',
            words: const [],
            startWordIndex: 12,
            type: ScriptLineType.stageDirection,
            isCoHost: false,
          ),
        const ScriptLine(
          text: 'Introduction',
          words: [],
          startWordIndex: 12,
          type: ScriptLineType.heading,
          isCoHost: false,
        ),
        ScriptLine(
          text: outro.join(' '),
          words: outro,
          startWordIndex: 12,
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
              teleprompterScriptDocument: TeleprompterDocument(
                sourceText: '',
                lines: testLines,
              ),
              currentWordIndex: 11,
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
      controller.observeSpeechActivity(speechDetected: false, elapsedMs: 100);
      for (var i = 0; i < 15; i++) {
        elapsedMs += 100;
        await tester.pump(const Duration(milliseconds: 100));
      }
      final beforeLateMatch = offset(tester);
      expect(beforeLateMatch, greaterThan(0));

      // The preceding utterance has already ended. A delayed ASR update
      // appears to confirm a word after the stage direction and heading.
      // The scrolling transition must keep its original destination.
      controller.observeConfirmedWord(wordIndex: 13, elapsedMs: elapsedMs);
      for (var i = 0; i < 60; i++) {
        elapsedMs += 100;
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(offset(tester), greaterThan(beforeLateMatch + 20));
    },
  );

  testWidgets('Markdown headings are bold and left aligned', (tester) async {
    final parser = ScriptParser();
    final headings = parser.parse(
      '# Chapter title\n\n'
      'A spoken passage follows.\n\n'
      '## Section title\n\n'
      'Another spoken passage follows.',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: headings,
            currentWordIndex: 0,
            fontSize: 30,
          ),
        ),
      ),
    );
    await tester.pump();

    for (final title in ['Chapter title', 'Section title']) {
      final headingText = tester.widget<Text>(find.text(title));
      expect(headingText.textAlign, TextAlign.left);
      expect(headingText.style?.fontWeight, FontWeight.bold);
      expect(headingText.style?.fontStyle, isNot(FontStyle.italic));
    }
  });

  testWidgets('initial spoken word is placed at 30% of viewport height', (
    tester,
  ) async {
    const wordIndex = 30;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: document,
            currentWordIndex: wordIndex,
            fontSize: 30,
          ),
        ),
      ),
    );
    await tester.pump();

    final spokenText = find.descendant(
      of: find.byType(TeleprompterView),
      matching: find.byType(RichText),
    );
    final renderParagraph = tester.renderObject<RenderParagraph>(spokenText);
    final characterStart = words
        .take(wordIndex)
        .fold<int>(0, (total, word) => total + word.length + 1);
    final boxes = renderParagraph.getBoxesForSelection(
      TextSelection(
        baseOffset: characterStart,
        extentOffset: characterStart + words[wordIndex].length,
      ),
    );
    expect(boxes, isNotEmpty);
    final wordCentre = renderParagraph.localToGlobal(
      boxes.first.toRect().center,
    );
    final viewport = find.byType(SingleChildScrollView);
    final viewportTop = tester.getTopLeft(viewport).dy;
    final viewportHeight = tester.getSize(viewport).height;

    expect(
      (wordCentre.dy - viewportTop) / viewportHeight,
      closeTo(0.30, 0.015),
    );
  });

  for (final following in [false, true]) {
    testWidgets(
      'viewport resize preserves reading row (following=$following)',
      (tester) async {
        const wordIndex = 60;
        final controller = TeleprompterVelocityController()..start();
        controller.observeConfirmedWord(wordIndex: wordIndex, elapsedMs: 0);
        var manualStarts = 0;
        var manualEnds = 0;
        await tester.binding.setSurfaceSize(const Size(800, 400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TeleprompterView(
                teleprompterScriptDocument: document,
                currentWordIndex: wordIndex,
                fontSize: 30,
                showCurrentWordIndicator: true,
                manualScrollingEnabled: true,
                onManualScrollStart: () => manualStarts++,
                onManualScrollEnd: (_) => manualEnds++,
                velocityFollowingActive: following,
                velocityController: controller,
                velocityElapsedMilliseconds: () => 0,
                velocityBaseWordsPerMinute: () => 120,
              ),
            ),
          ),
        );

        void expectReadingRow() {
          final spokenText = find.descendant(
            of: find.byType(TeleprompterView),
            matching: find.byType(RichText),
          );
          final paragraph = tester.renderObject<RenderParagraph>(spokenText);
          final start = words
              .take(wordIndex)
              .fold<int>(0, (total, word) => total + word.length + 1);
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(
              baseOffset: start,
              extentOffset: start + words[wordIndex].length,
            ),
          );
          expect(boxes, isNotEmpty);
          final centre = paragraph.localToGlobal(boxes.first.toRect().center);
          final viewport = find.byType(SingleChildScrollView);
          final row =
              tester.getTopLeft(viewport).dy +
              tester.getSize(viewport).height * 0.30;
          expect(centre.dy, closeTo(row, 5));
          final spans = (tester.widget<RichText>(spokenText).text as TextSpan)
              .children!
              .cast<TextSpan>();
          expect(spans[wordIndex].style?.decoration, TextDecoration.underline);
          expect(controller.confirmedWordIndex, wordIndex);
        }

        await tester.pump();
        expectReadingRow();
        // Width-only, height-only, then both dimensions and reverse rotation.
        for (final size in [
          const Size(720, 400),
          const Size(720, 500),
          const Size(400, 800),
          const Size(800, 400),
        ]) {
          await tester.binding.setSurfaceSize(size);
          await tester.pump();
          await tester.pump();
          expectReadingRow();
        }
        expect(manualStarts, 0);
        expect(manualEnds, 0);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('velocity anchor consistently uses the 30% reading row', (
    tester,
  ) async {
    Future<double> anchoredOffset() async {
      final controller = TeleprompterVelocityController()..start();
      var elapsedMs = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: 30,
              velocityFollowingActive: true,
              velocityController: controller,
              velocityElapsedMilliseconds: () => elapsedMs,
              velocityBaseWordsPerMinute: () => 120,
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

    final firstOffset = await anchoredOffset();
    await tester.pumpWidget(const SizedBox.shrink());
    final secondOffset = await anchoredOffset();

    // Repeated setup places the same word at the same physical reading row.
    expect(firstOffset, closeTo(secondOffset, 1));
  });

  testWidgets(
    'first recognition does not reposition opening text at the reading row',
    (tester) async {
      final controller = TeleprompterVelocityController()..start();
      var elapsedMs = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeleprompterView(
              teleprompterScriptDocument: document,
              currentWordIndex: 0,
              velocityFollowingActive: true,
              velocityController: controller,
              velocityElapsedMilliseconds: () => elapsedMs,
              velocityBaseWordsPerMinute: () => 120,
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
    },
  );

  testWidgets('velocity mode advances visually while match stays stationary', (
    tester,
  ) async {
    final controller = TeleprompterVelocityController()..start();
    var elapsedMs = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeleprompterView(
            teleprompterScriptDocument: document,
            currentWordIndex: 3,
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
            teleprompterScriptDocument: document,
            currentWordIndex: 40,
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
