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

/// A version-pinned speech-recognition model descriptor.
///
/// Only models in [TeleprompterSpeechModelRegistry.byLanguageTag] are currently
/// enabled for application recognition.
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

  int get expectedDownloadBytes =>
      files.fold<int>(0, (total, file) => total + file.expectedSize);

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
/// Language mappings are explicitly pinned in this release. French recognition
/// is enabled for controlled field testing; licensing and device validation
/// must be completed before a public release.
abstract final class TeleprompterSpeechModelRegistry {
  static const TeleprompterSpeechModel english = TeleprompterSpeechModel(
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

  // Issue #35: individually verified experimental streaming English models.
  //
  // Both candidates have the same ordered 500 SentencePiece tokens as the
  // existing English model (plus #0/#1), so they can use its bundled BPE
  // vocabulary. Model files are installed in separate ID-based directories.
  // These are NOT additional user-selectable providers or release defaults.
  static const TeleprompterSpeechModel englishJune21 = TeleprompterSpeechModel(
    id: 'sherpa-onnx-streaming-zipformer-en-2023-06-21',
    sourceBaseUrl:
        'https://huggingface.co/csukuangfj/'
        'sherpa-onnx-streaming-zipformer-en-2023-06-21/'
        'resolve/9a65b6ea94c311ca770c2bf895b30f456a22d703/',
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
            '32c98281c7bd8b63e3e142d007251b37f120572e8fdea9a4f5a79ce22b10ec4f',
        expectedSize: 187823992,
      ),
      TeleprompterSpeechModelFile(
        name: 'decoder-epoch-99-avg-1.int8.onnx',
        expectedSha256:
            '093e23c90869898f761f60aa3363f96d43b9c6e5c06a57860c3a5b3407ab8320',
        expectedSize: 539246,
      ),
      TeleprompterSpeechModelFile(
        name: 'joiner-epoch-99-avg-1.int8.onnx',
        expectedSha256:
            '831477d390e59a61f1b6a6f763b9903e6c6366ff6034f1ddba613be82637122f',
        expectedSize: 259335,
      ),
      TeleprompterSpeechModelFile(
        name: 'tokens.txt',
        expectedSha256:
            '49e3c2646595fd907228b3c6787069658f67b17377c60aeb8619c4551b2316fb',
        expectedSize: 5048,
      ),
    ],
  );

  static const TeleprompterSpeechModel englishJune26 = TeleprompterSpeechModel(
    id: 'sherpa-onnx-streaming-zipformer-en-2023-06-26',
    sourceBaseUrl:
        'https://huggingface.co/csukuangfj/'
        'sherpa-onnx-streaming-zipformer-en-2023-06-26/'
        'resolve/672fbf1b30579d6585301139bb363f42a0ad4a24/',
    encoderFileName: 'encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
    decoderFileName: 'decoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
    joinerFileName: 'joiner-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
    tokensFileName: 'tokens.txt',
    modelType: 'zipformer2',
    modelingUnit: 'bpe',
    bpeVocabularyAsset:
        'assets/speech/en/'
        'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab',
    files: [
      TeleprompterSpeechModelFile(
        name: 'encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
        expectedSha256:
            '563fde436d16cf7607cf408cd6b30909819d03162652ef389c2450ced3f45ac1',
        expectedSize: 71083163,
      ),
      TeleprompterSpeechModelFile(
        name: 'decoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
        expectedSha256:
            '98da299f471e38bb4e1a8df579b8cc9122d6039576a77e357b3c60f17dd83b02',
        expectedSize: 1307236,
      ),
      TeleprompterSpeechModelFile(
        name: 'joiner-epoch-99-avg-1-chunk-16-left-128.int8.onnx',
        expectedSha256:
            'd944208d660d67c8d72cd2acaeac971fa5ceb8c80e76c1968148846fedd6e297',
        expectedSize: 259335,
      ),
      TeleprompterSpeechModelFile(
        name: 'tokens.txt',
        expectedSha256:
            '49e3c2646595fd907228b3c6787069658f67b17377c60aeb8619c4551b2316fb',
        expectedSize: 5048,
      ),
    ],
  );

  // Change this ONE line on the issue branch for a controlled device trial:
  // english (control), englishJune26 (71 MB encoder), englishJune21 (188 MB).
  // Restore english before release unless Issue #35 selects a replacement.
  static const TeleprompterSpeechModel englishForEvaluation = englishJune26;

  // Prepared and pinned French candidate for Issue #24.
  //
  // These SHA-256 values and sizes are from the model publisher's immutable
  // Hugging Face LFS metadata. Runtime downloads verify each file before
  // installation. Device and licensing validation remain release blockers.
  static const TeleprompterSpeechModel french = TeleprompterSpeechModel(
    id: 'sherpa-onnx-streaming-zipformer-fr-2023-04-14',
    sourceBaseUrl:
        'https://huggingface.co/shaojieli/'
        'sherpa-onnx-streaming-zipformer-fr-2023-04-14/'
        'resolve/3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73/',
    encoderFileName: 'encoder-epoch-29-avg-9-with-averaged-model.int8.onnx',
    decoderFileName: 'decoder-epoch-29-avg-9-with-averaged-model.onnx',
    joinerFileName: 'joiner-epoch-29-avg-9-with-averaged-model.int8.onnx',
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

  static const Map<String, TeleprompterSpeechModel> byLanguageTag = {
    'en-GB': englishForEvaluation,
    'en-US': englishForEvaluation,
    'fr-FR': french,
  };

  static TeleprompterSpeechModel? forLanguageTag(String languageTag) =>
      byLanguageTag[languageTag];
}
