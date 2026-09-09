import '../models/script_line.dart';
import '../models/teleprompter_document.dart';

// ============================================================================
// ScriptParser
// ============================================================================
//
// Purpose:
//   Converts Auto Teleprompter's Markdown-like source format into a
//   TeleprompterDocument.
//
//   ScriptParser understands source syntax only. It does not perform speech
//   matching or presentation.
//
//   Initial supported syntax:
//
//       Normal text
//           Spoken text.
//
//       Blank line
//           Preserved as visual spacing.
//
//       :::stage
//       stage direction text
//       :::
//
//           Visible to the operator but excluded entirely from spoken-word
//           indexing.
//
//   An unfinished stage-direction block simply continues to end-of-document.
//
//   Existing co-host syntax is recognised:
//
//       >> Speaker text
//
//       @Name: Speaker text
//
// ============================================================================
class ScriptParser {
  // ==========================================================================
  // parse
  // ==========================================================================
  //
  // Purpose:
  //   Parses source text into a TeleprompterDocument.
  //
  //   The parser itself retains no state between calls.
  //
  // ==========================================================================
  TeleprompterDocument parse(String source) {
    final normalizedSource = _normalizeSource(source);

    final context = _ParseContext();

    var insideStageDirection = false;

    for (final sourceLine in normalizedSource.split('\n')) {
      final text = sourceLine.trim();

      if (!insideStageDirection && _isStageStart(text)) {
        insideStageDirection = true;

        continue;
      }

      if (insideStageDirection && _isStageEnd(text)) {
        insideStageDirection = false;

        continue;
      }

      if (insideStageDirection) {
        _parseStageDirectionLine(context, text);
      } else {
        _parseTextLine(context, text);
      }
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
  //   Parses one line of normal script text.
  //
  // ==========================================================================
  void _parseTextLine(_ParseContext context, String text) {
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
  //   Parses one line inside a stage-direction block.
  //
  //   Stage-direction text is displayed but contributes no spoken words.
  //
  // ==========================================================================
  void _parseStageDirectionLine(_ParseContext context, String text) {
    if (text.isEmpty) {
      context.addLine(text: '', type: ScriptLineType.spacer);

      return;
    }

    context.addLine(text: text, type: ScriptLineType.stageDirection);
  }

  // ==========================================================================
  // _splitWords
  // ==========================================================================
  //
  // Purpose:
  //   Splits spoken source text into its display-word sequence.
  //
  // ==========================================================================
  List<String> _splitWords(String text) {
    return text.split(RegExp(r'\s+'));
  }

  // ==========================================================================
  // _isStageStart
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a line opens a stage-direction block.
  //
  // ==========================================================================
  bool _isStageStart(String text) {
    return text == ':::stage';
  }

  // ==========================================================================
  // _isStageEnd
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether a line closes a stage-direction block.
  //
  // ==========================================================================
  bool _isStageEnd(String text) {
    return text == ':::';
  }

  // ==========================================================================
  // _isCoHostLine
  // ==========================================================================
  //
  // Purpose:
  //   Detects existing co-host line conventions.
  //
  // ==========================================================================
  bool _isCoHostLine(String text) {
    if (text.startsWith('>>')) {
      return true;
    }

    return RegExp(r'^@[^:]+:').hasMatch(text);
  }

  // ==========================================================================
  // _normalizeSource
  // ==========================================================================
  //
  // Purpose:
  //   Converts platform-specific line endings into '\n' before parsing.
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
//   Holds mutable state belonging to one parsing operation.
//
//   Keeping this state outside ScriptParser makes ScriptParser stateless and
//   prevents one parse operation from affecting another.
//
// ============================================================================
class _ParseContext {
  final List<ScriptLine> lines = <ScriptLine>[];

  int _globalWordIndex = 0;

  // ==========================================================================
  // addLine
  // ==========================================================================
  //
  // Purpose:
  //   Creates one ScriptLine and maintains global spoken-word indexing.
  //
  //   Only supplied words advance the global word index.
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
        words: words,
        startWordIndex: _globalWordIndex,
        type: type,
        isCoHost: isCoHost,
      ),
    );

    _globalWordIndex += words.length;
  }
}
