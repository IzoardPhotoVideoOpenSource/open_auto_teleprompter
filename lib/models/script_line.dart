// ============================================================================
// ScriptLine
// ============================================================================
//
// Purpose:
//   Represents one logical line of a teleprompter script.
//
//   The matcher uses a single global word index across the entire script.
//   startWordIndex records the global index of the first word on this line,
//   allowing a word's line-relative position to be converted back into the
//   global index used by ScriptMatcher.
//
//   Empty lines are retained so that the visual structure of the original
//   script can be reproduced by the teleprompter display.
//
// ============================================================================
class ScriptLine {
  final List<String> words;

  final int startWordIndex;

  final bool isCoHost;

  // ==========================================================================
  // ScriptLine
  // ==========================================================================
  //
  // Purpose:
  //   Creates a logical script line.
  //
  // ==========================================================================
  const ScriptLine({
    required this.words,
    required this.startWordIndex,
    required this.isCoHost,
  });

  // ==========================================================================
  // isEmpty
  // ==========================================================================
  //
  // Purpose:
  //   Indicates whether this line contains any script words.
  //
  // ==========================================================================
  bool get isEmpty => words.isEmpty;

  // ==========================================================================
  // globalWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Converts a word's zero-based position within this line into the global
  //   word index used by ScriptMatcher.
  //
  // ==========================================================================
  int globalWordIndex(int indexInLine) {
    return startWordIndex + indexInLine;
  }
}
