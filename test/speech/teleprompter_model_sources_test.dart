import 'package:auto_teleprompter/speech/teleprompter_model_sources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TeleprompterModelSources', () {
    test('approved model locations are fixed to HTTPS sources', () {
      expect(
        TeleprompterModelSources.asrBaseUrl,
        'https://huggingface.co/csukuangfj/'
        'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
        'resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/',
      );
      expect(
        TeleprompterModelSources.vadUrl,
        'https://github.com/k2-fsa/sherpa-onnx/releases/'
        'download/asr-models/silero_vad.onnx',
      );
    });

    test('approved speech-model file URL is derived from a fixed source', () {
      expect(
        TeleprompterModelSources.asrFileUri('tokens.txt').toString(),
        '${TeleprompterModelSources.asrBaseUrl}tokens.txt',
      );
      expect(TeleprompterModelSources.vadUri.scheme, 'https');
    });

    test('rejects malformed model filenames', () {
      expect(
        () => TeleprompterModelSources.asrFileUri('../escape'),
        throwsArgumentError,
      );
    });
  });
}
