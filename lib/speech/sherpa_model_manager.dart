import 'dart:io';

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
//   Manages installation of Sherpa speech-recognition model files.
//
//   Models are downloaded on demand and stored in the application's support
//   directory. They are therefore not part of the application binary.
//
//   Downloads are written to temporary ".part" files first. A completed file
//   is moved into place only after its size has been verified.
//
// ============================================================================
class SherpaModelManager {
  static const String modelId =
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17';

  static const String _baseUrl =
      'https://huggingface.co/'
      'csukuangfj/'
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
      'resolve/main';

  static const List<_SherpaDownloadFile> _files = [
    _SherpaDownloadFile(
      name: 'encoder-epoch-99-avg-1.int8.onnx',
      expectedBytes: 42845182,
    ),
    _SherpaDownloadFile(
      name: 'decoder-epoch-99-avg-1.int8.onnx',
      expectedBytes: 539499,
    ),
    _SherpaDownloadFile(
      name: 'joiner-epoch-99-avg-1.int8.onnx',
      expectedBytes: 259572,
    ),
    _SherpaDownloadFile(name: 'tokens.txt', expectedBytes: 5048),
  ];

  // ==========================================================================
  // totalDownloadBytes
  // ==========================================================================
  //
  // Purpose:
  //   Returns the total number of bytes required for the current model.
  //
  // ==========================================================================
  int get totalDownloadBytes {
    return _files.fold(0, (total, file) => total + file.expectedBytes);
  }

  // ==========================================================================
  // isInstalled
  // ==========================================================================
  //
  // Purpose:
  //   Checks whether all files required by the current model are installed
  //   and have the expected sizes.
  //
  // ==========================================================================
  Future<bool> isInstalled() async {
    final directory = await _modelDirectory();

    for (final specification in _files) {
      final file = File(p.join(directory.path, specification.name));

      if (!await _isValidFile(file, specification.expectedBytes)) {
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
  //   Returns the filesystem paths for an installed model.
  //
  //   Throws if the model has not yet been fully installed.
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
  //   Downloads any missing or invalid files for the current model.
  //
  //   Progress is reported cumulatively across the complete model so the UI
  //   can display one continuous progress indicator.
  //
  // ==========================================================================
  Future<void> download({
    void Function(int downloaded, int total)? onProgress,
  }) async {
    final directory = await _modelDirectory();

    await directory.create(recursive: true);

    final client = http.Client();

    var completedBytes = 0;

    try {
      for (final specification in _files) {
        final destination = File(p.join(directory.path, specification.name));

        if (await _isValidFile(destination, specification.expectedBytes)) {
          completedBytes += specification.expectedBytes;

          onProgress?.call(completedBytes, totalDownloadBytes);

          continue;
        }

        if (await destination.exists()) {
          await destination.delete();
        }

        final temporaryFile = File('${destination.path}.part');

        if (await temporaryFile.exists()) {
          await temporaryFile.delete();
        }

        await _downloadFile(
          client: client,
          specification: specification,
          destination: temporaryFile,
          completedBytes: completedBytes,
          onProgress: onProgress,
        );

        final actualBytes = await temporaryFile.length();

        if (actualBytes != specification.expectedBytes) {
          await temporaryFile.delete();

          throw StateError(
            'Downloaded ${specification.name} has '
            '$actualBytes bytes; expected '
            '${specification.expectedBytes}.',
          );
        }

        await temporaryFile.rename(destination.path);

        completedBytes += specification.expectedBytes;

        onProgress?.call(completedBytes, totalDownloadBytes);
      }

      if (!await isInstalled()) {
        throw StateError(
          'Sherpa model installation did not complete successfully.',
        );
      }
    } finally {
      client.close();
    }
  }

  // ==========================================================================
  // _downloadFile
  // ==========================================================================
  //
  // Purpose:
  //   Downloads one model file while reporting cumulative model progress.
  //
  // ==========================================================================
  Future<void> _downloadFile({
    required http.Client client,
    required _SherpaDownloadFile specification,
    required File destination,
    required int completedBytes,
    required void Function(int downloaded, int total)? onProgress,
  }) async {
    final uri = Uri.parse('$_baseUrl/${specification.name}');

    final request = http.Request('GET', uri);

    final response = await client.send(request);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Failed to download ${specification.name}: '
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

        onProgress?.call(completedBytes + fileBytes, totalDownloadBytes);
      }
    } finally {
      await sink.close();
    }
  }

  // ==========================================================================
  // _modelDirectory
  // ==========================================================================
  //
  // Purpose:
  //   Returns the private application-support directory used for the current
  //   speech model.
  //
  // ==========================================================================
  Future<Directory> _modelDirectory() async {
    final supportDirectory = await getApplicationSupportDirectory();

    return Directory(p.join(supportDirectory.path, 'models', modelId));
  }

  // ==========================================================================
  // _isValidFile
  // ==========================================================================
  //
  // Purpose:
  //   Checks that a model file exists and has exactly the expected size.
  //
  // ==========================================================================
  Future<bool> _isValidFile(File file, int expectedBytes) async {
    if (!await file.exists()) {
      return false;
    }

    return await file.length() == expectedBytes;
  }
}

// ============================================================================
// _SherpaDownloadFile
// ============================================================================
//
// Purpose:
//   Describes one downloadable file belonging to a Sherpa model.
//
// ============================================================================
class _SherpaDownloadFile {
  final String name;
  final int expectedBytes;

  const _SherpaDownloadFile({required this.name, required this.expectedBytes});
}
