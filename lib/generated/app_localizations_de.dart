// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get loginScreenTitle => 'Anmelden / Registrieren';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get loginButton => 'Anmelden';

  @override
  String get loginSuccessful => 'Anmeldung erfolgreich';

  @override
  String get logoutButton => 'Abmelden';

  @override
  String get invalidCredentials => 'Ungültige Anmeldedaten';

  @override
  String get anErrorOccurred => 'Ein Fehler ist aufgetreten';

  @override
  String get pleaseEnterEmailAndPassword =>
      'Bitte geben Sie E-Mail und Passwort ein';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get nativeLanguage => 'Muttersprache';

  @override
  String get learningLanguage => 'Lernsprache';

  @override
  String get readAloudVoice => 'Vorlesestimme';

  @override
  String get readAloudVoiceAutomatic => 'Automatisch (beste verfügbare)';

  @override
  String get readAloudVoiceUnavailable =>
      'Auf diesem Gerät sind keine Stimmen verfügbar';

  @override
  String get readAloudVoiceNeedsConnection => 'Benötigt Internet';

  @override
  String get ttsVoiceMissingTitle => 'Stimme nicht installiert';

  @override
  String ttsVoiceMissingMessage(String language) {
    return 'Keine nutzbare $language-Text-to-Speech-Stimme ist installiert. Öffnen Sie den Stimmen-Installer, laden Sie eine herunter und versuchen Sie es erneut.';
  }

  @override
  String get ttsVoiceInstallButton => 'Stimme installieren';

  @override
  String get ttsVoiceQueryFailed =>
      'Installierte Stimmen konnten nicht geprüft werden. Bitte versuchen Sie es erneut.';

  @override
  String ttsVoiceInstallFailed(String language) {
    return 'Der Stimmen-Installer konnte nicht geöffnet werden. Öffnen Sie die Text-to-Speech-Einstellungen Ihres Geräts, installieren Sie eine $language-Stimme und versuchen Sie es erneut.';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return 'Öffnen Sie Einstellungen > Bedienungshilfen > Lesen & Sprechen (auf älteren Systemen: Gesprochene Inhalte) > Stimmen und laden Sie eine $language-Stimme herunter. Versuchen Sie es anschließend erneut.';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return 'Öffnen Sie die Text-to-Speech-Einstellungen Ihres Geräts und installieren Sie eine $language-Stimme. Versuchen Sie es anschließend erneut.';
  }

  @override
  String get uiLanguage => 'App Sprache';

  @override
  String get themeMode => 'Design';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Hell';

  @override
  String get themeModeDark => 'Dunkel';

  @override
  String get loading => 'Laden...';

  @override
  String get notSet => 'Nicht gesetzt';

  @override
  String get languagesUpdatedSuccessfully =>
      'Sprachen erfolgreich aktualisiert';

  @override
  String get uiLanguageUpdatedSuccessfully =>
      'App-Sprache erfolgreich aktualisiert';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get registerTitle => 'Registrieren';

  @override
  String get confirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get registerButton => 'Registrieren';

  @override
  String get alreadyHaveAccountLogin => 'Haben Sie bereits ein Konto? Anmelden';

  @override
  String get pleaseSelectLanguage => 'Bitte wählen Sie eine Sprache';

  @override
  String get nativeLanguageHint => 'Welche Sprache sprechen Sie?';

  @override
  String get learningLanguageHint => 'Welche Sprache möchten Sie lernen?';

  @override
  String get loadingLanguagesAccessibility => 'Sprachen werden geladen...';

  @override
  String get newWordsTab => 'Neue Wörter';

  @override
  String get memoriesTab => 'Erinnerungen';

  @override
  String get storiesTab => 'Geschichten';

  @override
  String get settingsTab => 'Einstellungen';

  @override
  String get newWordsTitle => 'Neue Wörter';

  @override
  String get memoriesTitle => 'Erinnerungen';

  @override
  String get storiesTitle => 'Geschichten';

  @override
  String get homeTitle => 'Startseite';

  @override
  String get dailyWordsTitle => 'Tägliche Wörter';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get deleteButton => 'Löschen';

  @override
  String get saveButton => 'Speichern';

  @override
  String get retryButton => 'Wiederholen';

  @override
  String get refreshButton => 'Neue Erklärung';

  @override
  String get refreshListButton => 'Aktualisieren';

  @override
  String get okButton => 'OK';

  @override
  String get confirmButton => 'Bestätigen';

  @override
  String get generateButton => 'Generieren';

  @override
  String get addWordConfirmButton => 'Hinzufügen';

  @override
  String get lookupWordTitle => 'Worterklärung';

  @override
  String get addToMyWordsButton => 'Zu meinen Wörtern hinzufügen';

  @override
  String get addedButton => 'Hinzugefügt';

  @override
  String get closeButton => 'Schließen';

  @override
  String get searchButton => 'Suchen';

  @override
  String get goButton => 'Los';

  @override
  String get errorPrefix => 'Fehler:';

  @override
  String get failedToDeleteWord => 'Fehler beim Löschen des Wortes';

  @override
  String get deleteWordTitle => 'Wort löschen';

  @override
  String get deleteWordConfirmation =>
      'Sind Sie sicher, dass Sie dieses Wort löschen möchten?';

  @override
  String get noWordsYet =>
      'Noch keine Wörter hinzugefügt. Tippen Sie auf +, um Ihr erstes Wort hinzuzufügen!';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter heute fällig',
      one: '1 Wort heute fällig',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => 'Neues Wort hinzufügen';

  @override
  String get quickAddWordAction => 'Wort hinzufügen';

  @override
  String get myStoriesTab => 'Meine Geschichten';

  @override
  String get discoverTab => 'Entdecken';

  @override
  String get favoritesTab => 'Favoriten';

  @override
  String get generateStoriesTooltip => 'Geschichten generieren';

  @override
  String get noStoriesYet =>
      'Noch keine Geschichten. Tippen Sie auf +, um Ihre erste Geschichte zu generieren!';

  @override
  String get noDiscoverStories => 'Noch keine Geschichten zu entdecken.';

  @override
  String get noFavoriteStories =>
      'Noch keine Lieblingsgeschichten. Tippen Sie auf das Herz-Symbol, um Geschichten zu speichern!';

  @override
  String get storyTitle => 'Geschichte';

  @override
  String get shareStoryTooltip => 'Geschichte teilen';

  @override
  String get regenerateWithSameWordsTooltip =>
      'Mit denselben Wörtern regenerieren';

  @override
  String get regenerateStoryTitle => 'Geschichte regenerieren';

  @override
  String get regenerateButton => 'Regenerieren';

  @override
  String get storyCopiedToClipboard =>
      'Geschichte in die Zwischenablage kopiert!';

  @override
  String get generateStoriesTitle => 'Geschichten generieren';

  @override
  String get useRecentVocabularyTitle => 'Aktuellen Wortschatz verwenden';

  @override
  String get useRecentVocabularySubtitle =>
      'Geschichten aus Ihren kürzlich hinzugefügten Wörtern generieren';

  @override
  String get customWordsTitle => 'Benutzerdefinierte Wörter';

  @override
  String get customWordsSubtitle =>
      'Geben Sie Ihre eigenen Wörter für die Geschichte an';

  @override
  String get wordsCommaSeparatedLabel => 'Wörter (durch Kommas getrennt)';

  @override
  String get wordsHintText => 'Abenteuer, Berg, entdecken';

  @override
  String get generatingText => 'Wird generiert...';

  @override
  String get noMemoriesYet => 'Noch keine Erinnerungen';

  @override
  String get startLearningWords =>
      'Beginnen Sie mit dem Lernen von Wörtern, um Ihre verteilten Wiederholungserinnerungen hier zu sehen!';

  @override
  String get failedToLoadMemories => 'Fehler beim Laden der Erinnerungen';

  @override
  String get failedToLoadWords => 'Fehler beim Laden der Wörter';

  @override
  String get noWordsFound => 'Keine Wörter gefunden';

  @override
  String get noWordsOnDate => 'An diesem Datum wurden keine Wörter gelernt.';

  @override
  String get generatedByPrefix => 'Generiert von:';

  @override
  String get unknownModel => 'Unbekannt';

  @override
  String get refreshingText => 'Wird aktualisiert...';

  @override
  String get explanationRefreshedSuccessfully =>
      'Erklärung erfolgreich aktualisiert';

  @override
  String get defaultExplanationUpdated => 'Standarderklärung aktualisiert';

  @override
  String get failedToUpdateDefault =>
      'Fehler beim Aktualisieren der Standardeinstellung';

  @override
  String get newExplanationGenerated => 'Neue Erklärung erfolgreich generiert';

  @override
  String get preferred => 'Bevorzugt';

  @override
  String get setAsPreferred => 'Als bevorzugt festlegen';

  @override
  String get resetToAutoDetect => 'Auf automatische Erkennung zurücksetzen';

  @override
  String get languageResetToAutoDetect =>
      'Sprache auf automatische Erkennung zurückgesetzt';

  @override
  String get autoDetection => 'Automatische Erkennung';

  @override
  String get changeLanguagesTitle => 'Sprachen ändern';

  @override
  String get chooseLanguagesTitle => 'Wähle deine Sprachen';

  @override
  String get loadingLanguagesText => 'Sprachen werden geladen...';

  @override
  String get nativeLanguageLabel => 'Muttersprache';

  @override
  String get learningLanguageLabel => 'Lernsprache';

  @override
  String get usingOfflineLanguageList => 'Offline-Sprachenliste wird verwendet';

  @override
  String get failedToUpdateLanguages =>
      'Fehler beim Aktualisieren der Sprachen:';

  @override
  String get gotNewWordTitle => 'Haben Sie ein neues Wort?';

  @override
  String get enterWordOrPhrase => 'Geben Sie ein Wort oder eine Phrase ein.';

  @override
  String get tooLongMaxCharacters => 'Zu lang -- maximal 100 Zeichen.';

  @override
  String get needsAtLeastOneLetter => 'Benötigt mindestens einen Buchstaben.';

  @override
  String get couldNotAddWord => 'Wort konnte nicht hinzugefügt werden:';

  @override
  String get pleaseEnterEmailOrUsername =>
      'Bitte geben Sie Ihre E-Mail oder Ihren Benutzernamen ein';

  @override
  String get pleaseEnterValidEmail => 'Bitte geben Sie eine gültige E-Mail ein';

  @override
  String get pleaseEnterPassword => 'Bitte geben Sie Ihr Passwort ein';

  @override
  String get loginFailed =>
      'Anmeldung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get unexpectedError => 'Ein unerwarteter Fehler ist aufgetreten:';

  @override
  String get couldNotLoadLanguages =>
      'Sprachen konnten nicht geladen werden. Standardliste wird verwendet.';

  @override
  String get passwordMinLength =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get pleaseSelectBothLanguages =>
      'Bitte wählen Sie sowohl Mutter- als auch Lernsprache aus.';

  @override
  String get registrationFailed =>
      'Registrierung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get errorLoadingStories => 'Fehler beim Laden der Geschichten';

  @override
  String get failedToGenerateStories =>
      'Fehler beim Generieren von Geschichten:';

  @override
  String get pleaseEnterAtLeastOneWord =>
      'Bitte geben Sie mindestens ein Wort ein';

  @override
  String get regenerateStoryDescription =>
      'Dies wird neue Geschichten mit denselben Vokabelwörtern generieren:';

  @override
  String get regenerateStoryWarning =>
      'Dies kann einige Minuten dauern. Fortfahren?';

  @override
  String get failedToRegenerateStories =>
      'Fehler beim Regenerieren von Geschichten:';

  @override
  String get deleteAccount => 'Konto Löschen';

  @override
  String get deleteAccountSubtitle =>
      'Ihr Konto und alle Daten dauerhaft löschen';

  @override
  String get deleteAccountWarning =>
      'Diese Aktion kann nicht rückgängig gemacht werden. Ihr Konto und alle zugehörigen Daten werden dauerhaft gelöscht.';

  @override
  String get deleteAccountDataList => 'Die folgenden Daten werden gelöscht:';

  @override
  String get deleteAccountData => 'Kontoinformationen (E-Mail, Passwort)';

  @override
  String get deleteSettingsData => 'Benutzereinstellungen und Präferenzen';

  @override
  String get deleteVocabularyData => 'Ihre Vokabelwörter und Fortschritt';

  @override
  String get deleteStoriesData => 'Ihre Geschichten und Favoriten';

  @override
  String get deleteLearningProgressData => 'Lernfortschritt und Statistiken';

  @override
  String get deleteAccountFinalWarning =>
      'Diese Aktion ist DAUERHAFT und kann nicht rückgängig gemacht werden!';

  @override
  String get deleteAccountConfirm => 'Konto Löschen';

  @override
  String get deletingAccount => 'Konto wird gelöscht...';

  @override
  String get accountDeletedSuccessfully => 'Konto erfolgreich gelöscht';

  @override
  String get accountDeletionFailed => 'Kontolöschung fehlgeschlagen';

  @override
  String get deleteAccountPasswordPrompt =>
      'Geben Sie Ihr Passwort ein, um die Löschung zu bestätigen.';

  @override
  String get deleteAccountSubscriptionWarning =>
      'Durch das Löschen Ihres Kontos wird ein Abonnement im App Store oder bei Google Play nicht gekündigt. Kündigen Sie es im jeweiligen Store.';

  @override
  String get deleteAccountProfileLoadFailed =>
      'Kontodaten konnten nicht geladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicySubtitle =>
      'Erfahren Sie, wie wir Ihre Informationen sammeln, verwenden und schützen';

  @override
  String get lastUpdated => 'Zuletzt aktualisiert';

  @override
  String get tableOfContents => 'Inhaltsverzeichnis';

  @override
  String get informationWeCollect => 'Informationen, die wir sammeln';

  @override
  String get howWeUseInformation => 'Wie wir Informationen verwenden';

  @override
  String get dataStorageAndSecurity => 'Datenspeicherung und Sicherheit';

  @override
  String get thirdPartyServices => 'Drittanbieterdienste';

  @override
  String get aiContentReports => 'Berichte zu KI-Inhalten';

  @override
  String get yourRights => 'Ihre Rechte';

  @override
  String get contactInformation => 'Kontaktinformationen';

  @override
  String get policyUpdates => 'Richtlinien-Updates';

  @override
  String get informationWeCollectDescription =>
      'Wir sammeln Informationen, die Sie uns direkt bei der Nutzung der New Words Vokabellern-App zur Verfügung stellen.';

  @override
  String get personalInformation => 'Persönliche Informationen';

  @override
  String get emailAddress =>
      'E-Mail-Adresse (für Kontoerstellung und Authentifizierung)';

  @override
  String get passwordEncrypted =>
      'Passwort (verschlüsselt und sicher gespeichert)';

  @override
  String get languagePreferences => 'Mutter- und Lernsprachpräferenzen';

  @override
  String get learningData => 'Lerndaten';

  @override
  String get vocabularyWords => 'Vokabelwörter, die Sie zum Lernen hinzufügen';

  @override
  String get aiGeneratedExplanations =>
      'KI-generierte Erklärungen und Geschichten';

  @override
  String get learningProgress => 'Lernfortschritt und Statistiken';

  @override
  String get storiesAndFavorites =>
      'Geschichten und Favoriten, die Sie erstellen';

  @override
  String get howWeUseInformationDescription =>
      'Wir verwenden die gesammelten Informationen, um unseren Vokabellernservice bereitzustellen, zu warten und zu verbessern.';

  @override
  String get provideAppFunctionality =>
      'Bereitstellung der Kernfunktionen und Features der App';

  @override
  String get generateAIExplanations =>
      'Generierung KI-gestützter Worterklärungen und Geschichten';

  @override
  String get trackLearningProgress =>
      'Verfolgung Ihres Lernfortschritts und Ihrer Vokabelbeherrschung';

  @override
  String get manageUserAccount =>
      'Verwaltung Ihres Benutzerkontos und Ihrer Authentifizierung';

  @override
  String get processSubscriptions =>
      'Verarbeitung von Premium-Abonnements über den Apple App Store';

  @override
  String get dataStorageDescription =>
      'Wir speichern Ihre Daten sowohl lokal auf Ihrem Gerät als auch auf unseren sicheren Servern.';

  @override
  String get localStorage => 'Lokale Speicherung (auf Ihrem Gerät)';

  @override
  String get authenticationTokens =>
      'Authentifizierungs-Token und Sitzungsdaten';

  @override
  String get userPreferences =>
      'Benutzeroberflächeneinstellungen und -präferenzen';

  @override
  String get appSettings => 'App-Konfiguration und Offline-Daten';

  @override
  String get serverStorage => 'Server-Speicherung (verschlüsselt und sicher)';

  @override
  String get accountInformation => 'Kontoinformationen und Benutzerprofil';

  @override
  String get vocabularyAndProgress => 'Vokabelwörter und Lernfortschritt';

  @override
  String get aiGeneratedContent => 'KI-generierte Erklärungen und Geschichten';

  @override
  String get thirdPartyServicesDescription =>
      'Wir verwenden minimale Drittanbieterdienste, um unsere App-Funktionalität bereitzustellen.';

  @override
  String get aiContentReportsDescription =>
      'Wenn Sie bei KI-generierten Inhalten „Melden“ auswählen, öffnet die App eine vorausgefüllte E-Mail in Ihrer Mail-App. Der Entwurf enthält den generierten Text und jede optionale Notiz, die Sie hinzufügen. Nachdem Sie ihn geprüft und auf „Senden“ getippt haben, sendet Ihre Mail-App ihn von Ihrer E-Mail-Adresse an newwords.via.stories@gmail.com. Wir verwenden eingereichte Berichte, um KI-Ausgaben zu prüfen.';

  @override
  String get googlePlayBilling =>
      'Apple App Store: Zur Verarbeitung von Premium-Abonnements (von Apple verwaltet)';

  @override
  String get noAnalyticsTracking =>
      'Wir verwenden keine Analyse-, Werbe- oder Tracking-Dienste, die Ihre persönlichen Informationen sammeln.';

  @override
  String get yourRightsDescription =>
      'Sie haben folgende Rechte in Bezug auf Ihre persönlichen Daten:';

  @override
  String get accessYourData =>
      'Zugriff auf und Einsicht aller Daten, die wir über Sie haben';

  @override
  String get updateYourInformation =>
      'Aktualisierung oder Korrektur Ihrer Kontoinformationen';

  @override
  String get deleteYourAccount =>
      'Dauerhaftes Löschen Ihres Kontos und aller zugehörigen Daten';

  @override
  String get accountDeletionAvailable => 'Kontolöschung verfügbar';

  @override
  String get accountDeletionDescription =>
      'Sie können Ihr Konto und alle Daten über unseren sicheren Löschvorgang dauerhaft löschen.';

  @override
  String get contactInformationDescription =>
      'Wenn Sie Fragen zu dieser Datenschutzerklärung oder unseren Datenpraktiken haben, kontaktieren Sie uns bitte:';

  @override
  String get policyUpdatesDescription =>
      'Wir können diese Datenschutzerklärung von Zeit zu Zeit aktualisieren. Wir werden Benutzer über wesentliche Änderungen informieren, indem wir die neue Datenschutzerklärung in der App veröffentlichen und das Datum \"Zuletzt aktualisiert\" aktualisieren. Die fortgesetzte Nutzung der App nach Änderungen gilt als Zustimmung zur aktualisierten Richtlinie.';

  @override
  String get pronounceWord => 'Wort aussprechen';

  @override
  String get pronounceSentence => 'Satz aussprechen';

  @override
  String get sampleSentences => 'Beispielsätze';

  @override
  String get downloadingUpdate => 'Update wird heruntergeladen...';

  @override
  String get downloadComplete => 'Download abgeschlossen';

  @override
  String get updateFailed => 'Update fehlgeschlagen';

  @override
  String get failedToDownload => 'Update konnte nicht heruntergeladen werden';

  @override
  String get failedToInstall => 'Update konnte nicht installiert werden';

  @override
  String get storyReadAloud => 'Vorlesen';

  @override
  String get storyPausePlayback => 'Pause';

  @override
  String get storyStopPlayback => 'Stopp';

  @override
  String get storyPlaybackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get storyReadAloudUnsupported =>
      'Vorlesen ist auf diesem Gerät nicht verfügbar';

  @override
  String get storyReadAloudNoVoices =>
      'Auf diesem Gerät ist keine Text-to-Speech-Stimme installiert';

  @override
  String get storyReadAloudEmptyStory =>
      'Diese Geschichte enthält keinen Text zum Vorlesen';

  @override
  String get storyReadAloudLanguageMissing =>
      'Für die Sprache dieser Geschichte ist keine Stimme installiert; möglicherweise wird eine andere Stimme verwendet';

  @override
  String get listeningTooltip => 'Hörverständnisübung';

  @override
  String get listeningDictationPrompt =>
      'Hören Sie zu und tippen Sie den ganzen Satz ein';

  @override
  String get listeningClozePrompt =>
      'Hören Sie zu und tippen Sie das fehlende Wort ein';

  @override
  String get listeningInputHint => 'Was haben Sie gehört?';

  @override
  String get listeningPlay => 'Abspielen';

  @override
  String get listeningReplay => 'Erneut abspielen';

  @override
  String get listeningCheck => 'Prüfen';

  @override
  String get listeningShowAnswer => 'Antwort anzeigen';

  @override
  String get listeningRetry => 'Erneut versuchen';

  @override
  String get listeningNext => 'Weiter';

  @override
  String get listeningFinish => 'Fertig';

  @override
  String get listeningOutcomePass => 'Richtig';

  @override
  String get listeningOutcomeNearMiss => 'Fast geschafft';

  @override
  String get listeningOutcomeFail => 'Noch nicht ganz';

  @override
  String get listeningAnswerShown => 'Antwort angezeigt';

  @override
  String get listeningReferenceLabel => 'Referenz';

  @override
  String get listeningUserAnswerLabel => 'Ihre Antwort';

  @override
  String get listeningEmptySet =>
      'Diese Geschichte enthält keinen Satz, der lang genug zum Üben ist';

  @override
  String get listeningUnavailableUnsupported =>
      'Hörverständnisübungen benötigen Text-to-Speech, das dieses Gerät nicht unterstützt';

  @override
  String get listeningUnavailableNoVoices =>
      'Keine Text-to-Speech-Stimme ist installiert; Hörverständnisübungen sind nicht verfügbar';

  @override
  String get listeningUnavailableLanguageMissing =>
      'Für die Sprache dieser Geschichte ist keine Stimme installiert; Hörverständnisübungen sind nicht verfügbar';

  @override
  String get listeningSummaryTitle => 'Set abgeschlossen';

  @override
  String get listeningSummaryScoreLabel => 'Richtig';

  @override
  String get listeningRestart => 'Erneut üben';

  @override
  String get speakingTooltip => 'Sprechübung';

  @override
  String get speakingPrompt => 'Hören Sie zu und sprechen Sie den Satz nach';

  @override
  String get speakingPlay => 'Abspielen';

  @override
  String get speakingReplay => 'Erneut abspielen';

  @override
  String get speakingRecord => 'Aufnehmen';

  @override
  String get speakingStop => 'Stopp';

  @override
  String get speakingRecording => 'Wir hören zu…';

  @override
  String get speakingTranscriptLabel => 'Was erkannt wurde';

  @override
  String get speakingReferenceLabel => 'Satz';

  @override
  String get speakingDiffLabel => 'Ihr Gesagtes im Vergleich zum Satz';

  @override
  String get speakingAccuracyLabel => 'Wortgenauigkeit';

  @override
  String get speakingWordAccuracyNote =>
      'Bewertet die von Ihnen gesagten Wörter, nicht Ihre Aussprache.';

  @override
  String get speakingRetry => 'Erneut sagen';

  @override
  String get speakingNext => 'Weiter';

  @override
  String get speakingFinish => 'Fertig';

  @override
  String get speakingOutcomePass => 'Gut gesagt';

  @override
  String get speakingOutcomeNearMiss => 'Fast geschafft';

  @override
  String get speakingOutcomeFail => 'Noch nicht ganz';

  @override
  String get speakingEmptySet =>
      'Diese Geschichte enthält keinen Satz, der lang genug zum Üben ist';

  @override
  String get speakingUnavailablePlatform =>
      'Sprechübungen sind nur auf Android und iOS verfügbar';

  @override
  String get speakingUnavailableRecognizer =>
      'Auf diesem Gerät ist keine Spracherkennung verfügbar; Sprechübungen sind daher nicht verfügbar';

  @override
  String get speakingUnavailableNoVoice =>
      'Für die Sprache dieser Geschichte ist keine Text-to-Speech-Stimme verfügbar; der Satz kann nicht abgespielt werden';

  @override
  String get speakingUnavailableLocale =>
      'Die Spracherkennung dieses Geräts unterstützt die Sprache dieser Geschichte nicht';

  @override
  String get audioPreparationFailed =>
      'Audio konnte nicht vorbereitet werden. Versuchen Sie es erneut.';

  @override
  String get speakingTryAgain => 'Erneut versuchen';

  @override
  String get speakingPermissionTitle => 'Mikrofonzugriff';

  @override
  String get speakingPermissionRationale =>
      'Sprechübungen zeichnen Sie auf, während Sie den Satz sprechen, und benötigen daher das Mikrofon. Die Erkennung erfolgt durch die Spracherkennung der Plattform, die Audio an den Plattformanbieter senden kann.';

  @override
  String get speakingPermissionAllow => 'Mikrofon erlauben';

  @override
  String get speakingPermissionCancel => 'Jetzt nicht';

  @override
  String get speakingPermissionDenied =>
      'Sprechübungen benötigen Mikrofonzugriff';

  @override
  String get speakingPermissionPermanentlyDenied =>
      'Der Mikrofonzugriff ist für diese App deaktiviert. Öffnen Sie die Einstellungen, erlauben Sie den Zugriff und kehren Sie dann zurück.';

  @override
  String get speakingOpenSettings => 'Einstellungen öffnen';

  @override
  String get speakingErrorNoSpeech =>
      'Nichts gehört. Tippen Sie auf „Aufnehmen“ und sprechen Sie etwas lauter.';

  @override
  String get speakingErrorBusy =>
      'Die Spracherkennung ist beschäftigt. Warten Sie einen Moment und versuchen Sie es erneut.';

  @override
  String get speakingErrorNoMic => 'Das Mikrofon ist derzeit nicht verfügbar.';

  @override
  String get speakingErrorNetwork =>
      'Die Spracherkennung benötigt derzeit eine Netzwerkverbindung.';

  @override
  String get speakingErrorLanguage =>
      'Die Spracherkennung kann die Sprache dieser Geschichte nicht erkennen.';

  @override
  String get speakingErrorOther =>
      'Spracherkennung fehlgeschlagen. Versuchen Sie es erneut.';

  @override
  String get speakingSummaryTitle => 'Set abgeschlossen';

  @override
  String get speakingSummaryScoreLabel => 'Gut gesprochen';

  @override
  String get speakingRestart => 'Erneut üben';

  @override
  String get practiceModeRead => 'Lesen';

  @override
  String get practiceModeListen => 'Hören';

  @override
  String get practiceModeSpeak => 'Sprechen';

  @override
  String practiceModeChanged(String mode) {
    return '$mode-Modus';
  }

  @override
  String get storyAutoRepeat => 'Jeden Satz zweimal wiederholen';

  @override
  String get storyAutoAdvance => 'Zum nächsten Satz fortfahren';

  @override
  String get practiceWordTooltip => 'Dieses Wort üben';

  @override
  String get practiceWordSearching =>
      'Suche nach einer Geschichte mit diesem Wort…';

  @override
  String get practiceWordNoStoryTitle => 'Noch keine Geschichte';

  @override
  String practiceWordNoStoryMessage(String word) {
    return 'Keine Ihrer Geschichten verwendet bisher „$word“. Jetzt eine erstellen?';
  }

  @override
  String get practiceWordGenerating => 'Geschichte wird erstellt…';

  @override
  String get practiceWordGenerateFailed =>
      'Für dieses Wort konnte keine Geschichte erstellt werden';

  @override
  String get subscriptionTitle => 'Abonnement';

  @override
  String get subscriptionSettingsEntry => 'Premium-Abonnement';

  @override
  String get subscriptionPremiumPlan => 'Premium-Tarif';

  @override
  String get subscriptionFreePlan => 'Kostenloser Tarif';

  @override
  String get subscriptionUnlimited => 'Unbegrenzter Wortschatz';

  @override
  String subscriptionExpiresOn(String date) {
    return 'Läuft am $date ab';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count Wörter · für unbegrenzten Wortschatz upgraden';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap Wörter';
  }

  @override
  String get subscriptionMonthly => 'monatlich';

  @override
  String get subscriptionYearly => 'jährlich';

  @override
  String get subscribeButton => 'Abonnieren';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get subscriptionProductsUnavailable =>
      'Abonnementpreise sind vorübergehend nicht verfügbar.';

  @override
  String get subscriptionAutoRenewDisclosure =>
      'Die Zahlung wird bei der Bestätigung über Ihre Apple-ID abgerechnet. Das Abonnement verlängert sich automatisch, sofern die automatische Verlängerung nicht mindestens 24 Stunden vor Ende des aktuellen Zeitraums deaktiviert wird.';

  @override
  String get subscriptionManageCancellation =>
      'Verwalten oder kündigen Sie Ihr Abonnement in den Einstellungen Ihres Apple-ID-Kontos.';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get subscriptionLinkFailed =>
      'Der rechtliche Link konnte nicht geöffnet werden.';

  @override
  String get subscriptionUnavailablePlatform =>
      'Abonnements sind auf dieser Plattform noch nicht verfügbar.';

  @override
  String get subscriptionVerificationFailed =>
      'Dieser Kauf konnte nicht verifiziert werden. Ihr Konto wurde nicht hochgestuft.';

  @override
  String get subscriptionPurchaseFailed =>
      'Der Kauf konnte nicht abgeschlossen werden.';

  @override
  String get subscriptionCancelled => 'Kauf abgebrochen.';

  @override
  String get dontHaveAccountRegister => 'Noch kein Konto? Registrieren';

  @override
  String get pleaseEnterEmail => 'Bitte gib deine E-Mail-Adresse ein';

  @override
  String get pleaseConfirmPassword => 'Bitte bestätige dein Passwort';

  @override
  String get emptyLanguageListFallback =>
      'Leere Sprachliste erhalten, Fallback wird verwendet.';

  @override
  String get registrationSuccessful => 'Registrierung erfolgreich! Willkommen.';

  @override
  String get wordDeletedSuccessfully => 'Wort erfolgreich gelöscht';

  @override
  String get readStatus => 'Gelesen';

  @override
  String get unreadStatus => 'Ungelesen';

  @override
  String moreWords(int count) {
    return '+$count weitere Wörter';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geschichten erfolgreich erstellt!',
      one: '1 Geschichte erfolgreich erstellt!',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription =>
      'Erstelle Lerngeschichten mit Vokabeln in deiner Lernsprache.';

  @override
  String get generateStoriesTip =>
      'Tipp: Verwende 1–10 Wörter für beste Ergebnisse. Mehr Wörter erzeugen mehrere Geschichten.';

  @override
  String get vocabularySharePrefix => 'Vokabeln:';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Geschichten erstellt!',
      one: '1 neue Geschichte erstellt!',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get storyVocabularyWords => 'Vokabeln';

  @override
  String createdAt(String date) {
    return 'Erstellt $date';
  }

  @override
  String readAt(String date) {
    return 'Gelesen $date';
  }

  @override
  String generatedBy(String model) {
    return 'Erstellt von $model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter gelernt',
      one: '1 Wort gelernt',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return 'Version: $version';
  }

  @override
  String get loginRequired => 'Anmeldung erforderlich';

  @override
  String get loginRequiredMessage =>
      'Du musst angemeldet sein, um dein Konto zu löschen. Bitte melde dich zuerst an.';

  @override
  String get reportContent => 'Melden';

  @override
  String get reportContentTitle => 'KI-generierte Inhalte melden';

  @override
  String get reportContentDescription =>
      'Eine vorausgefüllte E-Mail wird geöffnet. Prüfe sie und tippe auf Senden, um die Meldung abzugeben.';

  @override
  String get reportReasonLabel => 'Grund';

  @override
  String get reportReasonOffensive => 'Anstößig';

  @override
  String get reportReasonWrong => 'Falsch oder irreführend';

  @override
  String get reportReasonOther => 'Sonstiges';

  @override
  String get reportNoteLabel => 'Zusätzliche Notiz (optional)';

  @override
  String get reportNoteHint => 'Kontext für das Team hinzufügen';

  @override
  String get reportOpenEmail => 'E-Mail öffnen';

  @override
  String get reportEmailOpened =>
      'Meldungs-E-Mail geöffnet. Tippe auf Senden, um sie abzugeben.';

  @override
  String get reportEmailFailed =>
      'Die E-Mail-App konnte nicht geöffnet werden. Deine Meldung wurde nicht abgegeben.';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';

  @override
  String get googleSignInFailed => 'Google-Anmeldung fehlgeschlagen.';

  @override
  String get googleSignInUnavailable =>
      'Google-Anmeldung ist in diesem Build nicht verfügbar.';

  @override
  String get googleSignInCanceled => 'Google-Anmeldung abgebrochen.';

  @override
  String get verifyEmail => 'E-Mail verifizieren';

  @override
  String get verifyEmailSubtitle =>
      'Sende einen Bestätigungslink an deine E-Mail-Adresse.';

  @override
  String get verificationEmailSent => 'Bestätigungs-E-Mail gesendet.';

  @override
  String get verificationEmailSendFailed =>
      'Bestätigungs-E-Mail konnte nicht gesendet werden.';

  @override
  String get signInWithApple => 'Mit Apple anmelden';

  @override
  String get appleSignInFailed => 'Apple-Anmeldung fehlgeschlagen.';

  @override
  String get appleSignInUnavailable =>
      'Apple-Anmeldung ist in diesem Build nicht verfügbar.';

  @override
  String get appleSignInCanceled => 'Apple-Anmeldung abgebrochen.';

  @override
  String get websiteLabel => 'Website:';
}
