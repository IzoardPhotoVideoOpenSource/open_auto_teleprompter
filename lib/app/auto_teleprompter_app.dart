import 'package:flutter/material.dart';

import '../home/home_screen.dart';

// ============================================================================
// AutoTeleprompterApp
// ============================================================================
//
// Purpose:
//   Defines the root Flutter application.
//
//   HomeScreen owns the application's primary navigation and the current
//   teleprompter-script selection.
//
// ============================================================================
class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Teleprompter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
