import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/teleprompter/teleprompter_transport_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('paused panel offers operational actions without transport', (
    tester,
  ) async {
    var scriptRequests = 0;
    var settingsRequests = 0;
    var resumeRequests = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Stack(
            children: [
              const ColoredBox(color: Colors.black),
              TeleprompterTransportOverlay(
                canResume: true,
                statusMessage: '',
                errorMessage: '',
                fontSize: 30,
                textWidthFraction: 0.8,
                mirrorText: false,
                showCurrentWordIndicator: false,
                onChangeTeleprompterScript: () => scriptRequests++,
                onOpenSettings: () => settingsRequests++,
                onResume: () => resumeRequests++,
                onFontSizeChanged: (_) {},
                onFontSizeChangeEnd: (_) {},
                onTextWidthFractionChanged: (_) {},
                onTextWidthFractionChangeEnd: (_) {},
                onMirrorTextChanged: (_) {},
                onShowCurrentWordIndicatorChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.first_page), findsNothing);
    expect(find.byIcon(Icons.last_page), findsNothing);
    expect(find.byType(Slider), findsNothing);

    await tester.tap(find.byIcon(Icons.folder_open));
    expect(scriptRequests, 1);
    await tester.tap(find.byIcon(Icons.settings));
    expect(settingsRequests, 1);
    await tester.tap(find.byIcon(Icons.text_fields));
    await tester.pump();
    expect(find.byType(Slider), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.play_arrow));
    expect(resumeRequests, 1);
  });

  testWidgets('Resume is unavailable until speech preparation succeeds', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TeleprompterTransportOverlay(
            canResume: false,
            statusMessage: 'Preparing',
            errorMessage: '',
            fontSize: 30,
            textWidthFraction: 0.8,
            mirrorText: false,
            showCurrentWordIndicator: false,
            onChangeTeleprompterScript: () {},
            onOpenSettings: () {},
            onResume: () => fail('Resume must be disabled'),
            onFontSizeChanged: (_) {},
            onFontSizeChangeEnd: (_) {},
            onTextWidthFractionChanged: (_) {},
            onTextWidthFractionChangeEnd: (_) {},
            onMirrorTextChanged: (_) {},
            onShowCurrentWordIndicatorChanged: (_) {},
          ),
        ),
      ),
    );

    final resume = tester.widget<FilledButton>(
      find.widgetWithIcon(FilledButton, Icons.play_arrow),
    );
    expect(resume.onPressed, isNull);
  });
}
