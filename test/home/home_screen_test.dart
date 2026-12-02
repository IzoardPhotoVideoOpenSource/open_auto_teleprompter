import 'dart:async';

import 'package:open_auto_teleprompter/home/home_screen.dart';
import 'package:open_auto_teleprompter/l10n/app_localizations.dart';
import 'package:open_auto_teleprompter/models/teleprompter_document.dart';
import 'package:open_auto_teleprompter/scripts/script_loader.dart';
import 'package:open_auto_teleprompter/settings/application_settings.dart';
import 'package:open_auto_teleprompter/settings/settings_screen.dart';
import 'package:open_auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:open_auto_teleprompter/teleprompter/teleprompter_session_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _ControlledScriptLoader implements ScriptLoader {
  final result = Completer<TeleprompterDocument?>();
  int calls = 0;

  @override
  Future<TeleprompterDocument?> loadScript() {
    calls++;
    return result.future;
  }
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Widget buildHome(_ControlledScriptLoader loader) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: HomeScreen(
      applicationLocalePreference: ApplicationLocalePreference.systemDefault,
      onApplicationLocalePreferenceChanged: (_) {},
      initialDisplayPreferences: const TeleprompterDisplayPreferences(
        fontSize: 40,
      ),
      scriptLoader: loader,
    ),
  );

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('home-menu-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('settings can open before a script is selected', (tester) async {
    final loader = _ControlledScriptLoader();
    await tester.pumpWidget(buildHome(loader));
    await tester.pumpAndSettle();
    await openMenu(tester);
    expect(find.byKey(const Key('application-menu-overlay')), findsNothing);
    await tester.tap(find.byKey(const Key('application-menu-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(loader.calls, 0);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('application-menu-settings')), findsOneWidget);
    expect(find.byType(TeleprompterSessionView), findsNothing);
  });

  testWidgets('direct chooser cancellation preserves the empty menu', (
    tester,
  ) async {
    final loader = _ControlledScriptLoader();
    await tester.pumpWidget(buildHome(loader));
    await tester.pumpAndSettle();
    await openMenu(tester);
    final entry = find.byKey(const Key('application-menu-load-script'));
    await tester.tap(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    expect(loader.calls, 1);
    loader.result.complete(null);
    await tester.pumpAndSettle();
    expect(entry, findsOneWidget);
    expect(find.byType(TeleprompterSessionView), findsNothing);
  });

  testWidgets('empty script is rejected without creating a session', (
    tester,
  ) async {
    final loader = _ControlledScriptLoader();
    await tester.pumpWidget(buildHome(loader));
    await tester.pumpAndSettle();
    await openMenu(tester);
    await tester.tap(find.byKey(const Key('application-menu-load-script')));
    await tester.pumpAndSettle();
    loader.result.complete(TeleprompterDocument(sourceText: '', lines: []));
    await tester.pumpAndSettle();
    expect(
      find.text('The selected teleprompter script contains no spoken text.'),
      findsWidgets,
    );
    expect(
      find.byKey(const Key('application-menu-load-script')),
      findsOneWidget,
    );
    expect(find.byType(TeleprompterSessionView), findsNothing);
  });

  testWidgets(
    'display preferences can be changed and persisted without a script',
    (tester) async {
      await tester.pumpWidget(buildHome(_ControlledScriptLoader()));
      await tester.pumpAndSettle();
      await openMenu(tester);
      await tester.tap(find.byKey(const Key('application-menu-display')));
      await tester.pumpAndSettle();
      final fontSlider = find.byKey(const Key('application-menu-font-size'));
      expect(tester.widget<Slider>(fontSlider).value, 40);
      await tester.drag(fontSlider, const Offset(60, 0));
      await tester.pumpAndSettle();
      final changed = tester.widget<Slider>(fontSlider).value;
      expect(changed, isNot(40));
      final stored = await TeleprompterDisplaySettings().load();
      expect(stored.fontSize, changed);
      await tester.tapAt(const Offset(780, 400));
      await tester.pumpAndSettle();
      await openMenu(tester);
      await tester.tap(find.byKey(const Key('application-menu-display')));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(fontSlider).value, changed);
    },
  );
}
