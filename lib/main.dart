import 'package:material_ui/material_ui.dart';

import 'app/auto_teleprompter_app.dart';
import 'logging/logging_config.dart';
import 'settings/application_settings.dart';

// ============================================================================
// main
// ============================================================================
//
// Purpose:
//   Application entry point.
//
//   The persisted application-language preference is loaded before the widget
//   tree is created so an explicit locale override is active from the first
//   rendered frame.
//
// ============================================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LoggingConfig.initialize();

  final applicationSettings = ApplicationSettings();

  ApplicationLocalePreference applicationLocalePreference;

  try {
    applicationLocalePreference = await applicationSettings
        .getApplicationLocalePreference();
  } catch (_) {
    applicationLocalePreference = ApplicationLocalePreference.systemDefault;
  }

  runApp(
    AutoTeleprompterApp(
      initialApplicationLocalePreference: applicationLocalePreference,
    ),
  );
}
