import 'package:logger/logger.dart';

// ============================================================================
// LoggingConfig
// ============================================================================
//
// Purpose:
//   Provides shared logging configuration for the application.
//
//   Individual classes own their own Logger instances, but all loggers created
//   here use the same output destination. This preserves a single ordered
//   output stream while allowing each subsystem to have its own logger.
//
//   Application code continues to use the package:logger API directly.
//
// ============================================================================
class LoggingConfig {
  static final LogOutput _output = ConsoleOutput();

  // ==========================================================================
  // createLogger
  // ==========================================================================
  //
  // Purpose:
  //   Creates a Logger for one application component using the shared logging
  //   configuration and output.
  //
  // ==========================================================================
  static Logger createLogger(
    String componentName, {
    Level level = Level.debug,
  }) {
    return Logger(
      level: level,
      filter: DevelopmentFilter(),
      printer: PrefixPrinter(
        SimplePrinter(printTime: true, colors: false),
        trace: componentName,
        debug: componentName,
        info: componentName,
        warning: componentName,
        error: componentName,
        fatal: componentName,
      ),
      output: _output,
    );
  }
}
