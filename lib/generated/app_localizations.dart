import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @loginScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Login / Register'**
  String get loginScreenTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login Successful'**
  String get loginSuccessful;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @pleaseEnterEmailAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter email and password'**
  String get pleaseEnterEmailAndPassword;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @nativeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Native Language'**
  String get nativeLanguage;

  /// No description provided for @learningLanguage.
  ///
  /// In en, this message translates to:
  /// **'Learning Language'**
  String get learningLanguage;

  /// No description provided for @readAloudVoice.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud Voice'**
  String get readAloudVoice;

  /// No description provided for @readAloudVoiceAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic (best available)'**
  String get readAloudVoiceAutomatic;

  /// No description provided for @readAloudVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No voices available on this device'**
  String get readAloudVoiceUnavailable;

  /// No description provided for @readAloudVoiceNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Needs internet'**
  String get readAloudVoiceNeedsConnection;

  /// No description provided for @ttsVoiceMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice not installed'**
  String get ttsVoiceMissingTitle;

  /// Explains that the learning-language speech voice is missing before offering recovery
  ///
  /// In en, this message translates to:
  /// **'No usable {language} text-to-speech voice is installed. Open the voice installer to download one, then try again.'**
  String ttsVoiceMissingMessage(String language);

  /// No description provided for @ttsVoiceInstallButton.
  ///
  /// In en, this message translates to:
  /// **'Install voice'**
  String get ttsVoiceInstallButton;

  /// No description provided for @ttsVoiceQueryFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check installed voices. Try again.'**
  String get ttsVoiceQueryFailed;

  /// Manual recovery after the Android text-to-speech installer could not be opened
  ///
  /// In en, this message translates to:
  /// **'The voice installer could not be opened. Open your device\'s text-to-speech settings and install a {language} voice, then try again.'**
  String ttsVoiceInstallFailed(String language);

  /// Manual iOS path for installing a missing learning-language speech voice
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Accessibility > Read & Speak (Spoken Content on older systems) > Voices and download a {language} voice, then try again.'**
  String ttsVoiceIosInstructions(String language);

  /// Manual recovery path for platforms without a direct speech-voice installer
  ///
  /// In en, this message translates to:
  /// **'Open your device\'s text-to-speech settings and install a {language} voice, then try again.'**
  String ttsVoiceManualInstructions(String language);

  /// No description provided for @uiLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get uiLanguage;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @languagesUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Languages updated successfully'**
  String get languagesUpdatedSuccessfully;

  /// No description provided for @uiLanguageUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'App language updated successfully'**
  String get uiLanguageUpdatedSuccessfully;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @alreadyHaveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccountLogin;

  /// No description provided for @pleaseSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Please select a language'**
  String get pleaseSelectLanguage;

  /// No description provided for @nativeLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Which language do you speak?'**
  String get nativeLanguageHint;

  /// No description provided for @learningLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Which language do you want to learn?'**
  String get learningLanguageHint;

  /// No description provided for @loadingLanguagesAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Loading languages...'**
  String get loadingLanguagesAccessibility;

  /// No description provided for @newWordsTab.
  ///
  /// In en, this message translates to:
  /// **'New Words'**
  String get newWordsTab;

  /// No description provided for @memoriesTab.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memoriesTab;

  /// No description provided for @storiesTab.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @newWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'New Words'**
  String get newWordsTitle;

  /// No description provided for @memoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memoriesTitle;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @dailyWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Words'**
  String get dailyWordsTitle;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @refreshButton.
  ///
  /// In en, this message translates to:
  /// **'New explanation'**
  String get refreshButton;

  /// No description provided for @refreshListButton.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshListButton;

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @generateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateButton;

  /// No description provided for @addWordConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addWordConfirmButton;

  /// No description provided for @lookupWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Word explanation'**
  String get lookupWordTitle;

  /// No description provided for @addToMyWordsButton.
  ///
  /// In en, this message translates to:
  /// **'Add to my words'**
  String get addToMyWordsButton;

  /// No description provided for @addedButton.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get addedButton;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @goButton.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goButton;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error:'**
  String get errorPrefix;

  /// No description provided for @failedToDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete word'**
  String get failedToDeleteWord;

  /// No description provided for @deleteWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Word'**
  String get deleteWordTitle;

  /// No description provided for @deleteWordConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this word?'**
  String get deleteWordConfirmation;

  /// No description provided for @noWordsYet.
  ///
  /// In en, this message translates to:
  /// **'No words added yet. Tap + to add your first word!'**
  String get noWordsYet;

  /// The number of words due for spaced repetition today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 word due today} other {{count} words due today}}'**
  String wordsDueToday(int count);

  /// No description provided for @addNewWordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add New Word'**
  String get addNewWordTooltip;

  /// Launcher quick action that opens the add-word dialog
  ///
  /// In en, this message translates to:
  /// **'Add Word'**
  String get quickAddWordAction;

  /// No description provided for @myStoriesTab.
  ///
  /// In en, this message translates to:
  /// **'My Stories'**
  String get myStoriesTab;

  /// No description provided for @discoverTab.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTab;

  /// No description provided for @favoritesTab.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTab;

  /// No description provided for @generateStoriesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Generate Stories'**
  String get generateStoriesTooltip;

  /// No description provided for @noStoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No stories yet. Tap + to generate your first story!'**
  String get noStoriesYet;

  /// No description provided for @noDiscoverStories.
  ///
  /// In en, this message translates to:
  /// **'No stories to discover yet.'**
  String get noDiscoverStories;

  /// No description provided for @noFavoriteStories.
  ///
  /// In en, this message translates to:
  /// **'No favorite stories yet. Tap the heart icon to save stories!'**
  String get noFavoriteStories;

  /// No description provided for @storyTitle.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get storyTitle;

  /// No description provided for @shareStoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share story'**
  String get shareStoryTooltip;

  /// No description provided for @regenerateWithSameWordsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Regenerate with same words'**
  String get regenerateWithSameWordsTooltip;

  /// No description provided for @regenerateStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Story'**
  String get regenerateStoryTitle;

  /// No description provided for @regenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerateButton;

  /// No description provided for @storyCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Story copied to clipboard!'**
  String get storyCopiedToClipboard;

  /// No description provided for @generateStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate Stories'**
  String get generateStoriesTitle;

  /// No description provided for @useRecentVocabularyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Recent Vocabulary'**
  String get useRecentVocabularyTitle;

  /// No description provided for @useRecentVocabularySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate stories from your recently added words'**
  String get useRecentVocabularySubtitle;

  /// No description provided for @customWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Words'**
  String get customWordsTitle;

  /// No description provided for @customWordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Specify your own words for the story'**
  String get customWordsSubtitle;

  /// No description provided for @wordsCommaSeparatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Words (comma-separated)'**
  String get wordsCommaSeparatedLabel;

  /// No description provided for @wordsHintText.
  ///
  /// In en, this message translates to:
  /// **'adventure, mountain, discover'**
  String get wordsHintText;

  /// No description provided for @generatingText.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generatingText;

  /// No description provided for @noMemoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No memories yet'**
  String get noMemoriesYet;

  /// No description provided for @startLearningWords.
  ///
  /// In en, this message translates to:
  /// **'Start learning words to see your spaced repetition memories here!'**
  String get startLearningWords;

  /// No description provided for @failedToLoadMemories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load memories'**
  String get failedToLoadMemories;

  /// No description provided for @failedToLoadWords.
  ///
  /// In en, this message translates to:
  /// **'Failed to load words'**
  String get failedToLoadWords;

  /// No description provided for @noWordsFound.
  ///
  /// In en, this message translates to:
  /// **'No words found'**
  String get noWordsFound;

  /// No description provided for @noWordsOnDate.
  ///
  /// In en, this message translates to:
  /// **'No words were learned on this date.'**
  String get noWordsOnDate;

  /// No description provided for @generatedByPrefix.
  ///
  /// In en, this message translates to:
  /// **'Generated by:'**
  String get generatedByPrefix;

  /// No description provided for @unknownModel.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownModel;

  /// No description provided for @refreshingText.
  ///
  /// In en, this message translates to:
  /// **'Refreshing...'**
  String get refreshingText;

  /// No description provided for @explanationRefreshedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Explanation refreshed successfully'**
  String get explanationRefreshedSuccessfully;

  /// No description provided for @defaultExplanationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Default explanation updated'**
  String get defaultExplanationUpdated;

  /// No description provided for @failedToUpdateDefault.
  ///
  /// In en, this message translates to:
  /// **'Failed to update default'**
  String get failedToUpdateDefault;

  /// No description provided for @newExplanationGenerated.
  ///
  /// In en, this message translates to:
  /// **'New explanation generated successfully'**
  String get newExplanationGenerated;

  /// No description provided for @preferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred'**
  String get preferred;

  /// No description provided for @setAsPreferred.
  ///
  /// In en, this message translates to:
  /// **'Set as Preferred'**
  String get setAsPreferred;

  /// No description provided for @resetToAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Reset to Auto-Detect'**
  String get resetToAutoDetect;

  /// No description provided for @languageResetToAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Language reset to auto-detect'**
  String get languageResetToAutoDetect;

  /// No description provided for @autoDetection.
  ///
  /// In en, this message translates to:
  /// **'Auto Detection'**
  String get autoDetection;

  /// No description provided for @changeLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Languages'**
  String get changeLanguagesTitle;

  /// No description provided for @chooseLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Languages'**
  String get chooseLanguagesTitle;

  /// No description provided for @loadingLanguagesText.
  ///
  /// In en, this message translates to:
  /// **'Loading languages...'**
  String get loadingLanguagesText;

  /// No description provided for @nativeLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Native Language'**
  String get nativeLanguageLabel;

  /// No description provided for @learningLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Learning Language'**
  String get learningLanguageLabel;

  /// No description provided for @usingOfflineLanguageList.
  ///
  /// In en, this message translates to:
  /// **'Using offline language list'**
  String get usingOfflineLanguageList;

  /// No description provided for @failedToUpdateLanguages.
  ///
  /// In en, this message translates to:
  /// **'Failed to update languages:'**
  String get failedToUpdateLanguages;

  /// No description provided for @gotNewWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Got a new word?'**
  String get gotNewWordTitle;

  /// No description provided for @enterWordOrPhrase.
  ///
  /// In en, this message translates to:
  /// **'Enter a word or phrase.'**
  String get enterWordOrPhrase;

  /// No description provided for @tooLongMaxCharacters.
  ///
  /// In en, this message translates to:
  /// **'Too long -- 100 characters max.'**
  String get tooLongMaxCharacters;

  /// No description provided for @needsAtLeastOneLetter.
  ///
  /// In en, this message translates to:
  /// **'Needs at least one letter.'**
  String get needsAtLeastOneLetter;

  /// No description provided for @couldNotAddWord.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add word:'**
  String get couldNotAddWord;

  /// No description provided for @pleaseEnterEmailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or username'**
  String get pleaseEnterEmailOrUsername;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailed;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred:'**
  String get unexpectedError;

  /// No description provided for @couldNotLoadLanguages.
  ///
  /// In en, this message translates to:
  /// **'Could not load languages. Using a default list.'**
  String get couldNotLoadLanguages;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pleaseSelectBothLanguages.
  ///
  /// In en, this message translates to:
  /// **'Please select both native and learning languages.'**
  String get pleaseSelectBothLanguages;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registrationFailed;

  /// No description provided for @errorLoadingStories.
  ///
  /// In en, this message translates to:
  /// **'Error loading stories'**
  String get errorLoadingStories;

  /// No description provided for @failedToGenerateStories.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate stories:'**
  String get failedToGenerateStories;

  /// No description provided for @pleaseEnterAtLeastOneWord.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least one word'**
  String get pleaseEnterAtLeastOneWord;

  /// No description provided for @regenerateStoryDescription.
  ///
  /// In en, this message translates to:
  /// **'This will generate new stories using the same vocabulary words:'**
  String get regenerateStoryDescription;

  /// No description provided for @regenerateStoryWarning.
  ///
  /// In en, this message translates to:
  /// **'This may take a few minutes. Continue?'**
  String get regenerateStoryWarning;

  /// No description provided for @failedToRegenerateStories.
  ///
  /// In en, this message translates to:
  /// **'Failed to regenerate stories:'**
  String get failedToRegenerateStories;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and all data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. Your account and all associated data will be permanently deleted.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountDataList.
  ///
  /// In en, this message translates to:
  /// **'The following data will be deleted:'**
  String get deleteAccountDataList;

  /// No description provided for @deleteAccountData.
  ///
  /// In en, this message translates to:
  /// **'Account information (email, password)'**
  String get deleteAccountData;

  /// No description provided for @deleteSettingsData.
  ///
  /// In en, this message translates to:
  /// **'User settings and preferences'**
  String get deleteSettingsData;

  /// No description provided for @deleteVocabularyData.
  ///
  /// In en, this message translates to:
  /// **'Your vocabulary words and progress'**
  String get deleteVocabularyData;

  /// No description provided for @deleteStoriesData.
  ///
  /// In en, this message translates to:
  /// **'Your stories and favorites'**
  String get deleteStoriesData;

  /// No description provided for @deleteLearningProgressData.
  ///
  /// In en, this message translates to:
  /// **'Learning progress and statistics'**
  String get deleteLearningProgressData;

  /// No description provided for @deleteAccountFinalWarning.
  ///
  /// In en, this message translates to:
  /// **'This action is PERMANENT and cannot be reversed!'**
  String get deleteAccountFinalWarning;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountConfirm;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deletingAccount;

  /// No description provided for @accountDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get accountDeletedSuccessfully;

  /// No description provided for @accountDeletionFailed.
  ///
  /// In en, this message translates to:
  /// **'Account deletion failed'**
  String get accountDeletionFailed;

  /// No description provided for @deleteAccountPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm deletion.'**
  String get deleteAccountPasswordPrompt;

  /// No description provided for @deleteAccountSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account does not cancel an App Store or Google Play subscription. Cancel it in the store.'**
  String get deleteAccountSubscriptionWarning;

  /// No description provided for @deleteAccountProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your account details. Please try again.'**
  String get deleteAccountProfileLoadFailed;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn how we collect, use, and protect your information'**
  String get privacyPolicySubtitle;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @tableOfContents.
  ///
  /// In en, this message translates to:
  /// **'Table of Contents'**
  String get tableOfContents;

  /// No description provided for @informationWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Information We Collect'**
  String get informationWeCollect;

  /// No description provided for @howWeUseInformation.
  ///
  /// In en, this message translates to:
  /// **'How We Use Information'**
  String get howWeUseInformation;

  /// No description provided for @dataStorageAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Data Storage and Security'**
  String get dataStorageAndSecurity;

  /// No description provided for @thirdPartyServices.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Services'**
  String get thirdPartyServices;

  /// No description provided for @aiContentReports.
  ///
  /// In en, this message translates to:
  /// **'AI Content Reports'**
  String get aiContentReports;

  /// No description provided for @yourRights.
  ///
  /// In en, this message translates to:
  /// **'Your Rights'**
  String get yourRights;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @policyUpdates.
  ///
  /// In en, this message translates to:
  /// **'Policy Updates'**
  String get policyUpdates;

  /// No description provided for @informationWeCollectDescription.
  ///
  /// In en, this message translates to:
  /// **'We collect information you provide directly to us when using the New Words vocabulary learning app.'**
  String get informationWeCollectDescription;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address (for account creation and authentication)'**
  String get emailAddress;

  /// No description provided for @passwordEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Password (encrypted and securely stored)'**
  String get passwordEncrypted;

  /// No description provided for @languagePreferences.
  ///
  /// In en, this message translates to:
  /// **'Native and learning language preferences'**
  String get languagePreferences;

  /// No description provided for @learningData.
  ///
  /// In en, this message translates to:
  /// **'Learning Data'**
  String get learningData;

  /// No description provided for @vocabularyWords.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary words you add for learning'**
  String get vocabularyWords;

  /// No description provided for @aiGeneratedExplanations.
  ///
  /// In en, this message translates to:
  /// **'AI-generated explanations and stories'**
  String get aiGeneratedExplanations;

  /// No description provided for @learningProgress.
  ///
  /// In en, this message translates to:
  /// **'Learning progress and statistics'**
  String get learningProgress;

  /// No description provided for @storiesAndFavorites.
  ///
  /// In en, this message translates to:
  /// **'Stories and favorites you create'**
  String get storiesAndFavorites;

  /// No description provided for @howWeUseInformationDescription.
  ///
  /// In en, this message translates to:
  /// **'We use the information we collect to provide, maintain, and improve our vocabulary learning service.'**
  String get howWeUseInformationDescription;

  /// No description provided for @provideAppFunctionality.
  ///
  /// In en, this message translates to:
  /// **'Provide core app functionality and features'**
  String get provideAppFunctionality;

  /// No description provided for @generateAIExplanations.
  ///
  /// In en, this message translates to:
  /// **'Generate AI-powered word explanations and stories'**
  String get generateAIExplanations;

  /// No description provided for @trackLearningProgress.
  ///
  /// In en, this message translates to:
  /// **'Track your learning progress and vocabulary mastery'**
  String get trackLearningProgress;

  /// No description provided for @manageUserAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage your user account and authentication'**
  String get manageUserAccount;

  /// No description provided for @processSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Process premium subscriptions through Apple App Store'**
  String get processSubscriptions;

  /// No description provided for @dataStorageDescription.
  ///
  /// In en, this message translates to:
  /// **'We store your data both locally on your device and on our secure servers.'**
  String get dataStorageDescription;

  /// No description provided for @localStorage.
  ///
  /// In en, this message translates to:
  /// **'Local Storage (on your device)'**
  String get localStorage;

  /// No description provided for @authenticationTokens.
  ///
  /// In en, this message translates to:
  /// **'Authentication tokens and session data'**
  String get authenticationTokens;

  /// No description provided for @userPreferences.
  ///
  /// In en, this message translates to:
  /// **'User interface preferences and settings'**
  String get userPreferences;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App configuration and offline data'**
  String get appSettings;

  /// No description provided for @serverStorage.
  ///
  /// In en, this message translates to:
  /// **'Server Storage (encrypted and secure)'**
  String get serverStorage;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information and user profile'**
  String get accountInformation;

  /// No description provided for @vocabularyAndProgress.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary words and learning progress'**
  String get vocabularyAndProgress;

  /// No description provided for @aiGeneratedContent.
  ///
  /// In en, this message translates to:
  /// **'AI-generated explanations and stories'**
  String get aiGeneratedContent;

  /// No description provided for @thirdPartyServicesDescription.
  ///
  /// In en, this message translates to:
  /// **'We use minimal third-party services to provide our app functionality.'**
  String get thirdPartyServicesDescription;

  /// No description provided for @aiContentReportsDescription.
  ///
  /// In en, this message translates to:
  /// **'When you choose Report on AI-generated content, the app opens a pre-filled email in your mail app. The draft includes the generated text and any optional note you add. After you review it and tap Send, your mail app sends it from your email address to newwords.via.stories@gmail.com. We use submitted reports to review AI output.'**
  String get aiContentReportsDescription;

  /// No description provided for @googlePlayBilling.
  ///
  /// In en, this message translates to:
  /// **'Apple App Store: For processing premium subscriptions (handled by Apple)'**
  String get googlePlayBilling;

  /// No description provided for @noAnalyticsTracking.
  ///
  /// In en, this message translates to:
  /// **'We do not use analytics, advertising, or tracking services that collect your personal information.'**
  String get noAnalyticsTracking;

  /// No description provided for @yourRightsDescription.
  ///
  /// In en, this message translates to:
  /// **'You have the following rights regarding your personal data:'**
  String get yourRightsDescription;

  /// No description provided for @accessYourData.
  ///
  /// In en, this message translates to:
  /// **'Access and view all data we have about you'**
  String get accessYourData;

  /// No description provided for @updateYourInformation.
  ///
  /// In en, this message translates to:
  /// **'Update or correct your account information'**
  String get updateYourInformation;

  /// No description provided for @deleteYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete your account and all associated data permanently'**
  String get deleteYourAccount;

  /// No description provided for @accountDeletionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Account Deletion Available'**
  String get accountDeletionAvailable;

  /// No description provided for @accountDeletionDescription.
  ///
  /// In en, this message translates to:
  /// **'You can permanently delete your account and all data through our secure deletion process.'**
  String get accountDeletionDescription;

  /// No description provided for @contactInformationDescription.
  ///
  /// In en, this message translates to:
  /// **'If you have questions about this Privacy Policy or our data practices, please contact us:'**
  String get contactInformationDescription;

  /// No description provided for @policyUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'We may update this Privacy Policy from time to time. We will notify users of any material changes by posting the new Privacy Policy in the app and updating the \"Last Updated\" date. Continued use of the app after changes constitutes acceptance of the updated policy.'**
  String get policyUpdatesDescription;

  /// No description provided for @pronounceWord.
  ///
  /// In en, this message translates to:
  /// **'Pronounce word'**
  String get pronounceWord;

  /// No description provided for @pronounceSentence.
  ///
  /// In en, this message translates to:
  /// **'Pronounce sentence'**
  String get pronounceSentence;

  /// No description provided for @sampleSentences.
  ///
  /// In en, this message translates to:
  /// **'Sample Sentences'**
  String get sampleSentences;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update...'**
  String get downloadingUpdate;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get downloadComplete;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @failedToDownload.
  ///
  /// In en, this message translates to:
  /// **'Failed to download update'**
  String get failedToDownload;

  /// No description provided for @failedToInstall.
  ///
  /// In en, this message translates to:
  /// **'Failed to install update'**
  String get failedToInstall;

  /// No description provided for @storyReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get storyReadAloud;

  /// No description provided for @storyPausePlayback.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get storyPausePlayback;

  /// No description provided for @storyStopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get storyStopPlayback;

  /// No description provided for @storyPlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get storyPlaybackSpeed;

  /// No description provided for @storyReadAloudUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Read aloud is not available on this device'**
  String get storyReadAloudUnsupported;

  /// No description provided for @storyReadAloudNoVoices.
  ///
  /// In en, this message translates to:
  /// **'No text-to-speech voice is installed on this device'**
  String get storyReadAloudNoVoices;

  /// No description provided for @storyReadAloudEmptyStory.
  ///
  /// In en, this message translates to:
  /// **'This story has nothing to read aloud'**
  String get storyReadAloudEmptyStory;

  /// No description provided for @storyReadAloudLanguageMissing.
  ///
  /// In en, this message translates to:
  /// **'No voice is installed for this story\'s language, so another voice may be used'**
  String get storyReadAloudLanguageMissing;

  /// No description provided for @listeningTooltip.
  ///
  /// In en, this message translates to:
  /// **'Listening practice'**
  String get listeningTooltip;

  /// No description provided for @listeningDictationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and type the whole sentence'**
  String get listeningDictationPrompt;

  /// No description provided for @listeningClozePrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and type the missing word'**
  String get listeningClozePrompt;

  /// No description provided for @listeningInputHint.
  ///
  /// In en, this message translates to:
  /// **'What did you hear?'**
  String get listeningInputHint;

  /// No description provided for @listeningPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get listeningPlay;

  /// No description provided for @listeningReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get listeningReplay;

  /// No description provided for @listeningCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get listeningCheck;

  /// No description provided for @listeningShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get listeningShowAnswer;

  /// No description provided for @listeningRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get listeningRetry;

  /// No description provided for @listeningNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get listeningNext;

  /// No description provided for @listeningFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get listeningFinish;

  /// No description provided for @listeningOutcomePass.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get listeningOutcomePass;

  /// No description provided for @listeningOutcomeNearMiss.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get listeningOutcomeNearMiss;

  /// No description provided for @listeningOutcomeFail.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get listeningOutcomeFail;

  /// No description provided for @listeningAnswerShown.
  ///
  /// In en, this message translates to:
  /// **'Answer shown'**
  String get listeningAnswerShown;

  /// No description provided for @listeningReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get listeningReferenceLabel;

  /// No description provided for @listeningUserAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get listeningUserAnswerLabel;

  /// No description provided for @listeningEmptySet.
  ///
  /// In en, this message translates to:
  /// **'This story has no sentence long enough to practise with'**
  String get listeningEmptySet;

  /// No description provided for @listeningUnavailableUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Listening practice needs text-to-speech, which this device does not support'**
  String get listeningUnavailableUnsupported;

  /// No description provided for @listeningUnavailableNoVoices.
  ///
  /// In en, this message translates to:
  /// **'No text-to-speech voice is installed, so listening practice is unavailable'**
  String get listeningUnavailableNoVoices;

  /// No description provided for @listeningUnavailableLanguageMissing.
  ///
  /// In en, this message translates to:
  /// **'No voice is installed for this story\'s language, so listening practice is unavailable'**
  String get listeningUnavailableLanguageMissing;

  /// No description provided for @listeningSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Set complete'**
  String get listeningSummaryTitle;

  /// No description provided for @listeningSummaryScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get listeningSummaryScoreLabel;

  /// No description provided for @listeningRestart.
  ///
  /// In en, this message translates to:
  /// **'Practise again'**
  String get listeningRestart;

  /// No description provided for @speakingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice'**
  String get speakingTooltip;

  /// No description provided for @speakingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen, then say the sentence back'**
  String get speakingPrompt;

  /// No description provided for @speakingPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get speakingPlay;

  /// No description provided for @speakingReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get speakingReplay;

  /// No description provided for @speakingRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get speakingRecord;

  /// No description provided for @speakingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get speakingStop;

  /// No description provided for @speakingRecording.
  ///
  /// In en, this message translates to:
  /// **'Listening to you…'**
  String get speakingRecording;

  /// No description provided for @speakingTranscriptLabel.
  ///
  /// In en, this message translates to:
  /// **'What was heard'**
  String get speakingTranscriptLabel;

  /// No description provided for @speakingReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get speakingReferenceLabel;

  /// No description provided for @speakingDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'What you said compared with the sentence'**
  String get speakingDiffLabel;

  /// No description provided for @speakingAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Word accuracy'**
  String get speakingAccuracyLabel;

  /// No description provided for @speakingWordAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Scores the words you said, not your pronunciation.'**
  String get speakingWordAccuracyNote;

  /// No description provided for @speakingRetry.
  ///
  /// In en, this message translates to:
  /// **'Say it again'**
  String get speakingRetry;

  /// No description provided for @speakingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get speakingNext;

  /// No description provided for @speakingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get speakingFinish;

  /// No description provided for @speakingOutcomePass.
  ///
  /// In en, this message translates to:
  /// **'Well said'**
  String get speakingOutcomePass;

  /// No description provided for @speakingOutcomeNearMiss.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get speakingOutcomeNearMiss;

  /// No description provided for @speakingOutcomeFail.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get speakingOutcomeFail;

  /// No description provided for @speakingEmptySet.
  ///
  /// In en, this message translates to:
  /// **'This story has no sentence long enough to practise with'**
  String get speakingEmptySet;

  /// No description provided for @speakingUnavailablePlatform.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice is available on Android and iOS only'**
  String get speakingUnavailablePlatform;

  /// No description provided for @speakingUnavailableRecognizer.
  ///
  /// In en, this message translates to:
  /// **'No speech recognizer is available on this device, so speaking practice is unavailable'**
  String get speakingUnavailableRecognizer;

  /// No description provided for @speakingUnavailableNoVoice.
  ///
  /// In en, this message translates to:
  /// **'No text-to-speech voice is available for this story\'s language, so the sentence cannot be played'**
  String get speakingUnavailableNoVoice;

  /// No description provided for @speakingUnavailableLocale.
  ///
  /// In en, this message translates to:
  /// **'The speech recognizer on this device does not support this story\'s language'**
  String get speakingUnavailableLocale;

  /// No description provided for @audioPreparationFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio preparation failed. Try again.'**
  String get audioPreparationFailed;

  /// No description provided for @speakingTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get speakingTryAgain;

  /// No description provided for @speakingPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone access'**
  String get speakingPermissionTitle;

  /// No description provided for @speakingPermissionRationale.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice records you while you say the sentence, so it needs the microphone. Recognition is done by the platform speech recognizer, which may send audio to the platform vendor.'**
  String get speakingPermissionRationale;

  /// No description provided for @speakingPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone'**
  String get speakingPermissionAllow;

  /// No description provided for @speakingPermissionCancel.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get speakingPermissionCancel;

  /// No description provided for @speakingPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice needs microphone access'**
  String get speakingPermissionDenied;

  /// No description provided for @speakingPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is turned off for this app. Open settings to allow it, then come back.'**
  String get speakingPermissionPermanentlyDenied;

  /// No description provided for @speakingOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get speakingOpenSettings;

  /// No description provided for @speakingErrorNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Nothing was heard. Tap Record and say the sentence a little louder.'**
  String get speakingErrorNoSpeech;

  /// No description provided for @speakingErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'The speech recognizer is busy. Wait a moment and try again.'**
  String get speakingErrorBusy;

  /// No description provided for @speakingErrorNoMic.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not available right now.'**
  String get speakingErrorNoMic;

  /// No description provided for @speakingErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition needs a network connection right now.'**
  String get speakingErrorNetwork;

  /// No description provided for @speakingErrorLanguage.
  ///
  /// In en, this message translates to:
  /// **'The speech recognizer cannot recognize this story\'s language.'**
  String get speakingErrorLanguage;

  /// No description provided for @speakingErrorOther.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed. Try again.'**
  String get speakingErrorOther;

  /// No description provided for @speakingSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Set complete'**
  String get speakingSummaryTitle;

  /// No description provided for @speakingSummaryScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Said well'**
  String get speakingSummaryScoreLabel;

  /// No description provided for @speakingRestart.
  ///
  /// In en, this message translates to:
  /// **'Practise again'**
  String get speakingRestart;

  /// No description provided for @practiceModeRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get practiceModeRead;

  /// No description provided for @practiceModeListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get practiceModeListen;

  /// No description provided for @practiceModeSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get practiceModeSpeak;

  /// Announced to a screen reader when the practice mode changes
  ///
  /// In en, this message translates to:
  /// **'{mode} mode'**
  String practiceModeChanged(String mode);

  /// No description provided for @storyAutoRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat each sentence twice'**
  String get storyAutoRepeat;

  /// No description provided for @storyAutoAdvance.
  ///
  /// In en, this message translates to:
  /// **'Continue to the next sentence'**
  String get storyAutoAdvance;

  /// No description provided for @practiceWordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Practise this word'**
  String get practiceWordTooltip;

  /// No description provided for @practiceWordSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for a story with this word…'**
  String get practiceWordSearching;

  /// No description provided for @practiceWordNoStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No story yet'**
  String get practiceWordNoStoryTitle;

  /// No description provided for @practiceWordNoStoryMessage.
  ///
  /// In en, this message translates to:
  /// **'None of your stories uses “{word}” yet. Generate one now?'**
  String practiceWordNoStoryMessage(String word);

  /// No description provided for @practiceWordGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating a story…'**
  String get practiceWordGenerating;

  /// No description provided for @practiceWordGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate a story for this word'**
  String get practiceWordGenerateFailed;

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionSettingsEntry.
  ///
  /// In en, this message translates to:
  /// **'Premium subscription'**
  String get subscriptionSettingsEntry;

  /// No description provided for @subscriptionPremiumPlan.
  ///
  /// In en, this message translates to:
  /// **'Premium plan'**
  String get subscriptionPremiumPlan;

  /// No description provided for @subscriptionFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get subscriptionFreePlan;

  /// No description provided for @subscriptionUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited vocabulary'**
  String get subscriptionUnlimited;

  /// No description provided for @subscriptionExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires on {date}'**
  String subscriptionExpiresOn(String date);

  /// No description provided for @subscriptionGrandfatheredWords.
  ///
  /// In en, this message translates to:
  /// **'{count} words · upgrade for unlimited'**
  String subscriptionGrandfatheredWords(int count);

  /// No description provided for @subscriptionWordCount.
  ///
  /// In en, this message translates to:
  /// **'{saved}/{cap} words'**
  String subscriptionWordCount(int saved, int cap);

  /// No description provided for @subscriptionMonthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get subscriptionMonthly;

  /// No description provided for @subscriptionYearly.
  ///
  /// In en, this message translates to:
  /// **'yearly'**
  String get subscriptionYearly;

  /// No description provided for @subscribeButton.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribeButton;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @subscriptionProductsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Subscription prices are temporarily unavailable.'**
  String get subscriptionProductsUnavailable;

  /// No description provided for @subscriptionAutoRenewDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Payment is charged to your Apple ID at confirmation. The subscription renews automatically unless auto-renew is turned off at least 24 hours before the current period ends.'**
  String get subscriptionAutoRenewDisclosure;

  /// No description provided for @subscriptionManageCancellation.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel your subscription in your Apple ID account settings.'**
  String get subscriptionManageCancellation;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @subscriptionLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the legal link.'**
  String get subscriptionLinkFailed;

  /// No description provided for @subscriptionUnavailablePlatform.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are not available on this platform yet.'**
  String get subscriptionUnavailablePlatform;

  /// No description provided for @subscriptionVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not verify this purchase. You were not upgraded.'**
  String get subscriptionVerificationFailed;

  /// No description provided for @subscriptionPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be completed.'**
  String get subscriptionPurchaseFailed;

  /// No description provided for @subscriptionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get subscriptionCancelled;

  /// No description provided for @dontHaveAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get dontHaveAccountRegister;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @emptyLanguageListFallback.
  ///
  /// In en, this message translates to:
  /// **'Empty language list received, using fallback.'**
  String get emptyLanguageListFallback;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Welcome.'**
  String get registrationSuccessful;

  /// No description provided for @wordDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Word deleted successfully'**
  String get wordDeletedSuccessfully;

  /// No description provided for @readStatus.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readStatus;

  /// No description provided for @unreadStatus.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadStatus;

  /// No description provided for @moreWords.
  ///
  /// In en, this message translates to:
  /// **'+{count} more words'**
  String moreWords(int count);

  /// No description provided for @storiesGeneratedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 story generated successfully!} other {{count} stories generated successfully!}}'**
  String storiesGeneratedSuccessfully(int count);

  /// No description provided for @generateStoriesDescription.
  ///
  /// In en, this message translates to:
  /// **'Create learning stories using vocabulary words in your learning language.'**
  String get generateStoriesDescription;

  /// No description provided for @generateStoriesTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Use 1-10 words for best results. More words will create multiple stories.'**
  String get generateStoriesTip;

  /// No description provided for @vocabularySharePrefix.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary:'**
  String get vocabularySharePrefix;

  /// No description provided for @newStoriesGenerated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 new story generated!} other {{count} new stories generated!}}'**
  String newStoriesGenerated(int count);

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @storyVocabularyWords.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary Words'**
  String get storyVocabularyWords;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String createdAt(String date);

  /// No description provided for @readAt.
  ///
  /// In en, this message translates to:
  /// **'Read {date}'**
  String readAt(String date);

  /// No description provided for @generatedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by {model}'**
  String generatedBy(String model);

  /// No description provided for @wordsLearned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 word learned} other {{count} words learned}}'**
  String wordsLearned(int count);

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String versionLabel(String version);

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get loginRequired;

  /// No description provided for @loginRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to delete your account. Please log in first.'**
  String get loginRequiredMessage;

  /// No description provided for @reportContent.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportContent;

  /// No description provided for @reportContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Report AI-generated content'**
  String get reportContentTitle;

  /// No description provided for @reportContentDescription.
  ///
  /// In en, this message translates to:
  /// **'This opens a pre-filled email. Review it and tap Send to submit your report.'**
  String get reportContentDescription;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReasonLabel;

  /// No description provided for @reportReasonOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive'**
  String get reportReasonOffensive;

  /// No description provided for @reportReasonWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong or misleading'**
  String get reportReasonWrong;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional note (optional)'**
  String get reportNoteLabel;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add context for the team'**
  String get reportNoteHint;

  /// No description provided for @reportOpenEmail.
  ///
  /// In en, this message translates to:
  /// **'Open email'**
  String get reportOpenEmail;

  /// No description provided for @reportEmailOpened.
  ///
  /// In en, this message translates to:
  /// **'Report email opened. Tap Send to submit.'**
  String get reportEmailOpened;

  /// No description provided for @reportEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your email app. Your report was not submitted.'**
  String get reportEmailFailed;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed.'**
  String get googleSignInFailed;

  /// No description provided for @googleSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not available in this build.'**
  String get googleSignInUnavailable;

  /// No description provided for @googleSignInCanceled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was canceled.'**
  String get googleSignInCanceled;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmail;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send a verification link to your email address.'**
  String get verifyEmailSubtitle;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get verificationEmailSent;

  /// No description provided for @verificationEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send verification email.'**
  String get verificationEmailSendFailed;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @appleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in failed.'**
  String get appleSignInFailed;

  /// No description provided for @appleSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in is not available in this build.'**
  String get appleSignInUnavailable;

  /// No description provided for @appleSignInCanceled.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in was canceled.'**
  String get appleSignInCanceled;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website:'**
  String get websiteLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
