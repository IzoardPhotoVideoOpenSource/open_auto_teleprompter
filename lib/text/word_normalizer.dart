import 'package:diacritic/diacritic.dart';

// ============================================================================
// normalizeTeleprompterWord
// ============================================================================
//
// Purpose:
//   Converts one word into the canonical form used for speech matching.
//
//   Matching is:
//
//       • case insensitive
//       • insensitive to diacritics
//       • insensitive to punctuation
//
//   The original word remains unchanged in TeleprompterDocument.
//
// ============================================================================
String normalizeTeleprompterWord(String word) {
  return removeDiacritics(word.toLowerCase())
      .replaceAll(RegExp(r'[^a-z0-9]+'), '');
}

// ============================================================================
// normalizeTranscriptWords
// ============================================================================
//
// Purpose:
//   Converts a speech-recognition transcript into the same normalized word
//   representation used by TeleprompterDocument.
//
//   Empty normalized words are discarded because they cannot provide useful
//   matching evidence.
//
// ============================================================================
List<String> normalizeTranscriptWords(String transcript) {
  final result = <String>[];

  for (final word in transcript.split(RegExp(r'\s+'))) {
    final normalized = normalizeTeleprompterWord(word);

    if (normalized.isNotEmpty) {
      result.add(normalized);
    }
  }

  return result;
}
