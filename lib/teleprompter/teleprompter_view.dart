import 'package:flutter/material.dart';

import '../models/script_line.dart';

// ============================================================================
// TeleprompterView
// ============================================================================
//
// Purpose:
//   Displays a teleprompter script as native Flutter text while preserving
//   the script's original logical line structure.
//
//   The currently matched word is highlighted using the global word index
//   supplied by ScriptMatcher.
//
//   Automatic scrolling is deliberately not implemented yet. Preserving line
//   structure is the first step towards being able to locate the current word
//   vertically within the rendered teleprompter.
//
// ============================================================================
class TeleprompterView extends StatelessWidget {
  final List<ScriptLine> lines;

  final int currentWordIndex;

  final double fontSize;
  final double lineHeight;

  final Color textColor;
  final Color highlightColor;
  final Color highlightTextColor;

  // ==========================================================================
  // TeleprompterView
  // ==========================================================================
  //
  // Purpose:
  //   Creates a native teleprompter display from structured script lines.
  //
  // ==========================================================================
  const TeleprompterView({
    super.key,
    required this.lines,
    required this.currentWordIndex,
    this.fontSize = 32,
    this.lineHeight = 1.5,
    this.textColor = Colors.white,
    this.highlightColor = Colors.amber,
    this.highlightTextColor = Colors.black,
  });

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Constructs native Flutter RichText while preserving line boundaries.
  //
  //   Each word's global index is calculated from:
  //
  //       line.startWordIndex + positionWithinLine
  //
  //   This is the same index used by ScriptMatcher, ensuring that speech
  //   matching and visual highlighting remain synchronised.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final normalStyle = TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: textColor,
    );

    final highlightedStyle = normalStyle.copyWith(
      color: highlightTextColor,
      backgroundColor: highlightColor,
      fontWeight: FontWeight.w600,
    );

    final spans = <InlineSpan>[];

    // ------------------------------------------------------------------------
    // Convert script lines into TextSpans
    // ------------------------------------------------------------------------

    for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
      final line = lines[lineIndex];

      // ----------------------------------------------------------------------
      // Add each word on the current line
      // ----------------------------------------------------------------------

      for (var wordIndex = 0; wordIndex < line.words.length; wordIndex++) {
        final globalWordIndex = line.globalWordIndex(wordIndex);

        spans.add(
          TextSpan(
            text:
                '${line.words[wordIndex]}'
                '${wordIndex < line.words.length - 1 ? ' ' : ''}',

            style: globalWordIndex == currentWordIndex
                ? highlightedStyle
                : normalStyle,
          ),
        );
      }

      // ----------------------------------------------------------------------
      // Preserve original line boundary
      // ----------------------------------------------------------------------
      //
      // A newline is emitted even for an empty logical line. Consequently,
      // blank lines in the original script remain visible.
      //
      if (lineIndex < lines.length - 1) {
        spans.add(TextSpan(text: '\n', style: normalStyle));
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: Colors.black,

      child: RichText(
        text: TextSpan(style: normalStyle, children: spans),
      ),
    );
  }
}
