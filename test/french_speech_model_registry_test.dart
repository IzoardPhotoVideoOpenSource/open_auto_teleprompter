import 'package:auto_teleprompter/speech/teleprompter_speech_model_registry.dart';
import 'package:auto_teleprompter/language/teleprompter_script_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('French speech model registry candidate', () {
    test('is pinned and separate from the English model', () {
      final french = TeleprompterSpeechModelRegistry.french;
      final english = TeleprompterSpeechModelRegistry.english;

      expect(french.id, isNot(english.id));
      expect(french.modelType, 'zipformer');
      expect(french.modelingUnit, 'bpe');
      expect(
        french.sourceBaseUrl,
        contains('3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73'),
      );
      expect(french.bpeVocabularyAsset, endsWith('/bpe.vocab'));
      expect(french.files, hasLength(4));
      expect(french.expectedDownloadBytes, 129012566);
      expect(
        french.files.every(
          (file) =>
              file.expectedSha256.length == 64 &&
              file.expectedSize > 0 &&
              french.fileUri(file.name).scheme == 'https',
        ),
        isTrue,
      );
    });

    test('French is active and English retains its shared model', () {
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('fr-FR'),
        same(TeleprompterSpeechModelRegistry.french),
      );
      expect(
        TeleprompterScriptLanguages.findByLanguageTag('fr-FR'),
        same(TeleprompterScriptLanguages.frenchFrance),
      );
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('en-GB'),
        same(TeleprompterSpeechModelRegistry.englishForEvaluation),
      );
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('en-US'),
        same(TeleprompterSpeechModelRegistry.englishForEvaluation),
      );
    });

    test('French variant uses a full-precision decoder filename', () {
      final french = TeleprompterSpeechModelRegistry.french;
      expect(french.encoderFileName, endsWith('.int8.onnx'));
      expect(french.decoderFileName, endsWith('-model.onnx'));
      expect(french.joinerFileName, endsWith('.int8.onnx'));
      expect(french.tokensFileName, 'tokens.txt');
      expect(
        french.files.last.expectedSha256,
        '37fb3f2a7bcb85e5fff3f1f66be04e6fbb05077a22f56d177fe85704e945fb31',
      );
    });
  });
}
