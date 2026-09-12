import 'package:flutter/material.dart';

import '../home/home_screen.dart';
import '../l10n/app_localizations.dart';

// ============================================================================
// AutoTeleprompterApp
// ============================================================================
//
// Purpose:
//   Defines the root Flutter application.
//
//   Application-interface localisation is deliberately independent from
//   teleprompter-script language selection. The application's locale follows
//   the operating system for now.
//
// ============================================================================
class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
