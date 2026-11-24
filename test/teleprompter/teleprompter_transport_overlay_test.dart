import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/teleprompter/teleprompter_transport_overlay.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildMenu({
    required VoidCallback onDismiss,
    required VoidCallback onChangeTeleprompterScript,
    required VoidCallback onOpenSettings,
    bool canDismiss = true,
    bool showPipFontSize = false,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TeleprompterTransportOverlay(
          canDismiss: canDismiss,
          statusMessage: '',
          errorMessage: '',
          fontSize: 30,
          pipFontSize: 16,
          showPipFontSize: showPipFontSize,
          onPipFontSizeChanged: (_) {},
          onPipFontSizeChangeEnd: (_) {},
          textWidthFraction: 0.8,
          mirrorText: false,
          showCurrentWordIndicator: false,
          onChangeTeleprompterScript: onChangeTeleprompterScript,
          onOpenSettings: onOpenSettings,
          onDismiss: onDismiss,
          onFontSizeChanged: (_) {},
          onFontSizeChangeEnd: (_) {},
          onTextWidthFractionChanged: (_) {},
          onTextWidthFractionChangeEnd: (_) {},
          onMirrorTextChanged: (_) {},
          onShowCurrentWordIndicatorChanged: (_) {},
        ),
      ),
    );
  }

  testWidgets('display controls lead the menu; no transport or Resume', (
    tester,
  ) async {
    var scriptRequests = 0;
    var settingsRequests = 0;
    var dismissRequests = 0;

    await tester.pumpWidget(
      buildMenu(
        onDismiss: () => dismissRequests++,
        onChangeTeleprompterScript: () => scriptRequests++,
        onOpenSettings: () => settingsRequests++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Slider), findsNWidgets(2));
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(find.byIcon(Icons.first_page), findsNothing);
    expect(find.byIcon(Icons.last_page), findsNothing);

    await tester.ensureVisible(find.byIcon(Icons.folder_open));
    await tester.tap(find.byIcon(Icons.folder_open));
    expect(scriptRequests, 1);
    expect(dismissRequests, 0);

    await tester.ensureVisible(find.byIcon(Icons.settings));
    await tester.tap(find.byIcon(Icons.settings));
    expect(settingsRequests, 1);
    expect(dismissRequests, 0);
  });

  testWidgets('PiP font slider is available only on supported devices', (tester) async {
    await tester.pumpWidget(
      buildMenu(
        showPipFontSize: true,
        onDismiss: () {},
        onChangeTeleprompterScript: () {},
        onOpenSettings: () {},
      ),
    );
    await tester.pumpAndSettle();
    final slider = tester.widget<Slider>(
      find.byKey(const Key('pip-font-size-slider')),
    );
    expect(slider.min, 10);
    expect(slider.max, 36);
    expect(slider.value, 16);
    expect(slider.divisions, 26);
    expect(find.byType(Slider), findsNWidgets(3));
  });

  testWidgets('tapping the dimmed backdrop requests dismissal', (tester) async {
    var dismissRequests = 0;
    await tester.pumpWidget(
      buildMenu(
        onDismiss: () => dismissRequests++,
        onChangeTeleprompterScript: () {},
        onOpenSettings: () {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(780, 400));
    await tester.pumpAndSettle();
    expect(dismissRequests, 1);
  });

  testWidgets('dismissal slides the menu left before completing', (
    tester,
  ) async {
    var dismissRequests = 0;
    await tester.pumpWidget(
      buildMenu(
        onDismiss: () => dismissRequests++,
        onChangeTeleprompterScript: () {},
        onOpenSettings: () {},
      ),
    );
    await tester.pumpAndSettle();

    final menu = find.byKey(const Key('teleprompter-menu-surface'));
    final originalX = tester.getTopLeft(menu).dx;
    await tester.tapAt(const Offset(780, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.getTopLeft(menu).dx, lessThan(originalX));
    expect(dismissRequests, 0);

    await tester.pumpAndSettle();
    expect(dismissRequests, 1);
  });

  testWidgets('dragging a display slider does not dismiss the menu', (
    tester,
  ) async {
    var dismissRequests = 0;
    await tester.pumpWidget(
      buildMenu(
        onDismiss: () => dismissRequests++,
        onChangeTeleprompterScript: () {},
        onOpenSettings: () {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Slider).first, const Offset(25, 0));
    await tester.pump();
    expect(dismissRequests, 0);
  });

  testWidgets('dismissal remains unavailable when recognition is not ready', (
    tester,
  ) async {
    var dismissRequests = 0;
    await tester.pumpWidget(
      buildMenu(
        canDismiss: false,
        onDismiss: () => dismissRequests++,
        onChangeTeleprompterScript: () {},
        onOpenSettings: () {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(780, 400));
    await tester.pumpAndSettle();
    expect(dismissRequests, 0);
  });
}
