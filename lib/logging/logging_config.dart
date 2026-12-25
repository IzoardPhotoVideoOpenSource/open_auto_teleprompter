import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// ============================================================================
// LoggingConfig
// ============================================================================
//
// Purpose:
//   Provides shared logging configuration for the application.
//
//   Individual classes own their own Logger instances. All log records are
//   handled by a single root listener, preserving one ordered output stream
//   while allowing each subsystem to have its own named logger.
//
// ============================================================================
class LoggingConfig {
  static bool _initialized = false;

  // ==========================================================================
  // initialize
  // ==========================================================================
  //
  // Purpose:
  //   Configures the application logging system and installs the single
  //   listener used to write log records to the console.
  //
  // ==========================================================================
  static void initialize() {
    if (_initialized) {
      return;
    }

    hierarchicalLoggingEnabled = true;
    // Release builds must not emit application diagnostics: messages can
    // contain recognised speech, script vocabulary, paths and exceptions.
    Logger.root.level = kReleaseMode ? Level.OFF : Level.ALL;
    if (!kReleaseMode) {
      Logger.root.onRecord.listen(_writeLogRecord);
    }

    _initialized = true;
  }

  // ==========================================================================
  // createLogger
  // ==========================================================================
  //
  // Purpose:
  //   Creates a named Logger for one application component.
  //
  // ==========================================================================
  static Logger createLogger(String componentName, {Level level = Level.FINE}) {
    if (!_initialized) {
      initialize();
    }

    return Logger(componentName)..level = kReleaseMode ? Level.OFF : level;
  }

  // ==========================================================================
  // _writeLogRecord
  // ==========================================================================
  //
  // Purpose:
  //   Writes one application log record to the console.
  //
  // ==========================================================================
  static void _writeLogRecord(LogRecord record) {
    final buffer = StringBuffer()
      ..write(record.time.toIso8601String())
      ..write(' ')
      ..write(record.level.name)
      ..write(' ')
      ..write(record.loggerName)
      ..write(': ')
      ..write(record.message);

    if (record.error != null) {
      buffer
        ..write('\nError: ')
        ..write(record.error);
    }

    if (record.stackTrace != null) {
      buffer
        ..write('\n')
        ..write(record.stackTrace);
    }

    debugPrint(buffer.toString());
  }
}
