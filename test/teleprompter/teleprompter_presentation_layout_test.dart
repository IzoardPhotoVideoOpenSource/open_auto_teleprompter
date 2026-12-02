import 'package:open_auto_teleprompter/teleprompter/teleprompter_session_view.dart';
import 'package:open_auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_auto_teleprompter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'normal activation is absent when unsupported and gated by readiness',
    (tester) async {
      var activations = 0;
      Widget host({required bool supported, required bool enabled}) =>
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TeleprompterOverlayActivationButton(
                supported: supported,
                enabled: enabled,
                onActivate: () => activations++,
              ),
            ),
          );
      final button = find.byKey(const Key('overlay-activate-button'));
      await tester.pumpWidget(host(supported: false, enabled: false));
      expect(button, findsNothing);
      await tester.pumpWidget(host(supported: true, enabled: false));
      expect(tester.widget<IconButton>(button).onPressed, isNull);
      await tester.pumpWidget(host(supported: true, enabled: true));
      expect(find.byTooltip('Start transparent overlay'), findsOneWidget);
      await tester.tap(button);
      expect(activations, 1);
    },
  );

  testWidgets(
    'overlay header actions are distinct and disabled during transitions',
    (tester) async {
      var hides = 0;
      var returns = 0;
      Widget host(bool enabled) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TeleprompterOverlayHeaderActions(
            enabled: enabled,
            onHide: () => hides++,
            onReturn: () => returns++,
          ),
        ),
      );
      await tester.pumpWidget(host(true));
      final hide = find.byKey(const Key('overlay-hide-button'));
      final back = find.byKey(const Key('overlay-return-button'));
      expect(find.byTooltip('Hide teleprompter'), findsOneWidget);
      expect(find.byTooltip('Return to normal presentation'), findsOneWidget);
      await tester.tap(hide);
      expect(hides, 1);
      expect(returns, 0);
      await tester.tap(back);
      expect(hides, 1);
      expect(returns, 1);
      await tester.pumpWidget(host(false));
      expect(tester.widget<IconButton>(hide).onPressed, isNull);
      expect(tester.widget<IconButton>(back).onPressed, isNull);
    },
  );

  testWidgets('both hosts reserve header space and retain viewport state', (
    tester,
  ) async {
    const childKey = ValueKey('viewport-stateful-child');
    Widget host(bool overlay) => MaterialApp(
      home: Scaffold(
        body: TeleprompterPresentationLayout(
          overlay: overlay,
          preferences: const TeleprompterDisplayPreferences(),
          header: const Text('Header'),
          child: StatefulBuilder(
            key: childKey,
            builder: (context, setState) => const SizedBox.expand(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(host(false));
    final header = find.byKey(const Key('presentation-header'));
    final viewport = find.byKey(const Key('presentation-viewport'));
    final normalHeight = tester.getSize(viewport).height;
    final state = tester.state(find.byKey(childKey));
    expect(state, isNotNull);
    expect(tester.getSize(header).height, 48);
    expect(tester.getTopLeft(viewport).dy, tester.getBottomLeft(header).dy);

    await tester.pumpWidget(host(true));
    expect(header, findsOneWidget);
    expect(tester.getSize(header).height, 48);
    expect(tester.getTopLeft(viewport).dy, tester.getBottomLeft(header).dy);
    expect(tester.getSize(viewport).height, normalHeight);
    final headerBackground = tester.widget<ColoredBox>(
      find.byKey(const Key('presentation-header-background')),
    );
    final viewportBackground = tester.widget<ColoredBox>(
      find.byKey(const Key('presentation-viewport-background')),
    );
    expect(headerBackground.color.a, closeTo(0.6, 0.001));
    expect(viewportBackground.color.a, closeTo(0.5, 0.001));
    expect(tester.state(find.byKey(childKey)), same(state));

    await tester.pumpWidget(host(false));
    expect(tester.getSize(viewport).height, normalHeight);
    expect(tester.state(find.byKey(childKey)), same(state));
  });
}
