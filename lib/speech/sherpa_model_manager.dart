import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ============================================================================
// SherpaModelFiles
// ============================================================================
//
// Purpose:
//   Holds the filesystem paths required to construct the selected Sherpa
//   streaming speech-recognition model.
//
//   These paths always refer to a complete installed model that has previously
//   passed download verification.
//
// ============================================================================
class SherpaModelFiles {
  final String encoder;
  final String decoder;
  final String joiner;
  final String tokens;

  const SherpaModelFiles({
    required this.encoder,
    required this.decoder,
    required this.joiner,
    required this.tokens,
  });
}

// ============================================================================
// SherpaModelFailure
// ============================================================================
//
// Purpose:
//   Identifies the broad reason why a speech-model operation failed.
//
//   These model-manager-specific values are converted by SherpaSpeechEngine
//   into the platform-independent ModelDownloadResultCode values exposed to
//   the application.
//
// ============================================================================
enum SherpaModelFailure { network, server, metadata, integrity, install }

// ============================================================================
// SherpaModelException
// ============================================================================
//
// Purpose:
//   Represents a structured failure generated while retrieving, verifying or
//   installing a Sherpa speech model.
//
//   This avoids forcing higher layers to interpret exception text in order to
//   determine the cause of a failure.
//
// ============================================================================
class SherpaModelException implements Exception {
  final SherpaModelFailure failure;

  final String message;

  final String fileName;

  final int statusCode;

  const SherpaModelException({
    required this.failure,
    required this.message,
    this.fileName = '',
    this.statusCode = 0,
  });

  @override
  String toString() => message;
}

// ============================================================================
// SherpaModelManager
// ============================================================================
//
// Purpose:
//   Downloads, verifies, installs and removes the Sherpa speech-recognition
//   model used by Auto Teleprompter.
//
//   Model integrity information is obtained from Hugging Face at download
//   time rather than being compiled into the application.
//
//   Installation is transactional:
//
//       existing model
//            │
//            │ remains untouched
//            ▼
//       download complete new model
//       into model-id.staging
//            │
//            ▼
//       verify ALL files
//            │
//            ▼
//       write .download-verified
//            │
//            ▼
//       rename existing model → .backup
//            │
//            ▼
//       rename .staging → installed model
//            │
//            ▼
//       delete .backup
//
//   A failed download or verification therefore cannot produce an installed
//   model containing a mixture of old and new files.
//
// ============================================================================
class SherpaModelManager {
  static const String modelId =
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17';

  static const String _repository =
      'csukuangfj/'
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17';

  static const String _revision = 'main';

  static const String _verificationMarker = '.download-verified';

  static const String _stagingSuffix = '.staging';

  static const String _backupSuffix = '.backup';

  static const List<_SherpaDownloadFile> _files = [
    _SherpaDownloadFile(
      name: 'encoder-epoch-99-avg-1.int8.onnx',
      requirePublishedSha256: true,
    ),
    _SherpaDownloadFile(
      name: 'decoder-epoch-99-avg-1.int8.onnx',
      requirePublishedSha256: true,
    ),
    _SherpaDownloadFile(
      name: 'joiner-epoch-99-avg-1.int8.onnx',
      requirePublishedSha256: true,
    ),
    _SherpaDownloadFile(name: 'tokens.txt', requirePublishedSha256: false),
  ];

  // ==========================================================================
  // isInstalled
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a complete verified model installation is available.
  //
  //   The verification marker records that all model files passed validation
  //   when the model was installed.
  //
  //   Normal startup therefore requires no network access and does not need
  //   to recalculate hashes for the large model files.
  //
  // ==========================================================================
  Future<bool> isInstalled() async {
    await _recoverInterruptedSwap();

    final directory = await _modelDirectory();

    if (!await _directoryIsVerified(directory)) {
      return false;
    }

    for (final specification in _files) {
      final file = File(p.join(directory.path, specification.name));

      if (!await file.exists()) {
        return false;
      }

      if (await file.length() <= 0) {
        return false;
      }
    }

    return true;
  }

  // ==========================================================================
  // getInstalledFiles
  // ==========================================================================
  //
  // Purpose:
  //   Returns the filesystem paths required to construct the Sherpa
  //   recognizer.
  //
  //   Throws if a complete verified model is not currently installed.
  //
  // ==========================================================================
  Future<SherpaModelFiles> getInstalledFiles() async {
    if (!await isInstalled()) {
      throw StateError('Sherpa speech model is not installed.');
    }

    final directory = await _modelDirectory();

    return SherpaModelFiles(
      encoder: p.join(directory.path, 'encoder-epoch-99-avg-1.int8.onnx'),
      decoder: p.join(directory.path, 'decoder-epoch-99-avg-1.int8.onnx'),
      joiner: p.join(directory.path, 'joiner-epoch-99-avg-1.int8.onnx'),
      tokens: p.join(directory.path, 'tokens.txt'),
    );
  }

  // ==========================================================================
  // download
  // ==========================================================================
  //
  // Purpose:
  //   Downloads and transactionally installs a complete fresh copy of the
  //   current Sherpa model.
  //
  //   Hugging Face metadata is retrieved before each file is downloaded.
  //
  //   Encoder, decoder and joiner must have a published SHA-256 value.
  //   tokens.txt is always size-checked and is also hash-checked if Hugging
  //   Face publishes a SHA-256 value for it.
  //
  //   Nothing in the currently installed model directory is modified until
  //   every staged file has passed verification.
  //
  // ==========================================================================
  Future<void> download({
    void Function(int downloaded, int total)? onProgress,
  }) async {
    await _recoverInterruptedSwap();

    final currentDirectory = await _modelDirectory();

    final stagingDirectory = Directory(
      '${currentDirectory.path}$_stagingSuffix',
    );

    final backupDirectory = Directory('${currentDirectory.path}$_backupSuffix');

    // A staging directory remaining from an earlier failed or interrupted
    // download can never be regarded as an installed model.
    await _deleteDirectoryIfPresent(stagingDirectory);

    await stagingDirectory.create(recursive: true);

    final client = http.Client();

    try {
      // ---------------------------------------------------------------------
      // Retrieve current published metadata for all required files before
      // downloading the model.
      // ---------------------------------------------------------------------

      final metadata = <String, _RemoteFileMetadata>{};

      for (final specification in _files) {
        metadata[specification.name] = await _fetchMetadata(
          client,
          specification,
        );
      }

      final totalBytes = metadata.values.fold<int>(
        0,
        (total, file) => total + file.size,
      );

      var completedBytes = 0;

      onProgress?.call(0, totalBytes);

      // ---------------------------------------------------------------------
      // Download and verify every file in the staging directory.
      // ---------------------------------------------------------------------

      for (final specification in _files) {
        final remoteMetadata = metadata[specification.name]!;

        final stagedFile = File(
          p.join(stagingDirectory.path, specification.name),
        );

        await _downloadFile(
          client: client,
          specification: specification,
          destination: stagedFile,
          completedBytes: completedBytes,
          totalBytes: totalBytes,
          onProgress: onProgress,
        );

        await _validateDownloadedFile(
          file: stagedFile,
          specification: specification,
          metadata: remoteMetadata,
        );

        completedBytes += remoteMetadata.size;

        onProgress?.call(completedBytes, totalBytes);
      }

      // ---------------------------------------------------------------------
      // Every required file has now passed validation.
      //
      // The verification marker belongs to the staged model and moves with
      // the model during installation.
      // ---------------------------------------------------------------------

      final stagingMarker = File(
        p.join(stagingDirectory.path, _verificationMarker),
      );

      try {
        await stagingMarker.writeAsString('verified\n', flush: true);
      } on FileSystemException catch (e) {
        throw SherpaModelException(
          failure: SherpaModelFailure.install,
          message:
              'The verified speech model could not be '
              'prepared for installation: ${e.message}',
        );
      }

      // ---------------------------------------------------------------------
      // Replace the installed model as one complete directory transaction.
      // ---------------------------------------------------------------------

      await _installStagedModel(
        currentDirectory: currentDirectory,
        stagingDirectory: stagingDirectory,
        backupDirectory: backupDirectory,
      );
    } catch (_) {
      // Cleanup failure must never hide the original download, verification
      // or installation failure.
      try {
        await _deleteDirectoryIfPresent(stagingDirectory);
      } catch (_) {
        // Deliberately ignored.
      }

      rethrow;
    } finally {
      client.close();
    }
  }

  // ==========================================================================
  // deleteInstalledModel
  // ==========================================================================
  //
  // Purpose:
  //   Removes all locally stored state associated with the current speech
  //   model.
  //
  //   This supports an explicit user-requested model reset operation.
  //
  //   A normal re-download must NOT call this method first. Re-download uses
  //   the transactional download() operation so that an existing working
  //   model remains available if replacement fails.
  //
  // ==========================================================================
  Future<void> deleteInstalledModel() async {
    final currentDirectory = await _modelDirectory();

    final stagingDirectory = Directory(
      '${currentDirectory.path}$_stagingSuffix',
    );

    final backupDirectory = Directory('${currentDirectory.path}$_backupSuffix');

    await _deleteDirectoryIfPresent(stagingDirectory);

    await _deleteDirectoryIfPresent(backupDirectory);

    await _deleteDirectoryIfPresent(currentDirectory);
  }

  // ==========================================================================
  // _fetchMetadata
  // ==========================================================================
  //
  // Purpose:
  //   Retrieves Hugging Face's currently published metadata for one required
  //   model file.
  //
  //   For Git-LFS-backed model files, lfs.oid contains the published SHA-256
  //   content identifier.
  //
  // ==========================================================================
  Future<_RemoteFileMetadata> _fetchMetadata(
    http.Client client,
    _SherpaDownloadFile specification,
  ) async {
    final uri = Uri.parse(
      'https://huggingface.co/'
      'api/models/'
      '$_repository/'
      'paths-info/'
      '$_revision',
    );

    http.Response response;

    try {
      response = await client.post(
        uri,
        headers: const {'Accept': 'application/json'},
        body: {'paths': specification.name, 'expand': 'false'},
      );
    } on SocketException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Unable to contact the speech-model server: '
            '${e.message}',
        fileName: specification.name,
      );
    } on http.ClientException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Unable to contact the speech-model server: '
            '${e.message}',
        fileName: specification.name,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SherpaModelException(
        failure: SherpaModelFailure.server,
        message:
            'The speech-model server returned HTTP '
            '${response.statusCode} while checking '
            '${specification.name}.',
        fileName: specification.name,
        statusCode: response.statusCode,
      );
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw SherpaModelException(
        failure: SherpaModelFailure.metadata,
        message:
            'The speech-model server returned invalid metadata for '
            '${specification.name}.',
        fileName: specification.name,
      );
    }

    if (decoded is! List || decoded.isEmpty) {
      throw SherpaModelException(
        failure: SherpaModelFailure.metadata,
        message:
            'The speech-model server returned no metadata for '
            '${specification.name}.',
        fileName: specification.name,
      );
    }

    Map<String, dynamic>? entry;

    for (final value in decoded) {
      if (value is Map<String, dynamic> &&
          value['type'] == 'file' &&
          value['path'] == specification.name) {
        entry = value;
        break;
      }
    }

    if (entry == null) {
      throw SherpaModelException(
        failure: SherpaModelFailure.metadata,
        message:
            'The speech-model metadata did not contain '
            '${specification.name}.',
        fileName: specification.name,
      );
    }

    final sizeValue = entry['size'];

    if (sizeValue is! num || sizeValue <= 0) {
      throw SherpaModelException(
        failure: SherpaModelFailure.metadata,
        message:
            'The speech-model server returned an invalid size for '
            '${specification.name}.',
        fileName: specification.name,
      );
    }

    String publishedSha256 = '';

    final lfs = entry['lfs'];

    if (lfs is Map<String, dynamic>) {
      final oid = lfs['oid'];

      if (oid is String && _looksLikeSha256(oid)) {
        publishedSha256 = oid.toLowerCase();
      }
    }

    if (specification.requirePublishedSha256 && publishedSha256.isEmpty) {
      throw SherpaModelException(
        failure: SherpaModelFailure.metadata,
        message:
            'The speech-model server did not publish a SHA-256 '
            'value for ${specification.name}.',
        fileName: specification.name,
      );
    }

    return _RemoteFileMetadata(
      size: sizeValue.toInt(),
      sha256: publishedSha256,
    );
  }

  // ==========================================================================
  // _downloadFile
  // ==========================================================================
  //
  // Purpose:
  //   Downloads one model file directly into the staging directory.
  //
  //   Progress is reported cumulatively across the complete model rather than
  //   separately for each individual file.
  //
  // ==========================================================================
  Future<void> _downloadFile({
    required http.Client client,
    required _SherpaDownloadFile specification,
    required File destination,
    required int completedBytes,
    required int totalBytes,
    required void Function(int downloaded, int total)? onProgress,
  }) async {
    final uri = Uri.parse(
      'https://huggingface.co/'
      '$_repository/'
      'resolve/'
      '$_revision/'
      '${specification.name}',
    );

    final request = http.Request('GET', uri);

    http.StreamedResponse response;

    try {
      response = await client.send(request);
    } on SocketException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Network error while downloading '
            '${specification.name}: ${e.message}',
        fileName: specification.name,
      );
    } on http.ClientException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Network error while downloading '
            '${specification.name}: ${e.message}',
        fileName: specification.name,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SherpaModelException(
        failure: SherpaModelFailure.server,
        message:
            'The speech-model server returned HTTP '
            '${response.statusCode} while downloading '
            '${specification.name}.',
        fileName: specification.name,
        statusCode: response.statusCode,
      );
    }

    IOSink sink;

    try {
      sink = destination.openWrite();
    } on FileSystemException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.install,
        message:
            'Unable to create temporary storage for '
            '${specification.name}: ${e.message}',
        fileName: specification.name,
      );
    }

    var fileBytes = 0;

    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);

        fileBytes += chunk.length;

        onProgress?.call(completedBytes + fileBytes, totalBytes);
      }
    } on SocketException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Network connection failed while downloading '
            '${specification.name}: ${e.message}',
        fileName: specification.name,
      );
    } on http.ClientException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message:
            'Network connection failed while downloading '
            '${specification.name}: ${e.message}',
        fileName: specification.name,
      );
    } finally {
      await sink.close();
    }
  }

  // ==========================================================================
  // _validateDownloadedFile
  // ==========================================================================
  //
  // Purpose:
  //   Validates one newly downloaded staging file before installation.
  //
  //   Every file is checked against the size published by Hugging Face.
  //
  //   If Hugging Face publishes a SHA-256 for the file, the locally computed
  //   SHA-256 must also match.
  //
  // ==========================================================================
  Future<void> _validateDownloadedFile({
    required File file,
    required _SherpaDownloadFile specification,
    required _RemoteFileMetadata metadata,
  }) async {
    final actualSize = await file.length();

    if (actualSize != metadata.size) {
      await file.delete();

      throw SherpaModelException(
        failure: SherpaModelFailure.integrity,
        message: '${specification.name} failed size verification.',
        fileName: specification.name,
      );
    }

    if (metadata.sha256.isEmpty) {
      // No SHA-256 was published for this file.
      //
      // This is permitted only for files such as tokens.txt for which
      // requirePublishedSha256 is false.
      return;
    }

    final actualSha256 = await _sha256(file);

    if (actualSha256 != metadata.sha256) {
      await file.delete();

      throw SherpaModelException(
        failure: SherpaModelFailure.integrity,
        message: '${specification.name} failed SHA-256 verification.',
        fileName: specification.name,
      );
    }
  }

  // ==========================================================================
  // _installStagedModel
  // ==========================================================================
  //
  // Purpose:
  //   Replaces the current installed model with a complete verified staged
  //   model.
  //
  //   The old installation is preserved as a backup until the new model
  //   directory has been successfully moved into place.
  //
  // ==========================================================================
  Future<void> _installStagedModel({
    required Directory currentDirectory,
    required Directory stagingDirectory,
    required Directory backupDirectory,
  }) async {
    try {
      await _deleteDirectoryIfPresent(backupDirectory);

      final hadCurrentModel = await currentDirectory.exists();

      if (hadCurrentModel) {
        await currentDirectory.rename(backupDirectory.path);
      }

      try {
        await stagingDirectory.rename(currentDirectory.path);
      } catch (e) {
        // Installation of the replacement failed. Restore the previous model
        // if one existed.
        if (hadCurrentModel &&
            await backupDirectory.exists() &&
            !await currentDirectory.exists()) {
          await backupDirectory.rename(currentDirectory.path);
        }

        rethrow;
      }

      // The new complete verified model is now installed.
      //
      // Failure to remove the backup does not invalidate the new model.
      try {
        await _deleteDirectoryIfPresent(backupDirectory);
      } catch (_) {
        // A stale backup can be safely cleaned on the next application run.
      }
    } on SherpaModelException {
      rethrow;
    } on FileSystemException catch (e) {
      throw SherpaModelException(
        failure: SherpaModelFailure.install,
        message:
            'The verified speech model could not be installed: '
            '${e.message}',
      );
    }
  }

  // ==========================================================================
  // _recoverInterruptedSwap
  // ==========================================================================
  //
  // Purpose:
  //   Repairs model-directory state after an application or system
  //   interruption during installation.
  //
  //   A verified installed model always takes precedence.
  //
  //   If the normal model directory is absent or unverified but a verified
  //   backup exists, the backup is restored.
  //
  // ==========================================================================
  Future<void> _recoverInterruptedSwap() async {
    final currentDirectory = await _modelDirectory();

    final stagingDirectory = Directory(
      '${currentDirectory.path}$_stagingSuffix',
    );

    final backupDirectory = Directory('${currentDirectory.path}$_backupSuffix');

    // A staging directory is never directly treated as installed after an
    // interrupted operation.
    await _deleteDirectoryIfPresent(stagingDirectory);

    if (!await backupDirectory.exists()) {
      return;
    }

    final currentIsVerified = await _directoryIsVerified(currentDirectory);

    if (currentIsVerified) {
      // The replacement completed successfully and only backup cleanup was
      // interrupted.
      await _deleteDirectoryIfPresent(backupDirectory);

      return;
    }

    final backupIsVerified = await _directoryIsVerified(backupDirectory);

    if (!backupIsVerified) {
      await _deleteDirectoryIfPresent(backupDirectory);

      return;
    }

    // Restore the known-good previous model.
    await _deleteDirectoryIfPresent(currentDirectory);

    await backupDirectory.rename(currentDirectory.path);
  }

  // ==========================================================================
  // _directoryIsVerified
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a model directory contains the verification marker
  //   written only after the complete model passed validation.
  //
  // ==========================================================================
  Future<bool> _directoryIsVerified(Directory directory) async {
    if (!await directory.exists()) {
      return false;
    }

    final marker = File(p.join(directory.path, _verificationMarker));

    return marker.exists();
  }

  // ==========================================================================
  // _deleteDirectoryIfPresent
  // ==========================================================================
  //
  // Purpose:
  //   Removes a directory and all of its contents if it exists.
  //
  // ==========================================================================
  Future<void> _deleteDirectoryIfPresent(Directory directory) async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  // ==========================================================================
  // _sha256
  // ==========================================================================
  //
  // Purpose:
  //   Calculates the SHA-256 digest of a file using streaming I/O.
  //
  //   Streaming avoids loading the large encoder model into memory solely
  //   for integrity verification.
  //
  // ==========================================================================
  Future<String> _sha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;

    return digest.toString().toLowerCase();
  }

  // ==========================================================================
  // _looksLikeSha256
  // ==========================================================================
  //
  // Purpose:
  //   Performs basic validation of a SHA-256 identifier received from the
  //   remote model metadata service.
  //
  // ==========================================================================
  bool _looksLikeSha256(String value) {
    return RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value);
  }

  // ==========================================================================
  // _modelDirectory
  // ==========================================================================
  //
  // Purpose:
  //   Returns the platform-specific application-support directory used for
  //   the installed model.
  //
  // ==========================================================================
  Future<Directory> _modelDirectory() async {
    final supportDirectory = await getApplicationSupportDirectory();

    return Directory(p.join(supportDirectory.path, 'models', modelId));
  }
}

// ============================================================================
// _SherpaDownloadFile
// ============================================================================
//
// Purpose:
//   Describes one file required by the selected Sherpa model.
//
//   requirePublishedSha256 distinguishes the three executable ONNX model
//   components, for which published SHA-256 verification is mandatory, from
//   auxiliary files such as tokens.txt.
//
// ============================================================================
class _SherpaDownloadFile {
  final String name;

  final bool requirePublishedSha256;

  const _SherpaDownloadFile({
    required this.name,
    required this.requirePublishedSha256,
  });
}

// ============================================================================
// _RemoteFileMetadata
// ============================================================================
//
// Purpose:
//   Contains the integrity information published by Hugging Face for one
//   model file.
//
//   An empty sha256 means that Hugging Face did not publish a content SHA-256
//   for that file.
//
// ============================================================================
class _RemoteFileMetadata {
  final int size;

  final String sha256;

  const _RemoteFileMetadata({required this.size, required this.sha256});
}
