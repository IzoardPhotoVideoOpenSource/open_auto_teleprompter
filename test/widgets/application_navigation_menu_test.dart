import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:auto_teleprompter/widgets/application_navigation_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildMenu({
    bool showApplicationActions = true,
    bool showOverlayAction = false,
    bool overlayActionEnabled = false,
    bool dismissBeforeOverlayAction = false,
    bool showOverlayOpacity = false,
    bool canDismiss = true,
    String errorMessage = '',
    VoidCallback? onDismiss,
    VoidCallback? onLoadScript,
    VoidCallback? onOpenSettings,
    VoidCallback? onStartOverlay,
    VoidCallback? onSavePreferences,
    ValueChanged<TeleprompterDisplayPreferences>? onPreferencesChanged,
  }) {
    var preferences = const TeleprompterDisplayPreferences();
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ApplicationNavigationMenu(
            preferences: preferences,
            menuLabel: AppLocalizations.of(context).applicationMenuTitle,
            displayLabel: 'Display',
            loadScriptLabel: 'Load script',
            overlayLabel: 'Transparent overlay',
            showApplicationActions: showApplicationActions,
            showOverlayAction: showOverlayAction,
            overlayActionEnabled: overlayActionEnabled,
            dismissBeforeOverlayAction: dismissBeforeOverlayAction,
            showOverlayOpacity: showOverlayOpacity,
            canDismiss: canDismiss,
            errorMessage: errorMessage,
            onDismiss: onDismiss ?? () {},
            onLoadScript: onLoadScript ?? () {},
            onOpenSettings: onOpenSettings ?? () {},
            onStartOverlay: onStartOverlay ?? () {},
            onSavePreferences: onSavePreferences ?? () {},
            onPreferencesChanged: (value) {
              setState(() => preferences = value);
              onPreferencesChanged?.call(value);
            },
          ),
        ),
      ),
    );
  }

  testWidgets('main actions dispatch without dismissing the menu', (tester) async {
    var loads = 0;
    var settings = 0;
    var dismissals = 0;
    await tester.pumpWidget(buildMenu(
      onLoadScript: () => loads++,
      onOpenSettings: () => settings++,
      onDismiss: () => dismissals++,
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(find.byIcon(Icons.first_page), findsNothing);
    expect(find.byIcon(Icons.last_page), findsNothing);
    expect(find.byKey(const Key('application-menu-overlay')), findsNothing);
    await tester.tap(find.byKey(const Key('application-menu-load-script')));
    await tester.tap(find.byKey(const Key('application-menu-settings')));
    expect(loads, 1);
    expect(settings, 1);
    expect(dismissals, 0);
  });

  testWidgets('display submenu previews and saves preferences; back stays paused',
      (tester) async {
    var saves = 0;
    var dismissals = 0;
    var preferences = const TeleprompterDisplayPreferences();
    await tester.pumpWidget(buildMenu(
      onSavePreferences: () => saves++,
      onDismiss: () => dismissals++,
      onPreferencesChanged: (value) => preferences = value,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('application-menu-display')));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(2));
    expect(find.byKey(const Key('overlay-background-opacity-slider')), findsNothing);
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    await tester.drag(
      find.byKey(const Key('application-menu-font-size')),
      const Offset(50, 0),
    );
    await tester.pumpAndSettle();
    expect(preferences.fontSize, greaterThan(32));
    expect(saves, 1);
    await tester.tap(find.byKey(const Key('application-menu-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('application-menu-load-script')), findsOneWidget);
    expect(dismissals, 0);
  });

  testWidgets('overlay mode excludes application actions and exposes opacity',
      (tester) async {
    await tester.pumpWidget(buildMenu(
      showApplicationActions: false,
      showOverlayOpacity: true,
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('application-menu-load-script')), findsNothing);
    expect(find.byKey(const Key('application-menu-settings')), findsNothing);
    await tester.tap(find.byKey(const Key('application-menu-display')));
    await tester.pumpAndSettle();
    final opacity = find.byKey(const Key('overlay-background-opacity-slider'));
    expect(opacity, findsOneWidget);
    final slider = tester.widget<Slider>(opacity);
    expect(slider.value, 0.5);
    expect(slider.min, 0);
    expect(slider.max, 1);
    expect(find.text('Overlay background opacity: 50%'), findsOneWidget);
    expect(tester.getTopLeft(opacity).dy,
        lessThan(tester.getTopLeft(find.byType(SwitchListTile).first).dy));
  });

  testWidgets('overlay activation is gated by host readiness', (tester) async {
    var starts = 0;
    await tester.pumpWidget(buildMenu(
      showOverlayAction: true,
      onStartOverlay: () => starts++,
    ));
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('application-menu-overlay'));
    expect(tester.widget<ListTile>(entry).enabled, isFalse);
    await tester.tap(entry);
    expect(starts, 0);
    await tester.pumpWidget(buildMenu(
      showOverlayAction: true,
      overlayActionEnabled: true,
      onStartOverlay: () => starts++,
    ));
    await tester.pumpAndSettle();
    await tester.tap(entry);
    expect(starts, 1);
  });

  testWidgets('overlay activation waits for menu animation', (tester) async {
    var starts = 0;
    var dismissals = 0;
    await tester.pumpWidget(buildMenu(
      showOverlayAction: true,
      overlayActionEnabled: true,
      dismissBeforeOverlayAction: true,
      onStartOverlay: () => starts++,
      onDismiss: () => dismissals++,
    ));
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('application-menu-panel'));
    final start = tester.getTopLeft(panel).dx;
    await tester.tap(find.byKey(const Key('application-menu-overlay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(panel).dx, lessThan(start));
    expect(starts, 0);
    expect(dismissals, 0);
    await tester.pumpAndSettle();
    expect(starts, 1);
    expect(dismissals, 0);
  });

  testWidgets('backdrop slides left before dismissal', (tester) async {
    var dismissals = 0;
    await tester.pumpWidget(buildMenu(onDismiss: () => dismissals++));
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('application-menu-panel'));
    final start = tester.getTopLeft(panel).dx;
    await tester.tapAt(const Offset(780, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(panel).dx, lessThan(start));
    expect(dismissals, 0);
    await tester.pumpAndSettle();
    expect(dismissals, 1);
  });

  testWidgets('root and display use back arrows with distinct navigation', (tester) async {
    var dismissals = 0;
    await tester.pumpWidget(buildMenu(onDismiss: () => dismissals++));
    await tester.pumpAndSettle();
    final back = find.byKey(const Key('application-menu-back'));
    expect(find.text('Menu'), findsOneWidget);
    expect(find.descendant(of: back, matching: find.byIcon(Icons.arrow_back)), findsOneWidget);
    await tester.tap(find.byKey(const Key('application-menu-display')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: back, matching: find.byIcon(Icons.arrow_back)), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Menu'), findsOneWidget);
    expect(dismissals, 0);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(dismissals, 1);
  });

  testWidgets('error messages use normal menu text size and error colour',
      (tester) async {
    const message = 'Microphone access is required.';
    await tester.pumpWidget(buildMenu(errorMessage: message));
    await tester.pumpAndSettle();
    final finder = find.text(message);
    final theme = Theme.of(tester.element(finder));
    final style = tester.widget<Text>(finder).style;
    expect(style?.fontSize, theme.textTheme.bodyLarge?.fontSize);
    expect(style?.color, theme.colorScheme.error);
  });

  testWidgets('host can prevent dismissal', (tester) async {
    var dismissals = 0;
    await tester.pumpWidget(buildMenu(
      canDismiss: false,
      onDismiss: () => dismissals++,
    ));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(780, 400));
    await tester.pumpAndSettle();
    expect(dismissals, 0);
  });
}
