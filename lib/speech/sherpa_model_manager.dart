import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'teleprompter_model_sources.dart';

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
//   Expected ONNX model digests are pinned in the application. A replacement
//   download server cannot alter trusted checksums.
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

  static const String _verificationMarker = '.download-verified';

  final TeleprompterModelSourceSettings _sourceSettings =
      TeleprompterModelSourceSettings();

  static const String _stagingSuffix = '.staging';

  static const String _backupSuffix = '.backup';

  static const List<_SherpaDownloadFile> _files = [
    _SherpaDownloadFile(
      name: 'encoder-epoch-99-avg-1.int8.onnx',
      expectedSha256:
          '3810755ce7c3ab26b42a8bcf39d191308fa27fb0f53358823ba46141d03b7eb3',
      expectedSize: 42845182,
    ),
    _SherpaDownloadFile(
      name: 'decoder-epoch-99-avg-1.int8.onnx',
      expectedSha256:
          '21e2a2acd961b3ac72f55be2f10f1a285e1b0b0ba010d7c0b6eab141411b163c',
      expectedSize: 539499,
    ),
    _SherpaDownloadFile(
      name: 'joiner-epoch-99-avg-1.int8.onnx',
      expectedSha256:
          'e085d73b593cf9b0707f370dbd656d58327d3fe36d80d849202ef81df02cb01e',
      expectedSize: 259572,
    ),
    _SherpaDownloadFile(
      name: 'tokens.txt',
      expectedSha256: '',
      expectedSize: 5048,
    ),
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
  static int get expectedDownloadBytes =>
      _files.fold<int>(0, (total, file) => total + file.expectedSize);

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
  //   Expected ONNX digests come from the reviewed model revision.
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
    final sources = await _sourceSettings.load();

    try {
      // ---------------------------------------------------------------------
      // Use a fixed integrity manifest, independent of download mirrors.
      // ---------------------------------------------------------------------

      final metadata = <String, _RemoteFileMetadata>{};

      for (final specification in _files) {
        metadata[specification.name] = _expectedMetadata(specification);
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
          sources: sources,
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
  //   Returns the fixed integrity manifest for one required model file.
  //
  //   Alternate download hosts never supply trusted checksums.
  //
  // ==========================================================================
  // Immutable expected digests come from a reviewed upstream model revision;
  // user-configured download mirrors are never trusted as checksum authorities.
  _RemoteFileMetadata _expectedMetadata(_SherpaDownloadFile specification) {
    return _RemoteFileMetadata(
      size: specification.expectedSize,
      sha256: specification.expectedSha256,
    );
  }

  // ==========================================================================
  // _downloadFile
  // ==========================================================================
  //
  // Downloads one model file from the selected HTTPS mirror.
  //
  // ==========================================================================
  Future<void> _downloadFile({
    required http.Client client,
    required TeleprompterModelSources sources,
    required _SherpaDownloadFile specification,
    required File destination,
    required int completedBytes,
    required int totalBytes,
    required void Function(int downloaded, int total)? onProgress,
  }) async {
    final uri = sources.asrFileUri(specification.name);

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
        if (fileBytes > specification.expectedSize) {
          throw SherpaModelException(
            failure: SherpaModelFailure.integrity,
            message: '${specification.name} exceeded its expected size.',
            fileName: specification.name,
          );
        }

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
  //   All files are size-checked, ONNX weights use fixed SHA-256 digests,
  //   and tokens.txt must match the bundled BPE vocabulary exactly.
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

    if (metadata.sha256.isEmpty && specification.name == 'tokens.txt') {
      await _verifyTokensAgainstBundledVocabulary(file);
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
  // Validate all tokens and indices against the vocabulary embedded in
  // the signed application. A mirror cannot change token meanings.
  Future<void> _verifyTokensAgainstBundledVocabulary(File file) async {
    const assetPath =
        'assets/speech/en/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab';
    final vocabulary = await rootBundle.loadString(assetPath);
    final units = vocabulary
        .split('\n')
        .where((line) => line.isNotEmpty)
        .map((line) => line.split('\t').first)
        .toList();
    final tokenLines = await file.readAsLines();
    var valid = tokenLines.length == units.length + 2;
    if (valid) {
      for (var index = 0; index < units.length; index++) {
        if (tokenLines[index] != '${units[index]} $index') {
          valid = false;
          break;
        }
      }
    }
    if (valid) {
      valid =
          tokenLines[units.length] == '#0 ${units.length}' &&
          tokenLines[units.length + 1] == '#1 ${units.length + 1}';
    }
    if (!valid) {
      await file.delete();
      throw const SherpaModelException(
        failure: SherpaModelFailure.integrity,
        message:
            'Speech model tokens.txt does not match the bundled vocabulary.',
        fileName: 'tokens.txt',
      );
    }
  }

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

  final String expectedSha256;

  final int expectedSize;

  const _SherpaDownloadFile({
    required this.name,
    required this.expectedSha256,
    required this.expectedSize,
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
