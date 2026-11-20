/// Fixed download location for the language-independent Silero VAD model.
///
/// Language-specific ASR source URLs are in the approved speech-model registry.
abstract final class TeleprompterModelSources {
  static const String vadUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/'
      'download/asr-models/silero_vad.onnx';

  static Uri get vadUri => Uri.parse(vadUrl);
}
