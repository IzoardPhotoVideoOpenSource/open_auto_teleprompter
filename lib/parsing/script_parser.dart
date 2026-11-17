import '../models/script_line.dart';
import '../models/teleprompter_document.dart';
import '../models/teleprompter_document_content.dart';

// ============================================================================
// ScriptParser
// ============================================================================
//
// Purpose:
//   Converts teleprompter source text into a TeleprompterDocument.
//
//   The parser recognises the following semantic elements:
//
//       Spoken text
//           Ordinary non-empty lines.
//
//       Markdown headings
//           Lines beginning with one to six '#' characters followed by
//           whitespace. The Markdown marker is removed and the heading is
//           visible but excluded from speech matching.
//
//       Stage directions
//           Text enclosed by:
//
//               :::stage
//               ...
//               :::
//
//           Stage-direction text remains visible but is excluded from speech
//           matching.
//
//       Spacers
//           Blank source lines.
//
//       Co-host lines
//           Spoken lines beginning with either ">>" or "@Name:".
//
//   The parser is stateless and can safely be reused.
//
// ============================================================================
class ScriptParser {
  // ==========================================================================
  // parse
  // ==========================================================================
  //
  // Purpose:
  //   Parses teleprompter-script source text and returns a complete
  //   TeleprompterDocument.
  //
  //   The parser recognises:
  //
  //     - ordinary spoken text;
  //     - Markdown headings;
  //     - stage-direction blocks;
  //     - blank lines;
  //     - optional teleprompter-script language metadata;
  //     - Markdown HTML comments.
  //
  //   A teleprompter script may declare its language using:
  //
  //       <!-- teleprompter-language: en-GB -->
  //
  //   The first valid language declaration is retained. Once a language has
  //   been found, subsequent HTML comments are handled as ordinary Markdown
  //   comments and are not inspected again for language metadata.
  //
  //   Markdown HTML comments are not displayed and do not participate in speech
  //   matching.
  //
  //   If no valid language declaration is present,
  //   declaredTeleprompterScriptLanguageTag remains null. The application's
  //   default teleprompter-script language is applied later.
  //
  //   HTML comments inside a stage-direction block are treated as stage-direction
  //   text because stage content takes precedence over Markdown interpretation.
  //
  //   An unterminated stage-direction block extends to the end of the source.
  //
  // ==========================================================================
  TeleprompterDocument parse(String source) {
    return TeleprompterDocument.fromContent(parseContent(source));
  }

  // Produces one fully built immutable snapshot. The loader installs it only
  // after parsing succeeds, so partially parsed content is never published.
  TeleprompterDocumentContent parseContent(String source) {
    final normalizedSource = _normalizeSource(source);

    final context = _ParseContext();

    String? declaredTeleprompterScriptLanguageTag;

    var inStageDirection = false;

    for (final sourceLine in normalizedSource.split('\n')) {
      // ----------------------------------------------------------------------
      // Once inside a stage-direction block, everything except the closing
      // delimiter is stage-direction content.
      // ----------------------------------------------------------------------
      if (inStageDirection) {
        if (_isStageEnd(sourceLine)) {
          inStageDirection = false;
          continue;
        }

        _parseStageDirectionLine(sourceLine, context);

        continue;
      }

      // ----------------------------------------------------------------------
      // Detect the start of a stage-direction block.
      // ----------------------------------------------------------------------
      if (_isStageStart(sourceLine)) {
        inStageDirection = true;
        continue;
      }

      // ----------------------------------------------------------------------
      // Only look for a teleprompter-script language while one has not already
      // been declared.
      //
      // This makes the first valid language declaration authoritative and avoids
      // repeatedly parsing later comments for language metadata.
      // ----------------------------------------------------------------------
      if (declaredTeleprompterScriptLanguageTag == null) {
        final teleprompterScriptLanguageTag = _parseTeleprompterScriptLanguage(
          sourceLine,
        );

        if (teleprompterScriptLanguageTag != null) {
          declaredTeleprompterScriptLanguageTag = teleprompterScriptLanguageTag;

          continue;
        }
      }

      // ----------------------------------------------------------------------
      // Any Markdown HTML comment which has not already been consumed as
      // recognised teleprompter metadata is ignored.
      //
      // This includes:
      //
      //     <!-- author's note -->
      //
      //     <!-- teleprompter-language: -->
      //
      // and subsequent language declarations after the first valid one.
      // ----------------------------------------------------------------------
      if (_isMarkdownHtmlComment(sourceLine)) {
        continue;
      }

      // ----------------------------------------------------------------------
      // Markdown headings are visible but non-spoken document content.
      // ----------------------------------------------------------------------
      if (_isHeading(sourceLine)) {
        _parseHeadingLine(sourceLine, context);

        continue;
      }

      // ----------------------------------------------------------------------
      // Anything else is ordinary teleprompter-script content.
      //
      // _parseTextLine() handles spoken lines and blank-line spacers.
      // ----------------------------------------------------------------------
      _parseTextLine(sourceLine, context);
    }

    return TeleprompterDocumentContent(
      sourceText: normalizedSource,
      lines: context.lines,
      declaredTeleprompterScriptLanguageTag:
          declaredTeleprompterScriptLanguageTag,
    );
  }

  // ==========================================================================
  // _parseTextLine
  // ==========================================================================
  //
  // Purpose:
  //   Parses an ordinary source line.
  //
  //   Blank lines become spacers. Non-empty lines become spoken lines and are
  //   checked for the existing co-host conventions.
  //
  // ==========================================================================
  void _parseTextLine(String sourceLine, _ParseContext context) {
    final text = sourceLine.trim();

    if (text.isEmpty) {
      context.addLine(text: '', type: ScriptLineType.spacer);

      return;
    }

    context.addLine(
      text: text,
      type: ScriptLineType.spoken,
      words: _splitWords(text),
      isCoHost: _isCoHostLine(text),
    );
  }

  // ==========================================================================
  // _parseTeleprompterScriptLanguage
  // ==========================================================================
  //
  // Purpose:
  //   Extracts an optional teleprompter-script language declaration.
  //
  //   Metadata uses an ordinary Markdown-compatible HTML comment:
  //
  //       <!-- teleprompter-language: en-GB -->
  //
  //   Empty declarations are ignored and therefore fall back to the user's
  //   default teleprompter-script language.
  //
  // ==========================================================================
  String? _parseTeleprompterScriptLanguage(String line) {
    final match = RegExp(
      r'^\s*<!--\s*teleprompter-language\s*:\s*(.*?)\s*-->\s*$',
      caseSensitive: false,
    ).firstMatch(line);

    if (match == null) {
      return null;
    }

    final teleprompterScriptLanguageTag = match.group(1)?.trim() ?? '';

    if (teleprompterScriptLanguageTag.isEmpty) {
      return null;
    }

    return teleprompterScriptLanguageTag;
  }

  // ==========================================================================
  // _parseStageDirectionLine
  // ==========================================================================
  //
  // Purpose:
  //   Parses one line within a stage-direction block.
  //
  //   Non-empty lines become visible stage directions. Blank lines remain
  //   spacers so intentional formatting inside a stage block is preserved.
  //
  // ==========================================================================
  void _parseStageDirectionLine(String sourceLine, _ParseContext context) {
    final text = sourceLine.trim();

    if (text.isEmpty) {
      context.addLine(text: '', type: ScriptLineType.spacer);

      return;
    }

    context.addLine(text: text, type: ScriptLineType.stageDirection);
  }

  // ==========================================================================
  // _parseHeadingLine
  // ==========================================================================
  //
  // Purpose:
  //   Parses a Markdown ATX heading.
  //
  //   The leading Markdown heading marker is removed before the text is added
  //   to the document.
  //
  //   Headings contain no matchable words and therefore do not alter spoken
  //   word indexing.
  //
  // ==========================================================================
  void _parseHeadingLine(String sourceLine, _ParseContext context) {
    final text = sourceLine.replaceFirst(RegExp(r'^#{1,6}\s+'), '').trim();

    context.addLine(text: text, type: ScriptLineType.heading);
  }

  // ==========================================================================
  // _splitWords
  // ==========================================================================
  //
  // Purpose:
  //   Splits spoken text into the word sequence used by the document and
  //   matcher.
  //
  // ==========================================================================
  List<String> _splitWords(String text) {
    final trimmed = text.trim();

    if (trimmed.isEmpty) {
      return const [];
    }

    return trimmed.split(RegExp(r'\s+'));
  }

  // ==========================================================================
  // _isMarkdownHtmlComment
  // ==========================================================================
  //
  // Purpose:
  //   Identifies a complete single-line Markdown HTML comment.
  //
  //   Comments which are not consumed as recognised teleprompter metadata are
  //   ignored rather than displayed or treated as spoken text.
  //
  // ==========================================================================
  bool _isMarkdownHtmlComment(String line) {
    return RegExp(r'^\s*<!--.*-->\s*$').hasMatch(line);
  }

  // ==========================================================================
  // _isStageStart
  // ==========================================================================
  //
  // Purpose:
  //   Identifies the opening delimiter of a stage-direction block.
  //
  // ==========================================================================
  bool _isStageStart(String line) {
    return line.trim().toLowerCase() == ':::stage';
  }

  // ==========================================================================
  // _isStageEnd
  // ==========================================================================
  //
  // Purpose:
  //   Identifies the closing delimiter of a stage-direction block.
  //
  // ==========================================================================
  bool _isStageEnd(String line) {
    return line.trim() == ':::';
  }

  // ==========================================================================
  // _isHeading
  // ==========================================================================
  //
  // Purpose:
  //   Identifies Markdown ATX headings using one to six '#' characters.
  //
  //   A whitespace character must follow the heading marker, preventing
  //   ordinary text such as "#hashtag" from being interpreted as a heading.
  //
  // ==========================================================================
  bool _isHeading(String line) {
    return RegExp(r'^#{1,6}\s+').hasMatch(line);
  }

  // ==========================================================================
  // _isCoHostLine
  // ==========================================================================
  //
  // Purpose:
  //   Identifies the existing co-host line conventions.
  //
  // ==========================================================================
  bool _isCoHostLine(String line) {
    final trimmed = line.trim();

    if (trimmed.startsWith('>>')) {
      return true;
    }

    return RegExp(r'^@\S+:').hasMatch(trimmed);
  }

  // ==========================================================================
  // _normalizeSource
  // ==========================================================================
  //
  // Purpose:
  //   Normalises platform-specific newline sequences to '\n' before parsing.
  //
  // ==========================================================================
  String _normalizeSource(String source) {
    return source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  }
}

// ============================================================================
// _ParseContext
// ============================================================================
//
// Purpose:
//   Holds the mutable state needed during one parse operation.
//
//   ScriptParser itself remains stateless. The context owns the list being
//   constructed and maintains the next global spoken-word index.
//
// ============================================================================
class _ParseContext {
  final List<ScriptLine> lines = [];

  int _globalWordIndex = 0;

  // ==========================================================================
  // addLine
  // ==========================================================================
  //
  // Purpose:
  //   Adds a semantic line to the parsed document.
  //
  //   Only supplied spoken words advance the global word index. Headings,
  //   stage directions and spacers therefore naturally occupy no positions in
  //   the speech-matching sequence.
  //
  // ==========================================================================
  void addLine({
    required String text,
    required ScriptLineType type,
    List<String> words = const [],
    bool isCoHost = false,
  }) {
    lines.add(
      ScriptLine(
        text: text,
        words: List<String>.unmodifiable(words),
        startWordIndex: _globalWordIndex,
        type: type,
        isCoHost: isCoHost,
      ),
    );

    _globalWordIndex += words.length;
  }
}
