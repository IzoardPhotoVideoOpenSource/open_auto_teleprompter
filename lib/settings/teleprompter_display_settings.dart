import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// TeleprompterDisplayPreferences
// ============================================================================
//
// Purpose:
//   Holds the user's persistent teleprompter presentation preferences.
//
//   These values affect only teleprompter rendering. They do not affect
//   teleprompter-script language, matching, or speech recognition.
//
// ============================================================================
class TeleprompterDisplayPreferences {
  static const double defaultFontSize = 32;
  static const double minimumFontSize = 20;
  static const double maximumFontSize = 72;

  static const double defaultPipFontSize = defaultFontSize / 2;
  static const double minimumPipFontSize = minimumFontSize / 2;
  static const double maximumPipFontSize = maximumFontSize / 2;

  static const double defaultTextWidthFraction = 1.0;
  static const double minimumTextWidthFraction = 0.40;
  static const double maximumTextWidthFraction = 1.0;

  static const bool defaultMirrorText = false;

  static const bool defaultShowCurrentWordIndicator = true;

  final double fontSize;
  final double pipFontSize;
  final double textWidthFraction;
  final bool mirrorText;
  final bool showCurrentWordIndicator;

  const TeleprompterDisplayPreferences({
    this.fontSize = defaultFontSize,
    this.pipFontSize = defaultPipFontSize,
    this.textWidthFraction = defaultTextWidthFraction,
    this.mirrorText = defaultMirrorText,
    this.showCurrentWordIndicator = defaultShowCurrentWordIndicator,
  });

  // ========================================================================
  // copyWith
  // ========================================================================
  //
  // Purpose:
  //   Creates a modified immutable display-preferences value.
  //
  // ========================================================================
  TeleprompterDisplayPreferences copyWith({
    double? fontSize,
    double? pipFontSize,
    double? textWidthFraction,
    bool? mirrorText,
    bool? showCurrentWordIndicator,
  }) {
    return TeleprompterDisplayPreferences(
      fontSize: fontSize ?? this.fontSize,
      pipFontSize: pipFontSize ?? this.pipFontSize,
      textWidthFraction: textWidthFraction ?? this.textWidthFraction,
      mirrorText: mirrorText ?? this.mirrorText,
      showCurrentWordIndicator:
          showCurrentWordIndicator ?? this.showCurrentWordIndicator,
    );
  }
}

// ============================================================================
// TeleprompterDisplaySettings
// ============================================================================
//
// Purpose:
//   Loads and persists teleprompter presentation preferences.
//
//   Values are validated when read so corrupted or obsolete preference data
//   cannot create unusable presentation settings.
//
// ============================================================================
class TeleprompterDisplaySettings {
  static const String _fontSizeKey = 'teleprompter_display_font_size';
  static const String _pipFontSizeKey = 'teleprompter_display_pip_font_size';
  static const String _textWidthFractionKey =
      'teleprompter_display_text_width_fraction';
  static const String _mirrorTextKey = 'teleprompter_display_mirror_text';
  static const String _showCurrentWordIndicatorKey =
      'teleprompter_display_show_current_word_indicator';

  final SharedPreferencesAsync _preferences;

  TeleprompterDisplaySettings({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  // ========================================================================
  // load
  // ========================================================================
  //
  // Purpose:
  //   Loads the complete set of persisted teleprompter display preferences.
  //
  // ========================================================================
  Future<TeleprompterDisplayPreferences> load() async {
    final storedFontSize = await _preferences.getDouble(_fontSizeKey);
    final storedPipFontSize = await _preferences.getDouble(_pipFontSizeKey);
    final storedTextWidthFraction = await _preferences.getDouble(
      _textWidthFractionKey,
    );
    final storedMirrorText = await _preferences.getBool(_mirrorTextKey);
    final storedShowCurrentWordIndicator = await _preferences.getBool(
      _showCurrentWordIndicatorKey,
    );

    return TeleprompterDisplayPreferences(
      fontSize: _validatedFontSize(storedFontSize),
      pipFontSize: _validatedPipFontSize(storedPipFontSize),
      textWidthFraction: _validatedTextWidthFraction(storedTextWidthFraction),
      mirrorText:
          storedMirrorText ?? TeleprompterDisplayPreferences.defaultMirrorText,
      showCurrentWordIndicator:
          storedShowCurrentWordIndicator ??
          TeleprompterDisplayPreferences.defaultShowCurrentWordIndicator,
    );
  }

  // ========================================================================
  // save
  // ========================================================================
  //
  // Purpose:
  //   Persists a complete set of teleprompter display preferences.
  //
  // ========================================================================
  Future<void> save(TeleprompterDisplayPreferences preferences) async {
    await _preferences.setDouble(_fontSizeKey, preferences.fontSize);
    await _preferences.setDouble(_pipFontSizeKey, preferences.pipFontSize);
    await _preferences.setDouble(
      _textWidthFractionKey,
      preferences.textWidthFraction,
    );
    await _preferences.setBool(_mirrorTextKey, preferences.mirrorText);
    await _preferences.setBool(
      _showCurrentWordIndicatorKey,
      preferences.showCurrentWordIndicator,
    );
  }

  // ========================================================================
  // _validatedFontSize
  // ========================================================================
  //
  // Purpose:
  //   Returns a safe persisted font size or the application default.
  //
  // ========================================================================
  double _validatedFontSize(double? fontSize) {
    if (fontSize == null ||
        fontSize < TeleprompterDisplayPreferences.minimumFontSize ||
        fontSize > TeleprompterDisplayPreferences.maximumFontSize) {
      return TeleprompterDisplayPreferences.defaultFontSize;
    }

    return fontSize;
  }

  double _validatedPipFontSize(double? fontSize) {
    if (fontSize == null ||
        !fontSize.isFinite ||
        fontSize < TeleprompterDisplayPreferences.minimumPipFontSize ||
        fontSize > TeleprompterDisplayPreferences.maximumPipFontSize) {
      return TeleprompterDisplayPreferences.defaultPipFontSize;
    }
    return fontSize;
  }

  // ========================================================================
  // _validatedTextWidthFraction
  // ========================================================================
  //
  // Purpose:
  //   Returns a safe persisted text-width fraction or the application default.
  //
  // ========================================================================
  double _validatedTextWidthFraction(double? textWidthFraction) {
    if (textWidthFraction == null ||
        textWidthFraction <
            TeleprompterDisplayPreferences.minimumTextWidthFraction ||
        textWidthFraction >
            TeleprompterDisplayPreferences.maximumTextWidthFraction) {
      return TeleprompterDisplayPreferences.defaultTextWidthFraction;
    }

    return textWidthFraction;
  }
}
