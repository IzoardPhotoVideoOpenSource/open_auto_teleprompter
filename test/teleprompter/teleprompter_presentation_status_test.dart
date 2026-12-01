import 'package:open_auto_teleprompter/l10n/app_localizations.dart';
import 'package:open_auto_teleprompter/teleprompter/teleprompter_presentation_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('position is bounded and reflects manual repositioning', () {
    expect(teleprompterPositionPercent(0, 101), 0);
    expect(teleprompterPositionPercent(37, 101), 37);
    expect(teleprompterPositionPercent(100, 101), 100);
    expect(teleprompterPositionPercent(20, 101), 20);
    expect(teleprompterPositionPercent(-1, 101), 0);
    expect(teleprompterPositionPercent(102, 101), 100);
    expect(teleprompterPositionPercent(0, 0), 0);
    expect(teleprompterPositionPercent(0, 1), 0);
  });

  test('status gives error and intentional pauses priority', () {
    TeleprompterRecognitionStatus status({
      bool error = false,
      bool paused = false,
      bool preparing = false,
      bool running = false,
      bool audioUnavailable = false,
    }) => TeleprompterRecognitionStatus.resolve(
      hasError: error,
      paused: paused,
      preparing: preparing,
      running: running,
      audioUnavailable: audioUnavailable,
    );
    expect(
      status(error: true, paused: true),
      TeleprompterRecognitionStatus.error,
    );
    expect(
      status(paused: true, running: true),
      TeleprompterRecognitionStatus.paused,
    );
    expect(status(preparing: true), TeleprompterRecognitionStatus.preparing);
    expect(status(running: true), TeleprompterRecognitionStatus.listening);
    expect(status(), TeleprompterRecognitionStatus.paused);
    expect(
      status(running: true, audioUnavailable: true),
      TeleprompterRecognitionStatus.noAudio,
    );
    expect(
      status(audioUnavailable: true),
      TeleprompterRecognitionStatus.paused,
    );
    expect(
      status(paused: true, running: true, audioUnavailable: true),
      TeleprompterRecognitionStatus.paused,
    );
    expect(
      status(preparing: true, audioUnavailable: true),
      TeleprompterRecognitionStatus.preparing,
    );
    expect(
      status(error: true, running: true, audioUnavailable: true),
      TeleprompterRecognitionStatus.error,
    );
  });

  testWidgets('speech activity changes colour only while listening', (
    tester,
  ) async {
    Widget host(TeleprompterRecognitionStatus status, bool speaking) =>
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TeleprompterPresentationStatus(
              status: status,
              speechDetected: speaking,
              wordIndex: 37,
              wordCount: 101,
            ),
          ),
        );
    await tester.pumpWidget(
      host(TeleprompterRecognitionStatus.listening, false),
    );
    await tester.pumpAndSettle();
    expect(find.text('37%'), findsOneWidget);
    expect(find.text('Listening'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.mic)).color,
      const Color(0xFFB0B0B0),
    );
    await tester.pumpWidget(
      host(TeleprompterRecognitionStatus.listening, true),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Icon>(find.byIcon(Icons.mic)).color,
      const Color(0xFF46BF79),
    );
    await tester.pumpWidget(host(TeleprompterRecognitionStatus.paused, true));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.mic_off)).color,
      const Color(0xFFB0B0B0),
    );
  });

  testWidgets(
    'audio loss overrides stale speech and recovery restores normal status',
    (tester) async {
      Widget host(TeleprompterRecognitionStatus status, bool speaking) =>
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TeleprompterPresentationStatus(
                status: status,
                speechDetected: speaking,
                wordIndex: 37,
                wordCount: 101,
              ),
            ),
          );
      await tester.pumpWidget(
        host(TeleprompterRecognitionStatus.noAudio, true),
      );
      await tester.pumpAndSettle();
      expect(find.text('No audio'), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.mic_off)).color,
        const Color(0xFFE35B5B),
      );
      await tester.pumpWidget(
        host(TeleprompterRecognitionStatus.listening, false),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Icon>(find.byIcon(Icons.mic)).color,
        const Color(0xFFB0B0B0),
      );
      await tester.pumpWidget(
        host(TeleprompterRecognitionStatus.listening, true),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Icon>(find.byIcon(Icons.mic)).color,
        const Color(0xFF46BF79),
      );
    },
  );
}
