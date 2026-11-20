import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'teleprompter_speech_model_registry.dart';

// ============================================================================
// SherpaBpeVocab
// ============================================================================
//
// Purpose:
//   Makes the BPE vocabulary bundled as a Flutter asset available to the
//   native sherpa-onnx runtime as a normal filesystem path.
//
//   Flutter assets are not ordinary files. sherpa-onnx expects bpeVocab to be
//   a path it can open directly, so the small bundled vocabulary is copied to
//   the application's support directory before the recognizer is created.
//
// ============================================================================
class SherpaBpeVocab {
  static Future<String> ensureInstalled({
    TeleprompterSpeechModel model = TeleprompterSpeechModelRegistry.english,
  }) async {
    final supportDirectory = await getApplicationSupportDirectory();

    final targetDirectory = Directory(
      path.join(supportDirectory.path, 'speech_resources', model.id),
    );

    await targetDirectory.create(recursive: true);

    final targetFile = File(path.join(targetDirectory.path, 'bpe.vocab'));

    final data = await rootBundle.load(model.bpeVocabularyAsset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // The file is tiny, so rewriting it during recognizer preparation keeps
    // an installed app in sync if the bundled vocabulary changes in an update.
    await targetFile.writeAsBytes(bytes, flush: true);

    return targetFile.path;
  }
}
