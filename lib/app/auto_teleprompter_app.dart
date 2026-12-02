import 'package:material_ui/material_ui.dart';

import '../home/home_screen.dart';
import '../l10n/app_localizations.dart';
import '../permissions/application_permissions.dart';
import '../permissions/permission_setup_screen.dart';
import '../settings/application_settings.dart';
import '../settings/teleprompter_display_settings.dart';

// ============================================================================
// AutoTeleprompterApp
// ============================================================================
//
// Purpose:
//   Defines the root Flutter application.
//
//   Application-interface localisation is deliberately independent from
//   teleprompter-script language selection.
//
//   The root application owns the active UI locale because changing that
//   locale must rebuild MaterialApp and therefore update the entire interface.
//
// ============================================================================
class AutoTeleprompterApp extends StatefulWidget {
  final ApplicationLocalePreference initialApplicationLocalePreference;

  final TeleprompterDisplayPreferences initialDisplayPreferences;

  const AutoTeleprompterApp({
    super.key,
    this.initialDisplayPreferences = const TeleprompterDisplayPreferences(),
    this.initialApplicationLocalePreference =
        ApplicationLocalePreference.systemDefault,
  });

  @override
  State<AutoTeleprompterApp> createState() => _AutoTeleprompterAppState();
}

// ============================================================================
// _AutoTeleprompterAppState
// ============================================================================
//
// Purpose:
//   Owns the current application-interface locale preference.
//
// ============================================================================
class _AutoTeleprompterAppState extends State<AutoTeleprompterApp> {
  late ApplicationLocalePreference _applicationLocalePreference;

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Applies the preference loaded before runApp().
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _applicationLocalePreference = widget.initialApplicationLocalePreference;
  }

  // ==========================================================================
  // _handleApplicationLocalePreferenceChanged
  // ==========================================================================
  //
  // Purpose:
  //   Updates the application UI locale immediately after the user changes the
  //   preference in Settings.
  //
  // ==========================================================================
  void _handleApplicationLocalePreferenceChanged(
    ApplicationLocalePreference applicationLocalePreference,
  ) {
    if (applicationLocalePreference == _applicationLocalePreference) {
      return;
    }

    setState(() {
      _applicationLocalePreference = applicationLocalePreference;
    });
  }

  // ==========================================================================
  // _applicationLocale
  // ==========================================================================
  //
  // Purpose:
  //   Converts the persisted application-locale preference into the Locale
  //   expected by MaterialApp.
  //
  //   Returning null delegates locale selection to the operating system.
  //
  // ==========================================================================
  Locale? get _applicationLocale {
    final languageCode = _applicationLocalePreference.languageCode;

    if (languageCode == null) {
      return null;
    }

    return Locale(languageCode);
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the localized root application.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final home = HomeScreen(
      initialDisplayPreferences: widget.initialDisplayPreferences,
      applicationLocalePreference: _applicationLocalePreference,
      onApplicationLocalePreferenceChanged:
          _handleApplicationLocalePreferenceChanged,
    );
    return MaterialApp(
      locale: _applicationLocale,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Flutter 3.50 gen-l10n still generates legacy design delegates.
      // Use the standalone Material/Cupertino/Widgets delegates explicitly.
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: ApplicationPermissions.appliesOnCurrentPlatform
          ? PermissionReadinessGate(child: home)
          : home,
    );
  }
}
