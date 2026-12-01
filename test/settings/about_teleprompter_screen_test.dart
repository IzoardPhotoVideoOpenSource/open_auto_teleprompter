import 'package:open_auto_teleprompter/l10n/app_localizations.dart';
import 'package:open_auto_teleprompter/settings/about_teleprompter_screen.dart';
import 'package:open_auto_teleprompter/settings/application_settings.dart';
import 'package:open_auto_teleprompter/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Widget buildSettings({Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(
        applicationLocalePreference: ApplicationLocalePreference.systemDefault,
        onApplicationLocalePreferenceChanged: (_) {},
      ),
    );
  }

  testWidgets('Standalone Material localizations work in English and French', (
    tester,
  ) async {
    await tester.pumpWidget(buildSettings());
    await tester.pumpAndSettle();

    var context = tester.element(find.byType(SettingsScreen));
    final englishBackTooltip = MaterialLocalizations.of(context)
        .backButtonTooltip;

    await tester.pumpWidget(buildSettings(locale: const Locale('fr')));
    await tester.pumpAndSettle();

    context = tester.element(find.byType(SettingsScreen));
    expect(Localizations.localeOf(context).languageCode, 'fr');
    expect(
      MaterialLocalizations.of(context).backButtonTooltip,
      isNot(equals(englishBackTooltip)),
    );
    expect(
      find.text(AppLocalizations.of(context).settingsTitle),
      findsOneWidget,
    );
  });

  testWidgets('Settings About opens project information and Flutter licences', (
    tester,
  ) async {
    await tester.pumpWidget(buildSettings());
    await tester.pumpAndSettle();

    // The last Settings tile may already exist in the widget tree while
    // its centre is below the test viewport. Scroll it on-screen first.
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();

    expect(find.byType(AboutTeleprompterScreen), findsOneWidget);
    expect(find.text('Copyright (C) 2026 Rhys Lewis'), findsOneWidget);
    expect(find.textContaining('GPL-3.0-or-later'), findsOneWidget);

    await tester.tap(find.byKey(const Key('about-open-source-licences')));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('Supplementary notices are available as an offline asset', (
    tester,
  ) async {
    await tester.pumpWidget(buildSettings());
    await tester.pumpAndSettle();

    // The last Settings tile may already exist in the widget tree while
    // its centre is below the test viewport. Scroll it on-screen first.
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('about-third-party-acknowledgements')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SupplementaryNoticesScreen), findsOneWidget);
    expect(
      find.textContaining('Copyright (c) 2020-present Silero Team'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Copyright (c) Microsoft Corporation'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('about-onnx-runtime-notices')));
    await tester.pumpAndSettle();

    expect(find.byType(OnnxRuntimeNoticesScreen), findsOneWidget);
    expect(
      find.textContaining('THIRD PARTY SOFTWARE NOTICES AND INFORMATION'),
      findsOneWidget,
    );
  });

  testWidgets('About navigation is translated in French', (tester) async {
    await tester.pumpWidget(buildSettings(locale: const Locale('fr')));
    await tester.pumpAndSettle();

    // The last Settings tile may already exist in the widget tree while
    // its centre is below the test viewport. Scroll it on-screen first.
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();

    expect(find.text('À propos du téléprompteur automatique'), findsOneWidget);
    expect(find.text('Licences open source'), findsOneWidget);
    expect(find.text('Remerciements aux projets tiers'), findsOneWidget);
  });
}
