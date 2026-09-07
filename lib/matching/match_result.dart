// ============================================================================
// MatchResult
// ============================================================================
//
// Purpose:
//   Represents the result of attempting to match recognised speech against
//   the teleprompter script.
//
//   index:
//     Global zero-based index of the matched script word.
//     A value of -1 means that no suitable match was found.
//
//   wordsUsed:
//     Number of recognised words used to establish the match.
//
// ============================================================================
class MatchResult {
  final int index;
  final int wordsUsed;

  const MatchResult({required this.index, required this.wordsUsed});

  // ==========================================================================
  // matched
  // ==========================================================================
  //
  // Purpose:
  //   Provides a convenient indication of whether matching succeeded.
  //
  // ==========================================================================
  bool get matched => index >= 0;

  static const noMatch = MatchResult(index: -1, wordsUsed: 0);
}
