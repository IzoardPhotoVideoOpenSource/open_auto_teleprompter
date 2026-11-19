import 'package:shared_preferences/shared_preferences.dart';

/// Network locations are configurable, but the expected model identities and
/// SHA-256 digests remain fixed in the downloader.
class TeleprompterModelSources {
  static const String defaultAsrBaseUrl =
      'https://huggingface.co/csukuangfj/'
      'sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/'
      'resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/';
  static const String defaultVadUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/'
      'download/asr-models/silero_vad.onnx';

  final String asrBaseUrl;
  final String vadUrl;

  const TeleprompterModelSources({
    this.asrBaseUrl = defaultAsrBaseUrl,
    this.vadUrl = defaultVadUrl,
  });

  static String validatedAsrBaseUrl(String value) {
    final normalized = value.trim();
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !normalized.endsWith('/')) {
      throw const FormatException(
        'Use an HTTPS model directory URL ending in /, with no query or fragment.',
      );
    }
    return normalized;
  }

  static String validatedVadUrl(String value) {
    final normalized = value.trim();
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment ||
        !uri.path.endsWith('/silero_vad.onnx')) {
      throw const FormatException(
        'Use an HTTPS URL ending in /silero_vad.onnx.',
      );
    }
    return normalized;
  }

  TeleprompterModelSources validated() => TeleprompterModelSources(
        asrBaseUrl: validatedAsrBaseUrl(asrBaseUrl),
        vadUrl: validatedVadUrl(vadUrl),
      );

  Uri asrFileUri(String fileName) {
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(fileName)) {
      throw ArgumentError.value(fileName, 'fileName');
    }
    return Uri.parse(validatedAsrBaseUrl(asrBaseUrl)).resolve(fileName);
  }

  Uri get vadUri => Uri.parse(validatedVadUrl(vadUrl));
}

class TeleprompterModelSourceSettings {
  static const String _asrKey = 'model_download_asr_base_url';
  static const String _vadKey = 'model_download_vad_url';

  final SharedPreferencesAsync _preferences;

  TeleprompterModelSourceSettings({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  Future<TeleprompterModelSources> load() async {
    final asr = await _preferences.getString(_asrKey);
    final vad = await _preferences.getString(_vadKey);
    // Old or malformed preferences should never break the normal download path.
    String asrUrl = TeleprompterModelSources.defaultAsrBaseUrl;
    String vadUrl = TeleprompterModelSources.defaultVadUrl;
    try {
      if (asr != null) {
        asrUrl = TeleprompterModelSources.validatedAsrBaseUrl(asr);
      }
    } on FormatException {
      // Fall back to the built-in source.
    }
    try {
      if (vad != null) {
        vadUrl = TeleprompterModelSources.validatedVadUrl(vad);
      }
    } on FormatException {
      // Fall back to the built-in source.
    }
    return TeleprompterModelSources(asrBaseUrl: asrUrl, vadUrl: vadUrl);
  }

  Future<void> save(TeleprompterModelSources sources) async {
    final checked = sources.validated();
    await _preferences.setString(_asrKey, checked.asrBaseUrl);
    await _preferences.setString(_vadKey, checked.vadUrl);
  }

  Future<void> restoreDefaults() async {
    await _preferences.remove(_asrKey);
    await _preferences.remove(_vadKey);
  }
}
