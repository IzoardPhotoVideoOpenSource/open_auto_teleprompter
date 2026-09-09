// ============================================================================
// ScriptLineType
// ============================================================================
//
// Purpose:
//   Identifies the semantic role of a line in a teleprompter script.
//
//   spoken:
//       Text presented to the operator and potentially matched against speech.
//
//   stageDirection:
//       Text presented to the operator but never included in speech matching.
//
//   spacer:
//       A blank line retained for presentation/paragraph spacing.
//
// ============================================================================
enum ScriptLineType { spoken, stageDirection, spacer }

// ============================================================================
// ScriptLine
// ============================================================================
//
// Purpose:
//   Represents one logical display line in a parsed teleprompter script.
//
//   Spoken lines contain words and participate in the script's global word
//   indexing.
//
//   Stage directions and spacers contain no matchable words and therefore do
//   not advance the global word index.
//
//   isCoHost preserves the existing speaker-skipping behaviour used by the
//   ScriptMatcher.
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
  //   Reports whether this line contains spoken script text.
  //
  // ==========================================================================
  bool get isSpoken => type == ScriptLineType.spoken;

  // ==========================================================================
  // isStageDirection
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether this line is a visible but non-spoken stage direction.
  //
  // ==========================================================================
  bool get isStageDirection => type == ScriptLineType.stageDirection;

  // ==========================================================================
  // isSpacer
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether this line exists only to preserve visual spacing.
  //
  // ==========================================================================
  bool get isSpacer => type == ScriptLineType.spacer;

  // ==========================================================================
  // isEmpty
  // ==========================================================================
  //
  // Purpose:
  //   Reports whether this line contains no matchable words.
  //
  // ==========================================================================
  bool get isEmpty => words.isEmpty;

  // ==========================================================================
  // globalWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Converts a word index local to this line into the corresponding global
  //   script word index.
  //
  // ==========================================================================
  int globalWordIndex(int indexInLine) {
    return startWordIndex + indexInLine;
  }
}
