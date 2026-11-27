// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Téléprompteur automatique';

  @override
  String get settingsTooltip => 'Paramètres';

  @override
  String get scriptTabLabel => 'Script';

  @override
  String get teleprompterTabLabel => 'Téléprompteur';

  @override
  String get noTeleprompterScriptSelected =>
      'Aucun script de téléprompteur sélectionné';

  @override
  String get chooseTeleprompterScriptBeforeStarting =>
      'Choisissez un script de téléprompteur avant de démarrer le téléprompteur.';

  @override
  String get chooseScriptButton => 'Choisir un script';

  @override
  String get aboutSection => 'À propos';

  @override
  String get aboutTitle => 'À propos du téléprompteur automatique';

  @override
  String get projectLicenceDescription =>
      'Logiciel libre et open source distribué sous licence GPL-3.0 ou ultérieure.';

  @override
  String get openSourceLicences => 'Licences open source';

  @override
  String get thirdPartyAcknowledgements => 'Remerciements aux projets tiers';

  @override
  String get unableToLoadAcknowledgements =>
      'Impossible de charger les remerciements aux projets tiers.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get applicationSettingsSection => 'Application';

  @override
  String get applicationLanguageExplanation =>
      'Choisissez la langue utilisée pour les menus, les boutons, les paramètres et les messages.';

  @override
  String get applicationLanguageLabel => 'Langue de l’application';

  @override
  String get applicationLanguageSystemDefault => 'Langue du système';

  @override
  String get applicationLanguageEnglish => 'English';

  @override
  String get applicationLanguageFrench => 'Français';

  @override
  String get unableToSaveApplicationLanguage =>
      'Impossible d’enregistrer la langue de l’application.';

  @override
  String get teleprompterScriptsSettingsSection => 'Scripts de téléprompteur';

  @override
  String get defaultScriptLanguageExplanation =>
      'Choisissez la langue à utiliser lorsqu’un script de téléprompteur ne précise pas sa propre langue.';

  @override
  String get defaultTeleprompterScriptLanguageLabel =>
      'Langue par défaut du script de téléprompteur';

  @override
  String get declaredLanguageOverridesDefault =>
      'Une langue explicitement déclarée dans un script de téléprompteur a toujours priorité sur ce choix par défaut.';

  @override
  String get unableToLoadSettings => 'Impossible de charger les paramètres.';

  @override
  String get unableToSaveDefaultScriptLanguage =>
      'Impossible d’enregistrer la langue par défaut du script de téléprompteur.';

  @override
  String get chooseTeleprompterScript =>
      'Choisissez un script de téléprompteur';

  @override
  String get teleprompterScriptReady => 'Script de téléprompteur prêt';

  @override
  String spokenWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots à prononcer',
      one: '1 mot à prononcer',
    );
    return '$_temp0';
  }

  @override
  String scriptLanguage(String language) {
    return 'Langue : $language';
  }

  @override
  String scriptLanguageDefault(String language) {
    return 'Langue : $language (par défaut)';
  }

  @override
  String get loading => 'Chargement…';

  @override
  String get chooseAnotherScriptButton => 'Choisir un autre script';

  @override
  String get openScriptButton => 'Ouvrir un script';

  @override
  String get selectedScriptContainsNoSpokenText =>
      'Le script de téléprompteur sélectionné ne contient aucun texte à prononcer.';

  @override
  String get unableToLoadSelectedScript =>
      'Impossible de charger le script de téléprompteur sélectionné.';

  @override
  String get teleprompterScriptLanguageEnglishUnitedKingdom =>
      'Anglais (Royaume-Uni)';

  @override
  String get teleprompterScriptLanguageFrenchFrance => 'Français (France)';

  @override
  String get speechModelRequired => 'Modèle de reconnaissance vocale requis.';

  @override
  String get downloadingSpeechModel => 'Téléchargement des ressources vocales…';

  @override
  String get ready => 'Prêt.';

  @override
  String get starting => 'Démarrage…';

  @override
  String get presentationListening => 'Écoute';

  @override
  String get presentationSpeechDetected => 'Parole détectée';

  @override
  String get presentationPaused => 'En pause';

  @override
  String get presentationNoAudio => 'Pas de son';

  @override
  String get presentationError => 'Erreur';

  @override
  String get listening => 'Écoute…';

  @override
  String get unsupportedSpeechLanguage =>
      'La langue de reconnaissance vocale sélectionnée n’est pas prise en charge.';

  @override
  String get speechModelNetworkError =>
      'Le modèle de reconnaissance vocale n’a pas pu être téléchargé en raison d’une erreur réseau.';

  @override
  String get speechModelServerError =>
      'Le serveur du modèle de reconnaissance vocale a renvoyé une erreur.';

  @override
  String get speechModelMetadataError =>
      'Les métadonnées du modèle de reconnaissance vocale n’ont pas pu être vérifiées.';

  @override
  String get speechModelIntegrityError =>
      'Le modèle de reconnaissance vocale téléchargé a échoué au contrôle d’intégrité.';

  @override
  String get speechModelInstallError =>
      'Le modèle de reconnaissance vocale n’a pas pu être installé.';

  @override
  String get speechModelInternalDownloadError =>
      'Une erreur interne s’est produite pendant le téléchargement du modèle de reconnaissance vocale.';

  @override
  String get microphonePermissionRequired =>
      'L’autorisation d’utiliser le microphone est nécessaire pour le défilement commandé par la voix.';

  @override
  String get microphoneCouldNotStart => 'Le microphone n’a pas pu démarrer.';

  @override
  String get speechRecognizerCouldNotStart =>
      'Le système de reconnaissance vocale n’a pas pu démarrer.';

  @override
  String get internalSpeechRecognitionError =>
      'Une erreur interne de reconnaissance vocale s’est produite.';

  @override
  String get speechModelDownloadExplanation =>
      'Nous devons télécharger des modèles de reconnaissance vocale.';

  @override
  String get downloadSpeechModelButton => 'Télécharger les modèles vocaux';

  @override
  String get startButton => 'Démarrer';

  @override
  String get stopButton => 'Arrêter';

  @override
  String get resumeButton => 'Reprendre';

  @override
  String get jumpToStartTooltip => 'Aller au début';

  @override
  String get jumpToEndTooltip => 'Aller à la fin';

  @override
  String get teleprompterProgressLabel => 'Position dans le téléprompteur';

  @override
  String get applicationMenuTitle => 'Menu';

  @override
  String get displayControlsTooltip => 'Réglages d’affichage';

  @override
  String fontSizeControlLabel(int size) {
    return 'Taille du texte : $size';
  }

  @override
  String textWidthControlLabel(int percent) {
    return 'Largeur du texte : $percent %';
  }

  @override
  String overlayBackgroundOpacityLabel(int percent) {
    return 'Opacité du fond de la superposition : $percent %';
  }

  @override
  String get startOverlayTooltip => 'Activer la superposition transparente';

  @override
  String get mirrorTextLabel => 'Texte en miroir';

  @override
  String get mirrorTextExplanation =>
      'Retourner horizontalement le texte pour un téléprompteur à réflexion.';

  @override
  String get currentWordIndicatorLabel => 'Afficher le mot actuel';

  @override
  String get currentWordIndicatorExplanation =>
      'Souligner discrètement le mot actuellement suivi par la reconnaissance vocale.';
}
