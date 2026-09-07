import 'package:flutter/material.dart';

// ============================================================================
// TeleprompterView
// ============================================================================
//
// Purpose:
//   Displays a teleprompter script as native Flutter text and visually
//   highlights the word currently identified by ScriptMatcher.
//
//   This first implementation deliberately does not perform automatic
//   scrolling. Its purpose is to prove that:
//
//     Speech recognition
//       -> script matching
//       -> current word index
//       -> native Flutter highlighting
//
//   all work correctly before scrolling behaviour is introduced.
//
// ============================================================================
class TeleprompterView extends StatelessWidget {
  final List<String> words;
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
  //   Creates a native teleprompter text display.
  //
  //   words:
  //     Script words in display order.
  //
  //   currentWordIndex:
  //     Zero-based index of the currently recognised script word.
  //
  //   fontSize:
  //     Size of teleprompter text.
  //
  //   lineHeight:
  //     Text line-height multiplier.
  //
  // ==========================================================================
  const TeleprompterView({
    super.key,
    required this.words,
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
  //   Constructs a RichText widget containing one TextSpan for each script
  //   word.
  //
  //   The word whose index equals currentWordIndex receives the highlight
  //   style. All other words use the normal teleprompter style.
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: Colors.black,

      child: RichText(
        text: TextSpan(
          style: normalStyle,

          children: [
            for (var index = 0; index < words.length; index++)
              TextSpan(
                text: '${words[index]}${index < words.length - 1 ? ' ' : ''}',

                style: index == currentWordIndex
                    ? highlightedStyle
                    : normalStyle,
              ),
          ],
        ),
      ),
    );
  }
}
