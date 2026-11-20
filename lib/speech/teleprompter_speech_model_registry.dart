/// An immutable file required by a release-approved speech model.
class TeleprompterSpeechModelFile {
  final String name;
  final String expectedSha256;
  final int expectedSize;

  const TeleprompterSpeechModelFile({
    required this.name,
    required this.expectedSha256,
    required this.expectedSize,
  });
}

/// A tested speech-recognition model supplied by an application release.
///
/// Language tags do not determine filenames or URLs. Several language tags
/// may resolve to this same identity and share the same installed model.
class TeleprompterSpeechModel {
  final String id;
  final String sourceBaseUrl;
  final String encoderFileName;
  final String decoderFileName;
  final String joinerFileName;
  final String tokensFileName;
  final String modelType;
  final String modelingUnit;
  final String bpeVocabularyAsset;
  final List<TeleprompterSpeechModelFile> files;

  const TeleprompterSpeechModel({
    required this.id,
    required this.sourceBaseUrl,
    required this.encoderFileName,
    required this.decoderFileName,
    required this.joinerFileName,
    required this.tokensFileName,
    required this.modelType,
    required this.modelingUnit,
    required this.bpeVocabularyAsset,
    required this.files,
  });

  int get expectedDownloadBytes => files.fold<int>(
    0,
    (total, file) => total + file.expectedSize,
  );

  Uri fileUri(String fileName) {
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(fileName) ||
        !files.any((file) => file.name == fileName)) {
      throw ArgumentError.value(fileName, 'fileName');
    }
    return Uri.parse(sourceBaseUrl).resolve(fileName);
  }
}

/// Application-approved models and explicit language-to-model mapping.
///
/// Only approved and fully verified models belong here. French recognition
/// remains unsupported until the candidate model's precise files, checksums,
/// vocabulary/hotword behaviour, licences and device performance are verified.
abstract final class TeleprompterSpeechModelRegistry {
  static const TeleprompterSpeechModel english =
      TeleprompterSpeechModel(
        id: 'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17',
        sourceBaseUrl:
            'https://huggingface.co/csukuangfj/'
            'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
            'resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/',
        encoderFileName: 'encoder-epoch-99-avg-1.int8.onnx',
        decoderFileName: 'decoder-epoch-99-avg-1.int8.onnx',
        joinerFileName: 'joiner-epoch-99-avg-1.int8.onnx',
        tokensFileName: 'tokens.txt',
        modelType: 'zipformer',
        modelingUnit: 'bpe',
        bpeVocabularyAsset:
            'assets/speech/en/'
            'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab',
        files: [
          TeleprompterSpeechModelFile(
            name: 'encoder-epoch-99-avg-1.int8.onnx',
            expectedSha256:
                '3810755ce7c3ab26b42a8bcf39d191308fa27fb0f53358823ba46141d03b7eb3',
            expectedSize: 42845182,
          ),
          TeleprompterSpeechModelFile(
            name: 'decoder-epoch-99-avg-1.int8.onnx',
            expectedSha256:
                '21e2a2acd961b3ac72f55be2f10f1a285e1b0b0ba010d7c0b6eab141411b163c',
            expectedSize: 539499,
          ),
          TeleprompterSpeechModelFile(
            name: 'joiner-epoch-99-avg-1.int8.onnx',
            expectedSha256:
                'e085d73b593cf9b0707f370dbd656d58327d3fe36d80d849202ef81df02cb01e',
            expectedSize: 259572,
          ),
          TeleprompterSpeechModelFile(
            name: 'tokens.txt',
            expectedSha256: '',
            expectedSize: 5048,
          ),
        ],
      );

  static const Map<String, TeleprompterSpeechModel> byLanguageTag = {
    'en-GB': english,
    'en-US': english,
  };

  static TeleprompterSpeechModel? forLanguageTag(String languageTag) =>
      byLanguageTag[languageTag];
}
