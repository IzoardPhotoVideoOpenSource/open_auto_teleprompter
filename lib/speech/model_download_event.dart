// ============================================================================
// ModelDownloadResultCode
// ============================================================================
//
// Purpose:
//   Describes the result of a speech-model download operation.
//
//   Every ModelDownloadEvent carries an explicit result code.
//
//   Successful operations use ModelDownloadResultCode.ok.
//   Failures use a specific non-ok value describing the broad cause.
//
//   This avoids using null values to represent success or failure state.
//
// ============================================================================
enum ModelDownloadResultCode {
  ok,
  unsupportedLanguage,
  networkError,
  serverError,
  metadataError,
  integrityError,
  installError,
  internalError,
}

// ============================================================================
// ModelDownloadEventType
// ============================================================================
//
// Purpose:
//   Identifies the kind of model-download event being reported.
//
//   The event type describes where the download operation is in its
//   lifecycle, while ModelDownloadResultCode describes whether that event
//   represents success or failure.
//
// ============================================================================
enum ModelDownloadEventType { started, progress, completed, failed }

// ============================================================================
// ModelDownloadEvent
// ============================================================================
//
// Purpose:
//   Represents an event generated while downloading and installing a speech
//   recognition model.
//
//   Every field is mandatory.
//
//   Named factory constructors are used so that each event type is created
//   with a consistent combination of:
//
//       type
//       resultCode
//       message
//       downloaded
//       total
//
//   No field uses null to represent state.
//
// ============================================================================
class ModelDownloadEvent {
  final ModelDownloadEventType type;

  final ModelDownloadResultCode resultCode;

  final String message;

  final int downloaded;

  final int total;

  // ==========================================================================
  // ModelDownloadEvent._
  // ==========================================================================
  //
  // Purpose:
  //   Private constructor used by the public named factory constructors.
  //
  //   Keeping construction private prevents arbitrary combinations of event
  //   type and result code from being created elsewhere in the application.
  //
  // ==========================================================================
  const ModelDownloadEvent._({
    required this.type,
    required this.resultCode,
    required this.message,
    required this.downloaded,
    required this.total,
  });

  // ==========================================================================
  // ModelDownloadEvent.started
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event indicating that a model download has started.
  //
  //   downloaded is initialized to zero and total contains the complete
  //   expected download size when known.
  //
  // ==========================================================================
  factory ModelDownloadEvent.started({required int total}) {
    return ModelDownloadEvent._(
      type: ModelDownloadEventType.started,
      resultCode: ModelDownloadResultCode.ok,
      message: 'Speech model download started.',
      downloaded: 0,
      total: total,
    );
  }

  // ==========================================================================
  // ModelDownloadEvent.progress
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event reporting progress during a model download.
  //
  //   downloaded contains the cumulative number of bytes received across the
  //   complete model download.
  //
  //   total contains the complete expected download size.
  //
  // ==========================================================================
  factory ModelDownloadEvent.progress({
    required int downloaded,
    required int total,
  }) {
    return ModelDownloadEvent._(
      type: ModelDownloadEventType.progress,
      resultCode: ModelDownloadResultCode.ok,
      message: 'Downloading speech model.',
      downloaded: downloaded,
      total: total,
    );
  }

  // ==========================================================================
  // ModelDownloadEvent.completed
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event indicating that the complete speech model has been
  //   downloaded, verified and installed successfully.
  //
  // ==========================================================================
  factory ModelDownloadEvent.completed({required int total}) {
    return ModelDownloadEvent._(
      type: ModelDownloadEventType.completed,
      resultCode: ModelDownloadResultCode.ok,
      message: 'Speech model downloaded and verified successfully.',
      downloaded: total,
      total: total,
    );
  }

  // ==========================================================================
  // ModelDownloadEvent.failed
  // ==========================================================================
  //
  // Purpose:
  //   Creates an event describing a failed model-download or installation
  //   operation.
  //
  //   resultCode must identify the broad cause of the failure.
  //
  //   downloaded and total preserve the progress state at the point the
  //   failure occurred.
  //
  // ==========================================================================
  factory ModelDownloadEvent.failed({
    required ModelDownloadResultCode resultCode,
    required String message,
    required int downloaded,
    required int total,
  }) {
    return ModelDownloadEvent._(
      type: ModelDownloadEventType.failed,
      resultCode: resultCode,
      message: message,
      downloaded: downloaded,
      total: total,
    );
  }

  // ==========================================================================
  // isSuccessful
  // ==========================================================================
  //
  // Purpose:
  //   Provides a convenient explicit test for whether the event represents a
  //   successful operation state.
  //
  // ==========================================================================
  bool get isSuccessful => resultCode == ModelDownloadResultCode.ok;

  // ==========================================================================
  // hasProgress
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether the event contains a meaningful total byte count from
  //   which download progress can be calculated.
  //
  // ==========================================================================
  bool get hasProgress => total > 0;

  // ==========================================================================
  // progressFraction
  // ==========================================================================
  //
  // Purpose:
  //   Returns model-download progress as a value between 0.0 and 1.0.
  //
  //   If no meaningful total size is available, zero is returned.
  //
  // ==========================================================================
  double get progressFraction {
    if (total <= 0) {
      return 0.0;
    }

    final fraction = downloaded / total;

    if (fraction < 0.0) {
      return 0.0;
    }

    if (fraction > 1.0) {
      return 1.0;
    }

    return fraction;
  }
}
