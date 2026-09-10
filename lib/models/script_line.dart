// ============================================================================
// ScriptLineType
// ============================================================================
//
// Purpose:
//   Identifies the semantic role of a line in a teleprompter document.
//
//   spoken
//       Text which is visible and participates in speech matching.
//
//   stageDirection
//       Visible production guidance which is not spoken or matched.
//
//   heading
//       Visible Markdown heading text which is not spoken or matched.
//
//   spacer
//       An intentional blank line used only for presentation.
//
// ============================================================================
enum ScriptLineType { spoken, stageDirection, heading, spacer }

// ============================================================================
// ScriptLine
// ============================================================================
//
// Purpose:
//   Represents one semantic line in a parsed teleprompter document.
//
//   Spoken lines contain words and occupy positions in the document's global
//   spoken-word sequence.
//
//   Stage directions, headings and spacers contain no matchable words and
//   therefore do not advance the global spoken-word index.
//
// ============================================================================
class ScriptLine {
  final String text;

  final List<String> words;

  final int startWordIndex;

  final ScriptLineType type;

  final bool isCoHost;

  const ScriptLine({
    required this.text,
    required this.words,
    required this.startWordIndex,
    required this.type,
    required this.isCoHost,
  });

  // ==========================================================================
  // isSpoken
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line contains words intended to be spoken.
  //
  // ==========================================================================
  bool get isSpoken => type == ScriptLineType.spoken;

  // ==========================================================================
  // isStageDirection
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line contains a stage direction.
  //
  // ==========================================================================
  bool get isStageDirection => type == ScriptLineType.stageDirection;

  // ==========================================================================
  // isHeading
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line is a Markdown heading.
  //
  // ==========================================================================
  bool get isHeading => type == ScriptLineType.heading;

  // ==========================================================================
  // isSpacer
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line represents intentional vertical spacing.
  //
  // ==========================================================================
  bool get isSpacer => type == ScriptLineType.spacer;

  // ==========================================================================
  // isEmpty
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line contains no matchable spoken words.
  //
  // ==========================================================================
  bool get isEmpty => words.isEmpty;

  // ==========================================================================
  // globalWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Converts a word's position within this line into its global spoken-word
  //   position within the complete document.
  //
  // ==========================================================================
  int globalWordIndex(int indexInLine) {
    return startWordIndex + indexInLine;
  }
}
