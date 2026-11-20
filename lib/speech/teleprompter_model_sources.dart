/// Fixed, release-tested download locations for the currently approved models.
///
/// Model sources and identities are application dependencies, not user settings.
/// A change requires a reviewed and tested application release.
abstract final class TeleprompterModelSources {
  static const String asrBaseUrl =
      'https://huggingface.co/csukuangfj/'
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
      'resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/';

  static const String vadUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/'
      'download/asr-models/silero_vad.onnx';

  static Uri asrFileUri(String fileName) {
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(fileName)) {
      throw ArgumentError.value(fileName, 'fileName');
    }
    return Uri.parse(asrBaseUrl).resolve(fileName);
  }

  static Uri get vadUri => Uri.parse(vadUrl);
}
