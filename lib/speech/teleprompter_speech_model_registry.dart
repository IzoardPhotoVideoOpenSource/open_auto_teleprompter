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

/// A version-pinned speech-recognition model descriptor.\n///\n/// Only models in [TeleprompterSpeechModelRegistry.byLanguageTag] are currently\n/// enabled for application recognition.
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

  // Prepared and pinned French candidate for Issue #24.
  //
  // These SHA-256 values and sizes are from the model publisher's immutable
  // Hugging Face LFS metadata. The ONNX weights have not yet been downloaded
  // and independently checked or validated on the Oppo. Do not activate
  // French in byLanguageTag until the recognition engine switches models.
  static const TeleprompterSpeechModel french =
      TeleprompterSpeechModel(
        id: 'sherpa-onnx-streaming-zipformer-fr-2023-04-14',
        sourceBaseUrl:
            'https://huggingface.co/shaojieli/'
            'sherpa-onnx-streaming-zipformer-fr-2023-04-14/'
            'resolve/3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73/',
        encoderFileName:
            'encoder-epoch-29-avg-9-with-averaged-model.int8.onnx',
        decoderFileName:
            'decoder-epoch-29-avg-9-with-averaged-model.onnx',
        joinerFileName:
            'joiner-epoch-29-avg-9-with-averaged-model.int8.onnx',
        tokensFileName: 'tokens.txt',
        modelType: 'zipformer',
        modelingUnit: 'bpe',
        bpeVocabularyAsset:
            'assets/speech/fr/'
            'sherpa-onnx-streaming-zipformer-fr-2023-04-14/bpe.vocab',
        files: [
          TeleprompterSpeechModelFile(
            name: 'encoder-epoch-29-avg-9-with-averaged-model.int8.onnx',
            expectedSha256:
                '47a94a7fdc8dff63d708be4ea0535747640224467f91e238311f1ddbdd09327e',
            expectedSize: 126655903,
          ),
          TeleprompterSpeechModelFile(
            name: 'decoder-epoch-29-avg-9-with-averaged-model.onnx',
            expectedSha256:
                '3ef2840b684440e26382af87b2174d25732a9f113f1965cd8abba7ffc5d033fb',
            expectedSize: 2092272,
          ),
          TeleprompterSpeechModelFile(
            name: 'joiner-epoch-29-avg-9-with-averaged-model.int8.onnx',
            expectedSha256:
                'fc2f3bb851a15a532c6f2422d53eecd1ca949f12b0897e07a852021c30481711',
            expectedSize: 259572,
          ),
          TeleprompterSpeechModelFile(
            name: 'tokens.txt',
            expectedSha256:
                '37fb3f2a7bcb85e5fff3f1f66be04e6fbb05077a22f56d177fe85704e945fb31',
            expectedSize: 4819,
          ),
        ],
      );

  // Pending association only. Do not use for runtime support checks.
  static const Map<String, TeleprompterSpeechModel> pendingByLanguageTag = {
    'fr-FR': french,
  };

  static const Map<String, TeleprompterSpeechModel> byLanguageTag = {
    'en-GB': english,
    'en-US': english,
  };

  static TeleprompterSpeechModel? forLanguageTag(String languageTag) =>
      byLanguageTag[languageTag];
}
