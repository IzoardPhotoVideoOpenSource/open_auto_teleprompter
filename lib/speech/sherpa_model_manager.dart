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
//   Holds the filesystem paths required to construct the currently selected
//   Sherpa streaming speech-recognition model.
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
// SherpaModelManager
// ============================================================================
//
// Purpose:
//   Downloads, verifies, stores and removes the Sherpa speech-recognition
//   model used by Auto Teleprompter.
//
//   File sizes and published SHA-256 values are obtained from Hugging Face at
//   download time rather than being compiled into the application.
//
//   SHA-256 verification is mandatory for the encoder, decoder and joiner
//   model files.
//
//   tokens.txt is always size-checked. If Hugging Face publishes a SHA-256
//   value for it, that value is also verified.
//
//   A verification marker is created only after every required file has been
//   successfully downloaded and validated. This allows normal application
//   startup to remain completely offline.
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
  //   Determines whether a previously verified model installation is
  //   available.
  //
  //   No network access or hashing is performed during this check. The
  //   verification marker proves that the model passed validation when it was
  //   installed.
  //
  // ==========================================================================
  Future<bool> isInstalled() async {
    final directory = await _modelDirectory();

    final marker = File(p.join(directory.path, _verificationMarker));

    if (!await marker.exists()) {
      return false;
    }

    for (final specification in _files) {
      final file = File(p.join(directory.path, specification.name));

      if (!await file.exists()) {
        return false;
      }

      if (await file.length() == 0) {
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
  //   Returns the filesystem paths required by Sherpa to construct the
  //   recognizer.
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
  //   Downloads a complete fresh copy of the current Sherpa model.
  //
  //   Before downloading, metadata for every required file is retrieved from
  //   Hugging Face.
  //
  //   The encoder, decoder and joiner must have a published SHA-256 value.
  //   Each downloaded file is written to temporary storage, validated, and
  //   only then moved into the installed model.
  //
  // ==========================================================================
  Future<void> download({
    void Function(int downloaded, int total)? onProgress,
  }) async {
    final directory = await _modelDirectory();

    await directory.create(recursive: true);

    final marker = File(p.join(directory.path, _verificationMarker));

    if (await marker.exists()) {
      await marker.delete();
    }

    final client = http.Client();

    try {
      // Fetch the current published metadata before downloading anything.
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

      for (final specification in _files) {
        final remoteMetadata = metadata[specification.name]!;

        final destination = File(p.join(directory.path, specification.name));

        final temporaryFile = File('${destination.path}.part');

        if (await temporaryFile.exists()) {
          await temporaryFile.delete();
        }

        await _downloadFile(
          client: client,
          specification: specification,
          metadata: remoteMetadata,
          destination: temporaryFile,
          completedBytes: completedBytes,
          totalBytes: totalBytes,
          onProgress: onProgress,
        );

        await _validateDownloadedFile(
          file: temporaryFile,
          specification: specification,
          metadata: remoteMetadata,
        );

        if (await destination.exists()) {
          await destination.delete();
        }

        await temporaryFile.rename(destination.path);

        completedBytes += remoteMetadata.size;

        onProgress?.call(completedBytes, totalBytes);
      }

      // The marker is written last. Its presence therefore means every model
      // file completed the required validation.
      await marker.writeAsString('verified\n', flush: true);
    } finally {
      client.close();
    }
  }

  // ==========================================================================
  // deleteInstalledModel
  // ==========================================================================
  //
  // Purpose:
  //   Removes the complete locally cached speech model.
  //
  //   This provides the model-management operation required for an explicit
  //   "Re-download speech model" action in the user interface.
  //
  // ==========================================================================
  Future<void> deleteInstalledModel() async {
    final directory = await _modelDirectory();

    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  // ==========================================================================
  // _fetchMetadata
  // ==========================================================================
  //
  // Purpose:
  //   Retrieves Hugging Face's current published metadata for one model file.
  //
  //   For LFS-backed files the "lfs.oid" value is the published SHA-256 of
  //   the actual file contents.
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

    final response = await client.post(
      uri,
      headers: const {'Accept': 'application/json'},
      body: {'paths': specification.name, 'expand': 'false'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Unable to retrieve metadata for '
        '${specification.name}: '
        'HTTP ${response.statusCode}',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List || decoded.isEmpty) {
      throw StateError(
        'Hugging Face returned no metadata for '
        '${specification.name}.',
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
      throw StateError(
        'Hugging Face metadata did not contain '
        '${specification.name}.',
      );
    }

    final sizeValue = entry['size'];

    if (sizeValue is! num || sizeValue <= 0) {
      throw StateError(
        'Hugging Face returned an invalid size for '
        '${specification.name}.',
      );
    }

    String? publishedSha256;

    final lfs = entry['lfs'];

    if (lfs is Map<String, dynamic>) {
      final oid = lfs['oid'];

      if (oid is String && _looksLikeSha256(oid)) {
        publishedSha256 = oid.toLowerCase();
      }
    }

    if (specification.requirePublishedSha256 && publishedSha256 == null) {
      throw StateError(
        'Hugging Face did not publish a SHA-256 value for '
        '${specification.name}.',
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
  //   Downloads one model file into temporary storage and reports cumulative
  //   progress across the complete model.
  //
  // ==========================================================================
  Future<void> _downloadFile({
    required http.Client client,
    required _SherpaDownloadFile specification,
    required _RemoteFileMetadata metadata,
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

    final response = await client.send(request);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Failed to download '
        '${specification.name}: '
        'HTTP ${response.statusCode}',
        uri: uri,
      );
    }

    final sink = destination.openWrite();

    var fileBytes = 0;

    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);

        fileBytes += chunk.length;

        onProgress?.call(completedBytes + fileBytes, totalBytes);
      }
    } finally {
      await sink.close();
    }
  }

  // ==========================================================================
  // _validateDownloadedFile
  // ==========================================================================
  //
  // Purpose:
  //   Validates a newly downloaded model file before it becomes part of the
  //   installed model.
  //
  //   Every file is checked against Hugging Face's published size.
  //
  //   If Hugging Face supplied a SHA-256 value, the local SHA-256 is also
  //   calculated and compared with it.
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

      throw StateError(
        '${specification.name} failed size validation: '
        'downloaded $actualSize bytes, '
        'expected ${metadata.size}.',
      );
    }

    final expectedSha256 = metadata.sha256;

    if (expectedSha256 == null) {
      // No SHA-256 was published for this file.
      // The size check above is therefore the available validation.
      return;
    }

    final actualSha256 = await _sha256(file);

    if (actualSha256 != expectedSha256) {
      await file.delete();

      throw StateError('${specification.name} failed SHA-256 validation.');
    }
  }

  // ==========================================================================
  // _sha256
  // ==========================================================================
  //
  // Purpose:
  //   Calculates the SHA-256 digest of a file using streaming I/O.
  //
  //   Streaming is important because the encoder is tens of megabytes and
  //   should not be loaded into memory merely for integrity verification.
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
  //   Performs basic validation of a SHA-256 value returned by the remote
  //   metadata service before trusting it for comparison.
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
  //   Returns the platform-specific private application-support directory
  //   used for the installed model.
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
//   requirePublishedSha256 distinguishes the ONNX model files, for which
//   cryptographic verification is mandatory, from auxiliary files for which
//   Hugging Face may not publish a SHA-256.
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
//   sha256 is nullable because ordinary Git files such as tokens.txt may not
//   have an independently published SHA-256 value.
//
// ============================================================================
class _RemoteFileMetadata {
  final int size;
  final String? sha256;

  const _RemoteFileMetadata({required this.size, required this.sha256});
}
