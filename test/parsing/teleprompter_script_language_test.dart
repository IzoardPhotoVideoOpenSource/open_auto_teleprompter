import 'dart:io';

import 'package:open_auto_teleprompter/language/teleprompter_script_language_resolver.dart';
import 'package:open_auto_teleprompter/parsing/script_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Teleprompter script language', () {
    test('plain script has no declared language', () {
      final teleprompterScriptDocument = ScriptParser().parse(
        'This is ordinary spoken text.',
      );

      expect(
        teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag,
        isNull,
      );
    });

    test('parses language metadata without displaying it', () {
      final teleprompterScriptDocument = ScriptParser().parse(
        '<!-- teleprompter-language: fr-FR -->\n'
        '\n'
        '# Bonjour\n'
        '\n'
        'Bienvenue dans cette vidéo.',
      );

      expect(
        teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag,
        'fr-FR',
      );

      expect(
        teleprompterScriptDocument.lines.any(
          (teleprompterScriptLine) =>
              teleprompterScriptLine.text.contains('teleprompter-language'),
        ),
        isFalse,
      );
    });

    test('declared language overrides default language', () {
      final teleprompterScriptDocument = ScriptParser().parse(
        '<!-- teleprompter-language: fr-CA -->\n'
        'Bonjour.',
      );

      final teleprompterScriptLanguageTag =
          TeleprompterScriptLanguageResolver.resolveLanguageTag(
            teleprompterScriptDocument: teleprompterScriptDocument,
            defaultTeleprompterScriptLanguageTag: 'en-GB',
          );

      expect(teleprompterScriptLanguageTag, 'fr-CA');
    });

    test('default language is used when script declares none', () {
      final teleprompterScriptDocument = ScriptParser().parse(
        'Hello and welcome.',
      );

      final teleprompterScriptLanguageTag =
          TeleprompterScriptLanguageResolver.resolveLanguageTag(
            teleprompterScriptDocument: teleprompterScriptDocument,
            defaultTeleprompterScriptLanguageTag: 'en-GB',
          );

      expect(teleprompterScriptLanguageTag, 'en-GB');
    });

    test('first language declaration wins', () {
      final teleprompterScriptDocument = ScriptParser().parse(
        '<!-- teleprompter-language: fr-FR -->\n'
        '<!-- teleprompter-language: de-DE -->\n'
        'Bonjour.',
      );

      expect(
        teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag,
        'fr-FR',
      );
    });

    test(
      'French script declaration resolves to the French recognizer',
      () async {
        final teleprompterScriptText = await File(
          'test_teleprompter_scripts/issue_24_french_recognition_smoke_test.md',
        ).readAsString();
        final teleprompterScriptDocument = ScriptParser().parse(
          teleprompterScriptText,
        );

        final languageTag =
            TeleprompterScriptLanguageResolver.resolveLanguageTag(
              teleprompterScriptDocument: teleprompterScriptDocument,
              defaultTeleprompterScriptLanguageTag: 'en-GB',
            );

        expect(languageTag, 'fr-FR');
        expect(teleprompterScriptDocument.words, contains('téléprompteur'));
      },
    );

    test('canonical test teleprompter script declares en-GB', () async {
      final teleprompterScriptText = await File(
        'test_teleprompter_scripts/auto_teleprompter_test_script.md',
      ).readAsString();

      final teleprompterScriptDocument = ScriptParser().parse(
        teleprompterScriptText,
      );

      expect(
        teleprompterScriptDocument.declaredTeleprompterScriptLanguageTag,
        'en-GB',
      );
    });
  });
}
