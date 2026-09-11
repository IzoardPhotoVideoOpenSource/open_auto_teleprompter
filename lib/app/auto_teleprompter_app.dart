import 'package:flutter/material.dart';

import '../scripts/teleprompter_script_selection_screen.dart';

// ============================================================================
// AutoTeleprompterApp
// ============================================================================
//
// Purpose:
//   Defines the root Flutter application.
//
//   The application currently opens on teleprompter-script selection. The
//   application shell can evolve independently of the script-loading and
//   teleprompter-session implementations now that those responsibilities live
//   in separate widgets.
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
      home: const TeleprompterScriptSelectionScreen(),
    );
  }
}
