import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/teleprompter/teleprompter_session_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildOverlay({
    required bool downloading,
    double progress = 0,
    bool checkComplete = true,
    String errorMessage = '',
    VoidCallback? onDownload,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(
              color: Colors.black,
              child: Center(child: Text('Underlying teleprompter')),
            ),
            TeleprompterModelDownloadOverlay(
              downloading: downloading,
              progress: progress,
              checkComplete: checkComplete,
              errorMessage: errorMessage,
              onDownload: onDownload ?? () {},
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('download panel is centred and uses menu-equivalent dimming', (
    tester,
  ) async {
    await tester.pumpWidget(buildOverlay(downloading: true, progress: 0.42));
    await tester.pump();

    final backdrop = tester.widget<ColoredBox>(
      find.byKey(const Key('teleprompter-model-download-backdrop')),
    );
    expect(backdrop.color, const Color(0x85000000));

    final panel = find.byKey(const Key('teleprompter-model-download-panel'));
    final panelCentre = tester.getCenter(panel);
    final screenCentre = tester.getSize(find.byType(Scaffold)).center(Offset.zero);
    expect((panelCentre.dx - screenCentre.dx).abs(), lessThan(2));
    expect((panelCentre.dy - screenCentre.dy).abs(), lessThan(2));

    final progress = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('teleprompter-model-progress')),
    );
    expect(progress.value, 0.42);
    expect(progress.minHeight, 10);
    expect(find.text('42%'), findsOneWidget);
  });

  testWidgets('initial, downloading, failure and dismissal are distinct', (
    tester,
  ) async {
    var downloadRequests = 0;
    await tester.pumpWidget(
      buildOverlay(
        downloading: false,
        onDownload: () => downloadRequests++,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('We need to download some speech models.'),
      findsOneWidget,
    );
    final explanation = tester.widget<Text>(
      find.text('We need to download some speech models.'),
    );
    final context = tester.element(
      find.text('We need to download some speech models.'),
    );
    expect(explanation.style, Theme.of(context).textTheme.titleLarge);
    final buttonLabel = tester.widget<Text>(
      find.text('Download Speech Models'),
    );
    expect(buttonLabel.style?.fontFamily, explanation.style?.fontFamily);
    expect(buttonLabel.style?.fontSize, explanation.style?.fontSize);
    expect(buttonLabel.style?.fontWeight, explanation.style?.fontWeight);
    expect(buttonLabel.style?.color, Theme.of(context).colorScheme.onPrimary);
    expect(find.byIcon(Icons.download), findsOneWidget);
    await tester.tap(find.byIcon(Icons.download));
    expect(downloadRequests, 1);

    await tester.pumpWidget(buildOverlay(downloading: true));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.download), findsNothing);

    await tester.pumpWidget(
      buildOverlay(
        downloading: false,
        errorMessage: 'Network unavailable',
      ),
    );
    await tester.pump();
    expect(find.text('Network unavailable'), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('Underlying teleprompter'))),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const Key('teleprompter-model-download-backdrop')),
      findsNothing,
    );
  });

  testWidgets('download panel fits a narrow screen without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildOverlay(downloading: true, progress: 0.95),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('95%'), findsOneWidget);
    final panelSize = tester.getSize(
      find.byKey(const Key('teleprompter-model-download-panel')),
    );
    expect(panelSize.width, lessThanOrEqualTo(390));
  });
}
