import '../models/script_line.dart';
import '../models/teleprompter_document.dart';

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
  //   Parses source text and returns a complete TeleprompterDocument.
  //
  //   An unterminated stage-direction block extends to the end of the source
  //   rather than causing parsing to fail.
  //
  // ==========================================================================
  TeleprompterDocument parse(String source) {
    final normalizedSource = _normalizeSource(source);

    final context = _ParseContext();

    var inStageDirection = false;

    for (final sourceLine in normalizedSource.split('\n')) {
      if (inStageDirection) {
        if (_isStageEnd(sourceLine)) {
          inStageDirection = false;
          continue;
        }

        _parseStageDirectionLine(sourceLine, context);

        continue;
      }

      if (_isStageStart(sourceLine)) {
        inStageDirection = true;
        continue;
      }

      if (_isHeading(sourceLine)) {
        _parseHeadingLine(sourceLine, context);

        continue;
      }

      _parseTextLine(sourceLine, context);
    }

    return TeleprompterDocument(
      sourceText: normalizedSource,
      lines: context.lines,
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
