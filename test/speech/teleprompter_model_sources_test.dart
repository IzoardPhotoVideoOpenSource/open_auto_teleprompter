import 'package:auto_teleprompter/speech/teleprompter_model_sources.dart';
import 'package:auto_teleprompter/speech/teleprompter_speech_model_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Approved speech models', () {
    test('both English tags share one verified model identity', () {
      final british = TeleprompterSpeechModelRegistry.forLanguageTag('en-GB');
      final american = TeleprompterSpeechModelRegistry.forLanguageTag('en-US');
      expect(british, same(american));
      expect(
        british,
        same(TeleprompterSpeechModelRegistry.english),
      );
      expect(british!.id, TeleprompterSpeechModelRegistry.english.id);
      expect(british!.modelType, 'zipformer');
      expect(TeleprompterSpeechModelRegistry.forLanguageTag('de-DE'), isNull);
    });

    test('French tag selects the pinned French model', () {
      expect(
        TeleprompterSpeechModelRegistry.forLanguageTag('fr-FR'),
        same(TeleprompterSpeechModelRegistry.french),
      );
    });

    test('English model manifest contains precisely the approved files', () {
      final model = TeleprompterSpeechModelRegistry.english;
      expect(
        model.sourceBaseUrl,
        'https://huggingface.co/csukuangfj/'
        'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
        'resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/',
      );
      expect(model.files.map((file) => file.name), [
        model.encoderFileName,
        model.decoderFileName,
        model.joinerFileName,
        model.tokensFileName,
      ]);
      expect(model.expectedDownloadBytes, 43649301);
    });

    test('only the approved filenames can resolve under the model URL', () {
      final model = TeleprompterSpeechModelRegistry.english;
      expect(
        model.fileUri('tokens.txt').toString(),
        '${model.sourceBaseUrl}tokens.txt',
      );
      expect(() => model.fileUri('../escape'), throwsArgumentError);
      expect(() => model.fileUri('another.onnx'), throwsArgumentError);
    });

    test('shared VAD has an independent fixed HTTPS source', () {
      expect(
        TeleprompterModelSources.vadUrl,
        'https://github.com/k2-fsa/sherpa-onnx/releases/'
        'download/asr-models/silero_vad.onnx',
      );
      expect(TeleprompterModelSources.vadUri.scheme, 'https');
    });
  });
}
