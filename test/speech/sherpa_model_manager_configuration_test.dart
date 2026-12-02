import 'package:open_auto_teleprompter/speech/sherpa_model_manager.dart';
import 'package:open_auto_teleprompter/speech/teleprompter_speech_model_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Sherpa model manager configuration', () {
    test(
      'default model preserves the existing English installation identity',
      () {
        final manager = SherpaModelManager();
        expect(manager.model, same(TeleprompterSpeechModelRegistry.english));
        expect(
          SherpaModelManager.modelId,
          'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17',
        );
        expect(
          manager.modelDownloadBytes,
          SherpaModelManager.expectedDownloadBytes,
        );
      },
    );

    test('independent instances retain their own model manifests', () {
      const secondModel = TeleprompterSpeechModel(
        id: 'test-separate-model',
        sourceBaseUrl: 'https://example.org/release/',
        encoderFileName: 'another-encoder.onnx',
        decoderFileName: 'another-decoder.onnx',
        joinerFileName: 'another-joiner.onnx',
        tokensFileName: 'another-tokens.txt',
        modelType: 'zipformer',
        modelingUnit: 'bpe',
        bpeVocabularyAsset: 'assets/test/another-bpe.vocab',
        files: [
          TeleprompterSpeechModelFile(
            name: 'another-encoder.onnx',
            expectedSha256: 'sha256-placeholder-for-test',
            expectedSize: 123,
          ),
        ],
      );

      final englishManager = SherpaModelManager();
      final secondManager = SherpaModelManager(model: secondModel);
      expect(englishManager.model.id, isNot(secondManager.model.id));
      expect(secondManager.model, same(secondModel));
      expect(secondManager.modelDownloadBytes, 123);
      expect(
        englishManager.modelDownloadBytes,
        TeleprompterSpeechModelRegistry.english.expectedDownloadBytes,
      );
      expect(
        secondManager.model.fileUri('another-encoder.onnx').toString(),
        'https://example.org/release/another-encoder.onnx',
      );
    });
  });
}
