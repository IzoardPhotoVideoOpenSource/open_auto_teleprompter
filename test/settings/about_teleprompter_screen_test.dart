import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/settings/about_teleprompter_screen.dart';
import 'package:auto_teleprompter/settings/application_settings.dart';
import 'package:auto_teleprompter/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildSettings({Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(
        applicationLocalePreference: ApplicationLocalePreference.systemDefault,
        onApplicationLocalePreferenceChanged: (_) {},
      ),
    );
  }

  testWidgets('Settings About opens project information and Flutter licences', (
    tester,
  ) async {
    await tester.pumpWidget(buildSettings());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('settings-about')));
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

    await tester.ensureVisible(find.byKey(const Key('settings-about')));
    await tester.tap(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('about-third-party-acknowledgements')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SupplementaryNoticesScreen), findsOneWidget);
    expect(find.textContaining('Copyright (c) 2020-present Silero Team'),
        findsOneWidget);
    expect(find.textContaining('Copyright (c) Microsoft Corporation'),
        findsOneWidget);
  });

  testWidgets('About navigation is translated in French', (tester) async {
    await tester.pumpWidget(buildSettings(locale: const Locale('fr')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('settings-about')));
    await tester.tap(find.byKey(const Key('settings-about')));
    await tester.pumpAndSettle();

    expect(find.text('À propos du téléprompteur automatique'), findsOneWidget);
    expect(find.text('Licences open source'), findsOneWidget);
    expect(find.text('Remerciements aux projets tiers'), findsOneWidget);
  });
}
