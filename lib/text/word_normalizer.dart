import 'package:diacritic/diacritic.dart';

// English spelling pairs are matching equivalents, not text substitutions.
// Keep this deliberately explicit: suffix replacement can modify unrelated
// words, and regional synonyms are not necessarily recognition equivalents.
const Map<String, String> _englishRecognitionEquivalents = {
  'analyse': 'analyze',
  'analysed': 'analyzed',
  'analyses': 'analyzes',
  'analysing': 'analyzing',
  'behaviour': 'behavior',
  'behaviours': 'behaviors',
  'calibre': 'caliber',
  'catalogue': 'catalog',
  'catalogues': 'catalogs',
  'centre': 'center',
  'centred': 'centered',
  'centres': 'centers',
  'centimetre': 'centimeter',
  'centimetres': 'centimeters',
  'colour': 'color',
  'coloured': 'colored',
  'colourful': 'colorful',
  'colouring': 'coloring',
  'colours': 'colors',
  'defence': 'defense',
  'emphasise': 'emphasize',
  'emphasised': 'emphasized',
  'emphasises': 'emphasizes',
  'emphasising': 'emphasizing',
  'favourite': 'favorite',
  'favourites': 'favorites',
  'flavour': 'flavor',
  'flavours': 'flavors',
  'grey': 'gray',
  'honour': 'honor',
  'honoured': 'honored',
  'honours': 'honors',
  'initialise': 'initialize',
  'initialised': 'initialized',
  'initialises': 'initializes',
  'initialising': 'initializing',
  'kilometre': 'kilometer',
  'kilometres': 'kilometers',
  'labour': 'labor',
  'litre': 'liter',
  'litres': 'liters',
  'metre': 'meter',
  'metres': 'meters',
  'minimise': 'minimize',
  'minimised': 'minimized',
  'minimises': 'minimizes',
  'minimising': 'minimizing',
  'neighbour': 'neighbor',
  'neighbourhood': 'neighborhood',
  'neighbours': 'neighbors',
  'optimise': 'optimize',
  'optimised': 'optimized',
  'optimises': 'optimizes',
  'optimising': 'optimizing',
  'organise': 'organize',
  'organised': 'organized',
  'organises': 'organizes',
  'organising': 'organizing',
  'organisation': 'organization',
  'organisations': 'organizations',
  'personalise': 'personalize',
  'personalised': 'personalized',
  'personalises': 'personalizes',
  'personalising': 'personalizing',
  'practise': 'practice',
  'practised': 'practiced',
  'practises': 'practices',
  'practising': 'practicing',
  'programme': 'program',
  'programmes': 'programs',
  'recognise': 'recognize',
  'recognised': 'recognized',
  'recognises': 'recognizes',
  'recognising': 'recognizing',
  'realise': 'realize',
  'realised': 'realized',
  'realises': 'realizes',
  'realising': 'realizing',
  'specialise': 'specialize',
  'specialised': 'specialized',
  'specialises': 'specializes',
  'specialising': 'specializing',
  'theatre': 'theater',
  'theatres': 'theaters',
  'traveller': 'traveler',
  'travellers': 'travelers',
  'travelling': 'traveling',
  'travelled': 'traveled',
};

// =========================================================================
// normalizeTeleprompterWord
// =========================================================================
//
// Purpose:
//   Converts one word into the canonical form used for speech matching.
//   English-only regional spelling equivalents share the same matching token.
//   No displayed teleprompter-script text is changed.
//
//   A missing language tag currently means English, consistent with the
//   application's existing English default. Non-English tags are not mapped.
// =========================================================================
String normalizeTeleprompterWord(String word, {String? languageTag}) {
  final normalized = removeDiacritics(word.toLowerCase())
      .replaceAll(RegExp(r'[^a-z0-9]+'), '');

  final language = languageTag?.toLowerCase().replaceAll('_', '-');
  final isEnglish =
      language == null ||
      language.isEmpty ||
      language == 'en' ||
      language.startsWith('en-');

  if (!isEnglish) {
    return normalized;
  }

  return _englishRecognitionEquivalents[normalized] ?? normalized;
}

// =========================================================================
// normalizeTranscriptWords
// =========================================================================
//
// Purpose:
//   Converts speech-recognition output to the same matching representation
//   used for the teleprompter-script document. Empty words are discarded.
// =========================================================================
List<String> normalizeTranscriptWords(
  String transcript, {
  String? languageTag,
}) {
  final result = <String>[];

  for (final word in transcript.split(RegExp(r'\s+'))) {
    final normalized = normalizeTeleprompterWord(
      word,
      languageTag: languageTag,
    );

    if (normalized.isNotEmpty) {
      result.add(normalized);
    }
  }

  return result;
}
