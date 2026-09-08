import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

// ============================================================================
// SherpaModelProbe
// ============================================================================
//
// Purpose:
//   Provides a temporary development test that proves:
//
//     • sherpa-onnx native bindings load on the current platform
//     • the selected streaming model files can be accessed
//     • an OnlineRecognizer can be successfully constructed
//     • an OnlineStream can be created
//
//   This class performs no microphone capture and is not the final
//   SpeechEngine implementation.
//
// ============================================================================
class SherpaModelProbe {
  static const String _assetDirectory =
      'assets/models/'
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17';

  // ==========================================================================
  // run
  // ==========================================================================
  //
  // Purpose:
  //   Loads the Sherpa native library and model, creates a streaming
  //   recognizer and stream, then releases them again.
  //
  //   Successful completion proves that the Sherpa runtime/model combination
  //   is viable on the device.
  //
  // ==========================================================================
  static Future<void> run() async {
    sherpa.initBindings();

    final encoder = await _copyAsset(
      '$_assetDirectory/encoder-epoch-99-avg-1.int8.onnx',
    );

    final decoder = await _copyAsset(
      '$_assetDirectory/decoder-epoch-99-avg-1.int8.onnx',
    );

    final joiner = await _copyAsset(
      '$_assetDirectory/joiner-epoch-99-avg-1.int8.onnx',
    );

    final tokens = await _copyAsset('$_assetDirectory/tokens.txt');

    final modelConfig = sherpa.OnlineModelConfig(
      transducer: sherpa.OnlineTransducerModelConfig(
        encoder: encoder,
        decoder: decoder,
        joiner: joiner,
      ),
      tokens: tokens,
      numThreads: 2,
      modelType: 'zipformer',
    );

    final recognizerConfig = sherpa.OnlineRecognizerConfig(
      model: modelConfig,
      decodingMethod: 'greedy_search',
      enableEndpoint: true,
    );

    final recognizer = sherpa.OnlineRecognizer(recognizerConfig);

    final stream = recognizer.createStream();

    // If execution reaches here, both the recognizer and its streaming
    // context have been successfully created.

    stream.free();
    recognizer.free();
  }

  // ==========================================================================
  // _copyAsset
  // ==========================================================================
  //
  // Purpose:
  //   Copies a bundled Flutter asset into application-support storage and
  //   returns a normal filesystem path suitable for sherpa-onnx.
  //
  // ==========================================================================
  static Future<String> _copyAsset(String assetPath) async {
    final directory = await getApplicationSupportDirectory();

    final sherpaDirectory = Directory(
      p.join(directory.path, 'sherpa', 'zipformer-en-20m'),
    );

    await sherpaDirectory.create(recursive: true);

    final destination = File(
      p.join(sherpaDirectory.path, p.basename(assetPath)),
    );

    final data = await rootBundle.load(assetPath);

    if (!await destination.exists() ||
        await destination.length() != data.lengthInBytes) {
      await destination.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }

    return destination.path;
  }
}
