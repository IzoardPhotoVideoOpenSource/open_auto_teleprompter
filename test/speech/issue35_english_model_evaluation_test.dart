import 'package:flutter_test/flutter_test.dart';
import 'package:auto_teleprompter/speech/teleprompter_speech_model_registry.dart';

void main() {
  group('Issue #35 English model evaluation', () {
    test('English selection is confined to pinned evaluation models', () {
      expect(
        [
          TeleprompterSpeechModelRegistry.english,
          TeleprompterSpeechModelRegistry.englishJune21,
          TeleprompterSpeechModelRegistry.englishJune26,
        ],
        contains(TeleprompterSpeechModelRegistry.englishForEvaluation),
      );
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('en-GB'),
        same(TeleprompterSpeechModelRegistry.englishForEvaluation),
      );
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('en-US'),
        same(TeleprompterSpeechModelRegistry.englishForEvaluation),
      );
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('fr-FR'),
        same(TeleprompterSpeechModelRegistry.french),
      );
    });

    test('candidate files are uniquely pinned and isolated by model ID', () {
      final models = [
        TeleprompterSpeechModelRegistry.english,
        TeleprompterSpeechModelRegistry.englishJune21,
        TeleprompterSpeechModelRegistry.englishJune26,
      ];
      expect(models.map((model) => model.id).toSet().length, 3);
      for (final model in models) {
        expect(model.sourceBaseUrl, contains('/resolve/'));
        expect(
          RegExp(r'/resolve/[a-f0-9]{40}/$').hasMatch(model.sourceBaseUrl),
          isTrue,
        );
        expect(
          model.modelType,
          model == TeleprompterSpeechModelRegistry.englishJune26
              ? 'zipformer2'
              : 'zipformer',
        );
        expect(model.modelingUnit, 'bpe');
        expect(model.files.length, 4);
        for (final file in model.files) {
          expect(file.expectedSize, greaterThan(0));
          if (model != TeleprompterSpeechModelRegistry.english ||
              file.name != 'tokens.txt') {
            expect(
              RegExp(r'^[a-f0-9]{64}$').hasMatch(file.expectedSha256),
              isTrue,
            );
          }
          expect(model.fileUri(file.name).toString(), endsWith(file.name));
        }
      }
    });

    test('both trial models use verified shared English token vocabulary', () {
      final control = TeleprompterSpeechModelRegistry.english;
      for (final model in [
        TeleprompterSpeechModelRegistry.englishJune21,
        TeleprompterSpeechModelRegistry.englishJune26,
      ]) {
        expect(model.bpeVocabularyAsset, control.bpeVocabularyAsset);
        final tokens = model.files.singleWhere(
          (file) => file.name == 'tokens.txt',
        );
        expect(tokens.expectedSize, 5048);
        expect(
          tokens.expectedSha256,
          '49e3c2646595fd907228b3c6787069658f67b17377c60aeb8619c4551b2316fb',
        );
      }
    });

    test('trial models retain their measured file sizes', () {
      expect(
        TeleprompterSpeechModelRegistry.englishJune21.expectedDownloadBytes,
        188627621,
      );
      expect(
        TeleprompterSpeechModelRegistry.englishJune26.expectedDownloadBytes,
        72654782,
      );
      final june26 = TeleprompterSpeechModelRegistry.englishJune26;
      expect(june26.encoderFileName, contains('chunk-16-left-128'));
      expect(june26.decoderFileName, contains('chunk-16-left-128'));
      expect(june26.joinerFileName, contains('chunk-16-left-128'));
    });
  });
}
