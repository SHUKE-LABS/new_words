// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loginScreenTitle => 'Login / Register';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get loginSuccessful => 'Login Successful';

  @override
  String get logoutButton => 'Logout';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get pleaseEnterEmailAndPassword => 'Please enter email and password';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get nativeLanguage => 'Native Language';

  @override
  String get learningLanguage => 'Learning Language';

  @override
  String get readAloudVoice => 'Read-aloud Voice';

  @override
  String get readAloudVoiceAutomatic => 'Automatic (best available)';

  @override
  String get readAloudVoiceUnavailable => 'No voices available on this device';

  @override
  String get readAloudVoiceNeedsConnection => 'Needs internet';

  @override
  String get ttsVoiceMissingTitle => 'Voice not installed';

  @override
  String ttsVoiceMissingMessage(String language) {
    return 'No usable $language text-to-speech voice is installed. Open the voice installer to download one, then try again.';
  }

  @override
  String get ttsVoiceInstallButton => 'Install voice';

  @override
  String get ttsVoiceQueryFailed =>
      'We couldn\'t check installed voices. Try again.';

  @override
  String ttsVoiceInstallFailed(String language) {
    return 'The voice installer could not be opened. Open your device\'s text-to-speech settings and install a $language voice, then try again.';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return 'Open Settings > Accessibility > Read & Speak (Spoken Content on older systems) > Voices and download a $language voice, then try again.';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return 'Open your device\'s text-to-speech settings and install a $language voice, then try again.';
  }

  @override
  String get uiLanguage => 'App Language';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get loading => 'Loading...';

  @override
  String get notSet => 'Not set';

  @override
  String get languagesUpdatedSuccessfully => 'Languages updated successfully';

  @override
  String get uiLanguageUpdatedSuccessfully =>
      'App language updated successfully';

  @override
  String get loginTitle => 'Login';

  @override
  String get registerTitle => 'Register';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get registerButton => 'Register';

  @override
  String get alreadyHaveAccountLogin => 'Already have an account? Login';

  @override
  String get pleaseSelectLanguage => 'Please select a language';

  @override
  String get nativeLanguageHint => 'Which language do you speak?';

  @override
  String get learningLanguageHint => 'Which language do you want to learn?';

  @override
  String get loadingLanguagesAccessibility => 'Loading languages...';

  @override
  String get newWordsTab => 'New Words';

  @override
  String get memoriesTab => 'Memories';

  @override
  String get storiesTab => 'Stories';

  @override
  String get settingsTab => 'Settings';

  @override
  String get newWordsTitle => 'New Words';

  @override
  String get memoriesTitle => 'Memories';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get homeTitle => 'Home';

  @override
  String get dailyWordsTitle => 'Daily Words';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get saveButton => 'Save';

  @override
  String get retryButton => 'Retry';

  @override
  String get refreshButton => 'New explanation';

  @override
  String get refreshListButton => 'Refresh';

  @override
  String get okButton => 'OK';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get generateButton => 'Generate';

  @override
  String get addWordConfirmButton => 'Add';

  @override
  String get lookupWordTitle => 'Word explanation';

  @override
  String get addToMyWordsButton => 'Add to my words';

  @override
  String get addedButton => 'Added';

  @override
  String get closeButton => 'Close';

  @override
  String get searchButton => 'Search';

  @override
  String get goButton => 'Go';

  @override
  String get errorPrefix => 'Error:';

  @override
  String get failedToDeleteWord => 'Failed to delete word';

  @override
  String get deleteWordTitle => 'Delete Word';

  @override
  String get deleteWordConfirmation =>
      'Are you sure you want to delete this word?';

  @override
  String get noWordsYet => 'No words added yet. Tap + to add your first word!';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words due today',
      one: '1 word due today',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => 'Add New Word';

  @override
  String get quickAddWordAction => 'Add Word';

  @override
  String get myStoriesTab => 'My Stories';

  @override
  String get discoverTab => 'Discover';

  @override
  String get favoritesTab => 'Favorites';

  @override
  String get generateStoriesTooltip => 'Generate Stories';

  @override
  String get noStoriesYet =>
      'No stories yet. Tap + to generate your first story!';

  @override
  String get noDiscoverStories => 'No stories to discover yet.';

  @override
  String get noFavoriteStories =>
      'No favorite stories yet. Tap the heart icon to save stories!';

  @override
  String get storyTitle => 'Story';

  @override
  String get shareStoryTooltip => 'Share story';

  @override
  String get regenerateWithSameWordsTooltip => 'Regenerate with same words';

  @override
  String get regenerateStoryTitle => 'Regenerate Story';

  @override
  String get regenerateButton => 'Regenerate';

  @override
  String get storyCopiedToClipboard => 'Story copied to clipboard!';

  @override
  String get generateStoriesTitle => 'Generate Stories';

  @override
  String get useRecentVocabularyTitle => 'Use Recent Vocabulary';

  @override
  String get useRecentVocabularySubtitle =>
      'Generate stories from your recently added words';

  @override
  String get customWordsTitle => 'Custom Words';

  @override
  String get customWordsSubtitle => 'Specify your own words for the story';

  @override
  String get wordsCommaSeparatedLabel => 'Words (comma-separated)';

  @override
  String get wordsHintText => 'adventure, mountain, discover';

  @override
  String get generatingText => 'Generating...';

  @override
  String get noMemoriesYet => 'No memories yet';

  @override
  String get startLearningWords =>
      'Start learning words to see your spaced repetition memories here!';

  @override
  String get failedToLoadMemories => 'Failed to load memories';

  @override
  String get failedToLoadWords => 'Failed to load words';

  @override
  String get noWordsFound => 'No words found';

  @override
  String get noWordsOnDate => 'No words were learned on this date.';

  @override
  String get generatedByPrefix => 'Generated by:';

  @override
  String get unknownModel => 'Unknown';

  @override
  String get refreshingText => 'Refreshing...';

  @override
  String get explanationRefreshedSuccessfully =>
      'Explanation refreshed successfully';

  @override
  String get defaultExplanationUpdated => 'Default explanation updated';

  @override
  String get failedToUpdateDefault => 'Failed to update default';

  @override
  String get newExplanationGenerated =>
      'New explanation generated successfully';

  @override
  String get preferred => 'Preferred';

  @override
  String get setAsPreferred => 'Set as Preferred';

  @override
  String get resetToAutoDetect => 'Reset to Auto-Detect';

  @override
  String get languageResetToAutoDetect => 'Language reset to auto-detect';

  @override
  String get autoDetection => 'Auto Detection';

  @override
  String get changeLanguagesTitle => 'Change Languages';

  @override
  String get chooseLanguagesTitle => 'Choose Your Languages';

  @override
  String get loadingLanguagesText => 'Loading languages...';

  @override
  String get nativeLanguageLabel => 'Native Language';

  @override
  String get learningLanguageLabel => 'Learning Language';

  @override
  String get usingOfflineLanguageList => 'Using offline language list';

  @override
  String get failedToUpdateLanguages => 'Failed to update languages:';

  @override
  String get gotNewWordTitle => 'Got a new word?';

  @override
  String get enterWordOrPhrase => 'Enter a word or phrase.';

  @override
  String get tooLongMaxCharacters => 'Too long -- 100 characters max.';

  @override
  String get needsAtLeastOneLetter => 'Needs at least one letter.';

  @override
  String get couldNotAddWord => 'Couldn\'t add word:';

  @override
  String get pleaseEnterEmailOrUsername =>
      'Please enter your email or username';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get loginFailed => 'Login failed. Please try again.';

  @override
  String get unexpectedError => 'An unexpected error occurred:';

  @override
  String get couldNotLoadLanguages =>
      'Could not load languages. Using a default list.';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pleaseSelectBothLanguages =>
      'Please select both native and learning languages.';

  @override
  String get registrationFailed => 'Registration failed. Please try again.';

  @override
  String get errorLoadingStories => 'Error loading stories';

  @override
  String get failedToGenerateStories => 'Failed to generate stories:';

  @override
  String get pleaseEnterAtLeastOneWord => 'Please enter at least one word';

  @override
  String get regenerateStoryDescription =>
      'This will generate new stories using the same vocabulary words:';

  @override
  String get regenerateStoryWarning => 'This may take a few minutes. Continue?';

  @override
  String get failedToRegenerateStories => 'Failed to regenerate stories:';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and all data';

  @override
  String get deleteAccountWarning =>
      'This action cannot be undone. Your account and all associated data will be permanently deleted.';

  @override
  String get deleteAccountDataList => 'The following data will be deleted:';

  @override
  String get deleteAccountData => 'Account information (email, password)';

  @override
  String get deleteSettingsData => 'User settings and preferences';

  @override
  String get deleteVocabularyData => 'Your vocabulary words and progress';

  @override
  String get deleteStoriesData => 'Your stories and favorites';

  @override
  String get deleteLearningProgressData => 'Learning progress and statistics';

  @override
  String get deleteAccountFinalWarning =>
      'This action is PERMANENT and cannot be reversed!';

  @override
  String get deleteAccountConfirm => 'Delete Account';

  @override
  String get deletingAccount => 'Deleting account...';

  @override
  String get accountDeletedSuccessfully => 'Account deleted successfully';

  @override
  String get accountDeletionFailed => 'Account deletion failed';

  @override
  String get deleteAccountPasswordPrompt =>
      'Enter your password to confirm deletion.';

  @override
  String get deleteAccountSubscriptionWarning =>
      'Deleting your account does not cancel an App Store or Google Play subscription. Cancel it in the store.';

  @override
  String get deleteAccountProfileLoadFailed =>
      'Could not load your account details. Please try again.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle =>
      'Learn how we collect, use, and protect your information';

  @override
  String get lastUpdated => 'Last Updated';

  @override
  String get tableOfContents => 'Table of Contents';

  @override
  String get informationWeCollect => 'Information We Collect';

  @override
  String get howWeUseInformation => 'How We Use Information';

  @override
  String get dataStorageAndSecurity => 'Data Storage and Security';

  @override
  String get thirdPartyServices => 'Third-Party Services';

  @override
  String get aiContentReports => 'AI Content Reports';

  @override
  String get yourRights => 'Your Rights';

  @override
  String get contactInformation => 'Contact Information';

  @override
  String get policyUpdates => 'Policy Updates';

  @override
  String get informationWeCollectDescription =>
      'We collect information you provide directly to us when using the New Words vocabulary learning app.';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get emailAddress =>
      'Email address (for account creation and authentication)';

  @override
  String get passwordEncrypted => 'Password (encrypted and securely stored)';

  @override
  String get languagePreferences => 'Native and learning language preferences';

  @override
  String get learningData => 'Learning Data';

  @override
  String get vocabularyWords => 'Vocabulary words you add for learning';

  @override
  String get aiGeneratedExplanations => 'AI-generated explanations and stories';

  @override
  String get learningProgress => 'Learning progress and statistics';

  @override
  String get storiesAndFavorites => 'Stories and favorites you create';

  @override
  String get howWeUseInformationDescription =>
      'We use the information we collect to provide, maintain, and improve our vocabulary learning service.';

  @override
  String get provideAppFunctionality =>
      'Provide core app functionality and features';

  @override
  String get generateAIExplanations =>
      'Generate AI-powered word explanations and stories';

  @override
  String get trackLearningProgress =>
      'Track your learning progress and vocabulary mastery';

  @override
  String get manageUserAccount => 'Manage your user account and authentication';

  @override
  String get processSubscriptions =>
      'Process premium subscriptions through Apple App Store';

  @override
  String get dataStorageDescription =>
      'We store your data both locally on your device and on our secure servers.';

  @override
  String get localStorage => 'Local Storage (on your device)';

  @override
  String get authenticationTokens => 'Authentication tokens and session data';

  @override
  String get userPreferences => 'User interface preferences and settings';

  @override
  String get appSettings => 'App configuration and offline data';

  @override
  String get serverStorage => 'Server Storage (encrypted and secure)';

  @override
  String get accountInformation => 'Account information and user profile';

  @override
  String get vocabularyAndProgress => 'Vocabulary words and learning progress';

  @override
  String get aiGeneratedContent => 'AI-generated explanations and stories';

  @override
  String get thirdPartyServicesDescription =>
      'We use minimal third-party services to provide our app functionality.';

  @override
  String get aiContentReportsDescription =>
      'When you choose Report on AI-generated content, the app opens a pre-filled email in your mail app. The draft includes the generated text and any optional note you add. After you review it and tap Send, your mail app sends it from your email address to newwords.via.stories@gmail.com. We use submitted reports to review AI output.';

  @override
  String get googlePlayBilling =>
      'Apple App Store: For processing premium subscriptions (handled by Apple)';

  @override
  String get noAnalyticsTracking =>
      'We do not use analytics, advertising, or tracking services that collect your personal information.';

  @override
  String get yourRightsDescription =>
      'You have the following rights regarding your personal data:';

  @override
  String get accessYourData => 'Access and view all data we have about you';

  @override
  String get updateYourInformation =>
      'Update or correct your account information';

  @override
  String get deleteYourAccount =>
      'Delete your account and all associated data permanently';

  @override
  String get accountDeletionAvailable => 'Account Deletion Available';

  @override
  String get accountDeletionDescription =>
      'You can permanently delete your account and all data through our secure deletion process.';

  @override
  String get contactInformationDescription =>
      'If you have questions about this Privacy Policy or our data practices, please contact us:';

  @override
  String get policyUpdatesDescription =>
      'We may update this Privacy Policy from time to time. We will notify users of any material changes by posting the new Privacy Policy in the app and updating the \"Last Updated\" date. Continued use of the app after changes constitutes acceptance of the updated policy.';

  @override
  String get pronounceWord => 'Pronounce word';

  @override
  String get pronounceSentence => 'Pronounce sentence';

  @override
  String get sampleSentences => 'Sample Sentences';

  @override
  String get downloadingUpdate => 'Downloading update...';

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get failedToDownload => 'Failed to download update';

  @override
  String get failedToInstall => 'Failed to install update';

  @override
  String get storyReadAloud => 'Read aloud';

  @override
  String get storyPausePlayback => 'Pause';

  @override
  String get storyStopPlayback => 'Stop';

  @override
  String get storyPlaybackSpeed => 'Playback speed';

  @override
  String get storyReadAloudUnsupported =>
      'Read aloud is not available on this device';

  @override
  String get storyReadAloudNoVoices =>
      'No text-to-speech voice is installed on this device';

  @override
  String get storyReadAloudEmptyStory => 'This story has nothing to read aloud';

  @override
  String get storyReadAloudLanguageMissing =>
      'No voice is installed for this story\'s language, so another voice may be used';

  @override
  String get listeningTooltip => 'Listening practice';

  @override
  String get listeningDictationPrompt => 'Listen and type the whole sentence';

  @override
  String get listeningClozePrompt => 'Listen and type the missing word';

  @override
  String get listeningInputHint => 'What did you hear?';

  @override
  String get listeningPlay => 'Play';

  @override
  String get listeningReplay => 'Replay';

  @override
  String get listeningCheck => 'Check';

  @override
  String get listeningShowAnswer => 'Show answer';

  @override
  String get listeningRetry => 'Retry';

  @override
  String get listeningNext => 'Next';

  @override
  String get listeningFinish => 'Finish';

  @override
  String get listeningOutcomePass => 'Correct';

  @override
  String get listeningOutcomeNearMiss => 'Almost there';

  @override
  String get listeningOutcomeFail => 'Not quite';

  @override
  String get listeningAnswerShown => 'Answer shown';

  @override
  String get listeningReferenceLabel => 'Reference';

  @override
  String get listeningUserAnswerLabel => 'Your answer';

  @override
  String get listeningEmptySet =>
      'This story has no sentence long enough to practise with';

  @override
  String get listeningUnavailableUnsupported =>
      'Listening practice needs text-to-speech, which this device does not support';

  @override
  String get listeningUnavailableNoVoices =>
      'No text-to-speech voice is installed, so listening practice is unavailable';

  @override
  String get listeningUnavailableLanguageMissing =>
      'No voice is installed for this story\'s language, so listening practice is unavailable';

  @override
  String get listeningSummaryTitle => 'Set complete';

  @override
  String get listeningSummaryScoreLabel => 'Correct';

  @override
  String get listeningRestart => 'Practise again';

  @override
  String get speakingTooltip => 'Speaking practice';

  @override
  String get speakingPrompt => 'Listen, then say the sentence back';

  @override
  String get speakingPlay => 'Play';

  @override
  String get speakingReplay => 'Replay';

  @override
  String get speakingRecord => 'Record';

  @override
  String get speakingStop => 'Stop';

  @override
  String get speakingRecording => 'Listening to you…';

  @override
  String get speakingTranscriptLabel => 'What was heard';

  @override
  String get speakingReferenceLabel => 'Sentence';

  @override
  String get speakingDiffLabel => 'What you said compared with the sentence';

  @override
  String get speakingAccuracyLabel => 'Word accuracy';

  @override
  String get speakingWordAccuracyNote =>
      'Scores the words you said, not your pronunciation.';

  @override
  String get speakingRetry => 'Say it again';

  @override
  String get speakingNext => 'Next';

  @override
  String get speakingFinish => 'Finish';

  @override
  String get speakingOutcomePass => 'Well said';

  @override
  String get speakingOutcomeNearMiss => 'Almost there';

  @override
  String get speakingOutcomeFail => 'Not quite';

  @override
  String get speakingEmptySet =>
      'This story has no sentence long enough to practise with';

  @override
  String get speakingUnavailablePlatform =>
      'Speaking practice is available on Android and iOS only';

  @override
  String get speakingUnavailableRecognizer =>
      'No speech recognizer is available on this device, so speaking practice is unavailable';

  @override
  String get speakingUnavailableNoVoice =>
      'No text-to-speech voice is available for this story\'s language, so the sentence cannot be played';

  @override
  String get speakingUnavailableLocale =>
      'The speech recognizer on this device does not support this story\'s language';

  @override
  String get audioPreparationFailed => 'Audio preparation failed. Try again.';

  @override
  String get speakingTryAgain => 'Try again';

  @override
  String get speakingPermissionTitle => 'Microphone access';

  @override
  String get speakingPermissionRationale =>
      'Speaking practice records you while you say the sentence, so it needs the microphone. Recognition is done by the platform speech recognizer, which may send audio to the platform vendor.';

  @override
  String get speakingPermissionAllow => 'Allow microphone';

  @override
  String get speakingPermissionCancel => 'Not now';

  @override
  String get speakingPermissionDenied =>
      'Speaking practice needs microphone access';

  @override
  String get speakingPermissionPermanentlyDenied =>
      'Microphone access is turned off for this app. Open settings to allow it, then come back.';

  @override
  String get speakingOpenSettings => 'Open settings';

  @override
  String get speakingErrorNoSpeech =>
      'Nothing was heard. Tap Record and say the sentence a little louder.';

  @override
  String get speakingErrorBusy =>
      'The speech recognizer is busy. Wait a moment and try again.';

  @override
  String get speakingErrorNoMic => 'The microphone is not available right now.';

  @override
  String get speakingErrorNetwork =>
      'Speech recognition needs a network connection right now.';

  @override
  String get speakingErrorLanguage =>
      'The speech recognizer cannot recognize this story\'s language.';

  @override
  String get speakingErrorOther => 'Speech recognition failed. Try again.';

  @override
  String get speakingSummaryTitle => 'Set complete';

  @override
  String get speakingSummaryScoreLabel => 'Said well';

  @override
  String get speakingRestart => 'Practise again';

  @override
  String get practiceModeRead => 'Read';

  @override
  String get practiceModeListen => 'Listen';

  @override
  String get practiceModeSpeak => 'Speak';

  @override
  String practiceModeChanged(String mode) {
    return '$mode mode';
  }

  @override
  String get storyAutoRepeat => 'Repeat each sentence twice';

  @override
  String get storyAutoAdvance => 'Continue to the next sentence';

  @override
  String get practiceWordTooltip => 'Practise this word';

  @override
  String get practiceWordSearching => 'Looking for a story with this word…';

  @override
  String get practiceWordNoStoryTitle => 'No story yet';

  @override
  String practiceWordNoStoryMessage(String word) {
    return 'None of your stories uses “$word” yet. Generate one now?';
  }

  @override
  String get practiceWordGenerating => 'Generating a story…';

  @override
  String get practiceWordGenerateFailed =>
      'Could not generate a story for this word';

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String get subscriptionSettingsEntry => 'Premium subscription';

  @override
  String get subscriptionPremiumPlan => 'Premium plan';

  @override
  String get subscriptionFreePlan => 'Free plan';

  @override
  String get subscriptionUnlimited => 'Unlimited vocabulary';

  @override
  String subscriptionExpiresOn(String date) {
    return 'Expires on $date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count words · upgrade for unlimited';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap words';
  }

  @override
  String get subscriptionMonthly => 'monthly';

  @override
  String get subscriptionYearly => 'yearly';

  @override
  String get subscribeButton => 'Subscribe';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get subscriptionProductsUnavailable =>
      'Subscription prices are temporarily unavailable.';

  @override
  String get subscriptionAutoRenewDisclosure =>
      'Payment is charged to your Apple ID at confirmation. The subscription renews automatically unless auto-renew is turned off at least 24 hours before the current period ends.';

  @override
  String get subscriptionManageCancellation =>
      'Manage or cancel your subscription in your Apple ID account settings.';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get subscriptionLinkFailed => 'Could not open the legal link.';

  @override
  String get subscriptionUnavailablePlatform =>
      'Subscriptions are not available on this platform yet.';

  @override
  String get subscriptionVerificationFailed =>
      'We could not verify this purchase. You were not upgraded.';

  @override
  String get subscriptionPurchaseFailed =>
      'The purchase could not be completed.';

  @override
  String get subscriptionCancelled => 'Purchase cancelled.';

  @override
  String get dontHaveAccountRegister => 'Don\'t have an account? Register';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get emptyLanguageListFallback =>
      'Empty language list received, using fallback.';

  @override
  String get registrationSuccessful => 'Registration successful! Welcome.';

  @override
  String get wordDeletedSuccessfully => 'Word deleted successfully';

  @override
  String get readStatus => 'Read';

  @override
  String get unreadStatus => 'Unread';

  @override
  String moreWords(int count) {
    return '+$count more words';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories generated successfully!',
      one: '1 story generated successfully!',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription =>
      'Create learning stories using vocabulary words in your learning language.';

  @override
  String get generateStoriesTip =>
      'Tip: Use 1-10 words for best results. More words will create multiple stories.';

  @override
  String get vocabularySharePrefix => 'Vocabulary:';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new stories generated!',
      one: '1 new story generated!',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get storyVocabularyWords => 'Vocabulary Words';

  @override
  String createdAt(String date) {
    return 'Created $date';
  }

  @override
  String readAt(String date) {
    return 'Read $date';
  }

  @override
  String generatedBy(String model) {
    return 'Generated by $model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words learned',
      one: '1 word learned',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return 'Version: $version';
  }

  @override
  String get loginRequired => 'Login Required';

  @override
  String get loginRequiredMessage =>
      'You must be logged in to delete your account. Please log in first.';

  @override
  String get reportContent => 'Report';

  @override
  String get reportContentTitle => 'Report AI-generated content';

  @override
  String get reportContentDescription =>
      'This opens a pre-filled email. Review it and tap Send to submit your report.';

  @override
  String get reportReasonLabel => 'Reason';

  @override
  String get reportReasonOffensive => 'Offensive';

  @override
  String get reportReasonWrong => 'Wrong or misleading';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteLabel => 'Additional note (optional)';

  @override
  String get reportNoteHint => 'Add context for the team';

  @override
  String get reportOpenEmail => 'Open email';

  @override
  String get reportEmailOpened => 'Report email opened. Tap Send to submit.';

  @override
  String get reportEmailFailed =>
      'Could not open your email app. Your report was not submitted.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleSignInFailed => 'Google sign-in failed.';

  @override
  String get googleSignInUnavailable =>
      'Google sign-in is not available in this build.';

  @override
  String get googleSignInCanceled => 'Google sign-in was canceled.';

  @override
  String get verifyEmail => 'Verify email';

  @override
  String get verifyEmailSubtitle =>
      'Send a verification link to your email address.';

  @override
  String get verificationEmailSent => 'Verification email sent.';

  @override
  String get verificationEmailSendFailed =>
      'Could not send verification email.';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get appleSignInFailed => 'Apple sign-in failed.';

  @override
  String get appleSignInUnavailable =>
      'Apple sign-in is not available in this build.';

  @override
  String get appleSignInCanceled => 'Apple sign-in was canceled.';

  @override
  String get websiteLabel => 'Website:';
}
