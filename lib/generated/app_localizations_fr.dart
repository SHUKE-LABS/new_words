// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get loginScreenTitle => 'Connexion / S\'inscrire';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginSuccessful => 'Connexion réussie';

  @override
  String get logoutButton => 'Se déconnecter';

  @override
  String get invalidCredentials => 'Identifiants invalides';

  @override
  String get anErrorOccurred => 'Une erreur s\'est produite';

  @override
  String get pleaseEnterEmailAndPassword =>
      'Veuillez saisir votre email et mot de passe';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get nativeLanguage => 'Langue maternelle';

  @override
  String get learningLanguage => 'Langue d\'apprentissage';

  @override
  String get readAloudVoice => 'Voix de lecture';

  @override
  String get readAloudVoiceAutomatic => 'Automatique (meilleure disponible)';

  @override
  String get readAloudVoiceUnavailable =>
      'Aucune voix disponible sur cet appareil';

  @override
  String get readAloudVoiceNeedsConnection => 'Nécessite Internet';

  @override
  String get ttsVoiceMissingTitle => 'Voix non installée';

  @override
  String ttsVoiceMissingMessage(String language) {
    return 'Aucune voix de synthèse vocale utilisable n\'est installée pour $language. Ouvrez l\'installateur de voix pour en télécharger une, puis réessayez.';
  }

  @override
  String get ttsVoiceInstallButton => 'Installer la voix';

  @override
  String get ttsVoiceQueryFailed =>
      'Impossible de vérifier les voix installées. Réessayez.';

  @override
  String ttsVoiceInstallFailed(String language) {
    return 'Impossible d\'ouvrir l\'installateur de voix. Ouvrez les réglages de synthèse vocale de l\'appareil, installez une voix pour $language, puis réessayez.';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return 'Ouvrez Réglages > Accessibilité > Énoncé et contenu énoncé (Contenu énoncé sur les anciens systèmes) > Voix, téléchargez une voix pour $language, puis réessayez.';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return 'Ouvrez les réglages de synthèse vocale de l\'appareil, installez une voix pour $language, puis réessayez.';
  }

  @override
  String get uiLanguage => 'Langue de l\'App';

  @override
  String get themeMode => 'Thème';

  @override
  String get themeModeSystem => 'Système';

  @override
  String get themeModeLight => 'Clair';

  @override
  String get themeModeDark => 'Sombre';

  @override
  String get loading => 'Chargement...';

  @override
  String get notSet => 'Non défini';

  @override
  String get languagesUpdatedSuccessfully => 'Langues mises à jour avec succès';

  @override
  String get uiLanguageUpdatedSuccessfully =>
      'Langue de l\'app mise à jour avec succès';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get registerTitle => 'S\'inscrire';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get registerButton => 'S\'inscrire';

  @override
  String get alreadyHaveAccountLogin =>
      'Vous avez déjà un compte ? Connectez-vous';

  @override
  String get pleaseSelectLanguage => 'Veuillez sélectionner une langue';

  @override
  String get nativeLanguageHint => 'Quelle langue parlez-vous ?';

  @override
  String get learningLanguageHint => 'Quelle langue voulez-vous apprendre ?';

  @override
  String get loadingLanguagesAccessibility => 'Chargement des langues...';

  @override
  String get newWordsTab => 'Nouveaux Mots';

  @override
  String get memoriesTab => 'Mémoires';

  @override
  String get storiesTab => 'Histoires';

  @override
  String get settingsTab => 'Paramètres';

  @override
  String get newWordsTitle => 'Nouveaux Mots';

  @override
  String get memoriesTitle => 'Mémoires';

  @override
  String get storiesTitle => 'Histoires';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get dailyWordsTitle => 'Mots du jour';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String get saveButton => 'Enregistrer';

  @override
  String get retryButton => 'Réessayer';

  @override
  String get refreshButton => 'Nouvelle explication';

  @override
  String get refreshListButton => 'Actualiser';

  @override
  String get okButton => 'OK';

  @override
  String get confirmButton => 'Confirmer';

  @override
  String get generateButton => 'Générer';

  @override
  String get addWordConfirmButton => 'Ajouter';

  @override
  String get lookupWordTitle => 'Explication du mot';

  @override
  String get addToMyWordsButton => 'Ajouter à mes mots';

  @override
  String get addedButton => 'Ajouté';

  @override
  String get closeButton => 'Fermer';

  @override
  String get searchButton => 'Rechercher';

  @override
  String get goButton => 'Aller';

  @override
  String get errorPrefix => 'Erreur :';

  @override
  String get failedToDeleteWord => 'Échec de la suppression du mot';

  @override
  String get deleteWordTitle => 'Supprimer le mot';

  @override
  String get deleteWordConfirmation =>
      'Êtes-vous sûr de vouloir supprimer ce mot ?';

  @override
  String get noWordsYet =>
      'Aucun mot ajouté pour le moment. Appuyez sur + pour ajouter votre premier mot !';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots à revoir aujourd’hui',
      one: '1 mot à revoir aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => 'Ajouter un nouveau mot';

  @override
  String get quickAddWordAction => 'Ajouter un mot';

  @override
  String get myStoriesTab => 'Mes histoires';

  @override
  String get discoverTab => 'Découvrir';

  @override
  String get favoritesTab => 'Favoris';

  @override
  String get generateStoriesTooltip => 'Générer des histoires';

  @override
  String get noStoriesYet =>
      'Aucune histoire pour le moment. Appuyez sur + pour générer votre première histoire !';

  @override
  String get noDiscoverStories => 'Aucune histoire à découvrir pour le moment.';

  @override
  String get noFavoriteStories =>
      'Aucune histoire favorite pour le moment. Appuyez sur l\'icône cœur pour sauvegarder des histoires !';

  @override
  String get storyTitle => 'Histoire';

  @override
  String get shareStoryTooltip => 'Partager l\'histoire';

  @override
  String get regenerateWithSameWordsTooltip => 'Régénérer avec les mêmes mots';

  @override
  String get regenerateStoryTitle => 'Régénérer l\'histoire';

  @override
  String get regenerateButton => 'Régénérer';

  @override
  String get storyCopiedToClipboard =>
      'Histoire copiée dans le presse-papiers !';

  @override
  String get generateStoriesTitle => 'Générer des histoires';

  @override
  String get useRecentVocabularyTitle => 'Utiliser le vocabulaire récent';

  @override
  String get useRecentVocabularySubtitle =>
      'Générer des histoires à partir de vos mots récemment ajoutés';

  @override
  String get customWordsTitle => 'Mots personnalisés';

  @override
  String get customWordsSubtitle =>
      'Spécifiez vos propres mots pour l\'histoire';

  @override
  String get wordsCommaSeparatedLabel => 'Mots (séparés par des virgules)';

  @override
  String get wordsHintText => 'aventure, montagne, découvrir';

  @override
  String get generatingText => 'Génération en cours...';

  @override
  String get noMemoriesYet => 'Aucune mémoire pour le moment';

  @override
  String get startLearningWords =>
      'Commencez à apprendre des mots pour voir vos mémoires de répétition espacée ici !';

  @override
  String get failedToLoadMemories => 'Échec du chargement des mémoires';

  @override
  String get failedToLoadWords => 'Échec du chargement des mots';

  @override
  String get noWordsFound => 'Aucun mot trouvé';

  @override
  String get noWordsOnDate => 'Aucun mot n\'a été appris à cette date.';

  @override
  String get generatedByPrefix => 'Généré par :';

  @override
  String get unknownModel => 'Inconnu';

  @override
  String get refreshingText => 'Actualisation...';

  @override
  String get explanationRefreshedSuccessfully =>
      'Explication actualisée avec succès';

  @override
  String get defaultExplanationUpdated => 'Explication par défaut mise à jour';

  @override
  String get failedToUpdateDefault => 'Échec de la mise à jour par défaut';

  @override
  String get newExplanationGenerated =>
      'Nouvelle explication générée avec succès';

  @override
  String get preferred => 'Préférée';

  @override
  String get setAsPreferred => 'Définir comme préférée';

  @override
  String get resetToAutoDetect => 'Réinitialiser à la détection automatique';

  @override
  String get languageResetToAutoDetect =>
      'Langue réinitialisée à la détection automatique';

  @override
  String get autoDetection => 'Détection automatique';

  @override
  String get changeLanguagesTitle => 'Changer les langues';

  @override
  String get chooseLanguagesTitle => 'Choisissez vos langues';

  @override
  String get loadingLanguagesText => 'Chargement des langues...';

  @override
  String get nativeLanguageLabel => 'Langue maternelle';

  @override
  String get learningLanguageLabel => 'Langue d\'apprentissage';

  @override
  String get usingOfflineLanguageList =>
      'Utilisation de la liste de langues hors ligne';

  @override
  String get failedToUpdateLanguages => 'Échec de la mise à jour des langues :';

  @override
  String get gotNewWordTitle => 'Vous avez un nouveau mot ?';

  @override
  String get enterWordOrPhrase => 'Entrez un mot ou une phrase.';

  @override
  String get tooLongMaxCharacters => 'Trop long -- 100 caractères maximum.';

  @override
  String get needsAtLeastOneLetter => 'Doit contenir au moins une lettre.';

  @override
  String get couldNotAddWord => 'Impossible d\'ajouter le mot :';

  @override
  String get pleaseEnterEmailOrUsername =>
      'Veuillez saisir votre email ou nom d\'utilisateur';

  @override
  String get pleaseEnterValidEmail => 'Veuillez saisir un email valide';

  @override
  String get pleaseEnterPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get loginFailed => 'Échec de la connexion. Veuillez réessayer.';

  @override
  String get unexpectedError => 'Une erreur inattendue s\'est produite :';

  @override
  String get couldNotLoadLanguages =>
      'Impossible de charger les langues. Utilisation d\'une liste par défaut.';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get pleaseSelectBothLanguages =>
      'Veuillez sélectionner à la fois la langue maternelle et la langue d\'apprentissage.';

  @override
  String get registrationFailed =>
      'Échec de l\'inscription. Veuillez réessayer.';

  @override
  String get errorLoadingStories => 'Erreur lors du chargement des histoires';

  @override
  String get failedToGenerateStories => 'Échec de la génération d\'histoires :';

  @override
  String get pleaseEnterAtLeastOneWord => 'Veuillez saisir au moins un mot';

  @override
  String get regenerateStoryDescription =>
      'Cela générera de nouvelles histoires en utilisant les mêmes mots de vocabulaire :';

  @override
  String get regenerateStoryWarning =>
      'Cela peut prendre quelques minutes. Continuer ?';

  @override
  String get failedToRegenerateStories =>
      'Échec de la régénération des histoires :';

  @override
  String get deleteAccount => 'Supprimer le Compte';

  @override
  String get deleteAccountSubtitle =>
      'Supprimer définitivement votre compte et toutes les données';

  @override
  String get deleteAccountWarning =>
      'Cette action ne peut pas être annulée. Votre compte et toutes les données associées seront supprimés définitivement.';

  @override
  String get deleteAccountDataList =>
      'Les données suivantes seront supprimées :';

  @override
  String get deleteAccountData =>
      'Informations de compte (email, mot de passe)';

  @override
  String get deleteSettingsData => 'Paramètres et préférences utilisateur';

  @override
  String get deleteVocabularyData => 'Vos mots de vocabulaire et progrès';

  @override
  String get deleteStoriesData => 'Vos histoires et favoris';

  @override
  String get deleteLearningProgressData =>
      'Progrès d\'apprentissage et statistiques';

  @override
  String get deleteAccountFinalWarning =>
      'Cette action est PERMANENTE et ne peut pas être annulée !';

  @override
  String get deleteAccountConfirm => 'Supprimer le Compte';

  @override
  String get deletingAccount => 'Suppression du compte...';

  @override
  String get accountDeletedSuccessfully => 'Compte supprimé avec succès';

  @override
  String get accountDeletionFailed => 'Échec de la suppression du compte';

  @override
  String get deleteAccountPasswordPrompt =>
      'Saisissez votre mot de passe pour confirmer la suppression.';

  @override
  String get deleteAccountSubscriptionWarning =>
      'La suppression de votre compte n’annule pas un abonnement à l’App Store ou à Google Play. Annulez-le dans la boutique.';

  @override
  String get deleteAccountProfileLoadFailed =>
      'Impossible de charger les informations de votre compte. Veuillez réessayer.';

  @override
  String get privacyPolicy => 'Politique de Confidentialité';

  @override
  String get privacyPolicySubtitle =>
      'Découvrez comment nous collectons, utilisons et protégeons vos informations';

  @override
  String get lastUpdated => 'Dernière Mise à Jour';

  @override
  String get tableOfContents => 'Table des Matières';

  @override
  String get informationWeCollect => 'Informations que Nous Collectons';

  @override
  String get howWeUseInformation => 'Comment Nous Utilisons les Informations';

  @override
  String get dataStorageAndSecurity => 'Stockage et Sécurité des Données';

  @override
  String get thirdPartyServices => 'Services Tiers';

  @override
  String get aiContentReports => 'Signalements de contenu généré par IA';

  @override
  String get yourRights => 'Vos Droits';

  @override
  String get contactInformation => 'Informations de Contact';

  @override
  String get policyUpdates => 'Mises à Jour de la Politique';

  @override
  String get informationWeCollectDescription =>
      'Nous collectons les informations que vous nous fournissez directement lors de l\'utilisation de l\'application d\'apprentissage de vocabulaire New Words.';

  @override
  String get personalInformation => 'Informations Personnelles';

  @override
  String get emailAddress =>
      'Adresse e-mail (pour la création de compte et l\'authentification)';

  @override
  String get passwordEncrypted =>
      'Mot de passe (chiffré et stocké en toute sécurité)';

  @override
  String get languagePreferences =>
      'Préférences de langue maternelle et d\'apprentissage';

  @override
  String get learningData => 'Données d\'Apprentissage';

  @override
  String get vocabularyWords =>
      'Mots de vocabulaire que vous ajoutez pour apprendre';

  @override
  String get aiGeneratedExplanations =>
      'Explications et histoires générées par IA';

  @override
  String get learningProgress => 'Progression d\'apprentissage et statistiques';

  @override
  String get storiesAndFavorites => 'Histoires et favoris que vous créez';

  @override
  String get howWeUseInformationDescription =>
      'Nous utilisons les informations que nous collectons pour fournir, maintenir et améliorer notre service d\'apprentissage de vocabulaire.';

  @override
  String get provideAppFunctionality =>
      'Fournir les fonctionnalités et caractéristiques principales de l\'application';

  @override
  String get generateAIExplanations =>
      'Générer des explications de mots et des histoires alimentées par IA';

  @override
  String get trackLearningProgress =>
      'Suivre votre progression d\'apprentissage et votre maîtrise du vocabulaire';

  @override
  String get manageUserAccount =>
      'Gérer votre compte utilisateur et votre authentification';

  @override
  String get processSubscriptions =>
      'Traiter les abonnements premium via l’Apple App Store';

  @override
  String get dataStorageDescription =>
      'Nous stockons vos données localement sur votre appareil et sur nos serveurs sécurisés.';

  @override
  String get localStorage => 'Stockage Local (sur votre appareil)';

  @override
  String get authenticationTokens =>
      'Jetons d\'authentification et données de session';

  @override
  String get userPreferences =>
      'Préférences et paramètres d\'interface utilisateur';

  @override
  String get appSettings =>
      'Configuration de l\'application et données hors ligne';

  @override
  String get serverStorage => 'Stockage sur Serveur (chiffré et sécurisé)';

  @override
  String get accountInformation =>
      'Informations de compte et profil utilisateur';

  @override
  String get vocabularyAndProgress =>
      'Mots de vocabulaire et progression d\'apprentissage';

  @override
  String get aiGeneratedContent => 'Explications et histoires générées par IA';

  @override
  String get thirdPartyServicesDescription =>
      'Nous utilisons un minimum de services tiers pour fournir les fonctionnalités de notre application.';

  @override
  String get aiContentReportsDescription =>
      'Lorsque vous choisissez Signaler pour un contenu généré par IA, l’application ouvre un e-mail prérempli dans votre application de messagerie. Le brouillon contient le texte généré et toute note facultative que vous ajoutez. Après l’avoir vérifié et appuyé sur Envoyer, votre application de messagerie l’envoie depuis votre adresse e-mail à newwords.via.stories@gmail.com. Nous utilisons les signalements envoyés pour examiner les résultats de l’IA.';

  @override
  String get googlePlayBilling =>
      'Apple App Store : pour traiter les abonnements premium (géré par Apple)';

  @override
  String get noAnalyticsTracking =>
      'Nous n\'utilisons pas de services d\'analyse, de publicité ou de suivi qui collectent vos informations personnelles.';

  @override
  String get yourRightsDescription =>
      'Vous disposez des droits suivants concernant vos données personnelles :';

  @override
  String get accessYourData =>
      'Accéder et consulter toutes les données que nous avons sur vous';

  @override
  String get updateYourInformation =>
      'Mettre à jour ou corriger les informations de votre compte';

  @override
  String get deleteYourAccount =>
      'Supprimer définitivement votre compte et toutes les données associées';

  @override
  String get accountDeletionAvailable => 'Suppression de Compte Disponible';

  @override
  String get accountDeletionDescription =>
      'Vous pouvez supprimer définitivement votre compte et toutes les données via notre processus de suppression sécurisé.';

  @override
  String get contactInformationDescription =>
      'Si vous avez des questions sur cette Politique de Confidentialité ou nos pratiques en matière de données, veuillez nous contacter :';

  @override
  String get policyUpdatesDescription =>
      'Nous pouvons mettre à jour cette Politique de Confidentialité de temps en temps. Nous informerons les utilisateurs de tout changement important en publiant la nouvelle Politique de Confidentialité dans l\'application et en mettant à jour la date de \"Dernière Mise à Jour\". L\'utilisation continue de l\'application après les modifications constitue l\'acceptation de la politique mise à jour.';

  @override
  String get pronounceWord => 'Prononcer le mot';

  @override
  String get pronounceSentence => 'Prononcer la phrase';

  @override
  String get sampleSentences => 'Phrases d\'Exemple';

  @override
  String get downloadingUpdate => 'Téléchargement de la mise à jour…';

  @override
  String get downloadComplete => 'Téléchargement terminé';

  @override
  String get updateFailed => 'Échec de la mise à jour';

  @override
  String get failedToDownload => 'Impossible de télécharger la mise à jour';

  @override
  String get failedToInstall => 'Impossible d’installer la mise à jour';

  @override
  String get storyReadAloud => 'Lire à voix haute';

  @override
  String get storyPausePlayback => 'Pause';

  @override
  String get storyStopPlayback => 'Arrêter';

  @override
  String get storyPlaybackSpeed => 'Vitesse de lecture';

  @override
  String get storyReadAloudUnsupported =>
      'La lecture à voix haute n’est pas disponible sur cet appareil';

  @override
  String get storyReadAloudNoVoices =>
      'Aucune voix de synthèse vocale n’est installée sur cet appareil';

  @override
  String get storyReadAloudEmptyStory =>
      'Cette histoire n’a rien à lire à voix haute';

  @override
  String get storyReadAloudLanguageMissing =>
      'Aucune voix n’est installée pour la langue de cette histoire ; une autre voix pourra être utilisée';

  @override
  String get listeningTooltip => 'Exercice d’écoute';

  @override
  String get listeningDictationPrompt =>
      'Écoutez et saisissez la phrase entière';

  @override
  String get listeningClozePrompt => 'Écoutez et saisissez le mot manquant';

  @override
  String get listeningInputHint => 'Qu’avez-vous entendu ?';

  @override
  String get listeningPlay => 'Lire';

  @override
  String get listeningReplay => 'Rejouer';

  @override
  String get listeningCheck => 'Vérifier';

  @override
  String get listeningShowAnswer => 'Afficher la réponse';

  @override
  String get listeningRetry => 'Réessayer';

  @override
  String get listeningNext => 'Suivant';

  @override
  String get listeningFinish => 'Terminer';

  @override
  String get listeningOutcomePass => 'Correct';

  @override
  String get listeningOutcomeNearMiss => 'Presque';

  @override
  String get listeningOutcomeFail => 'Pas tout à fait';

  @override
  String get listeningAnswerShown => 'Réponse affichée';

  @override
  String get listeningReferenceLabel => 'Référence';

  @override
  String get listeningUserAnswerLabel => 'Votre réponse';

  @override
  String get listeningEmptySet =>
      'Cette histoire ne contient aucune phrase assez longue pour s’exercer';

  @override
  String get listeningUnavailableUnsupported =>
      'L’exercice d’écoute nécessite la synthèse vocale, qui n’est pas prise en charge sur cet appareil';

  @override
  String get listeningUnavailableNoVoices =>
      'Aucune voix de synthèse vocale n’est installée ; l’exercice d’écoute n’est pas disponible';

  @override
  String get listeningUnavailableLanguageMissing =>
      'Aucune voix n’est installée pour la langue de cette histoire ; l’exercice d’écoute n’est pas disponible';

  @override
  String get listeningSummaryTitle => 'Série terminée';

  @override
  String get listeningSummaryScoreLabel => 'Correct';

  @override
  String get listeningRestart => 'S’exercer à nouveau';

  @override
  String get speakingTooltip => 'Exercice oral';

  @override
  String get speakingPrompt => 'Écoutez, puis répétez la phrase';

  @override
  String get speakingPlay => 'Lire';

  @override
  String get speakingReplay => 'Rejouer';

  @override
  String get speakingRecord => 'Enregistrer';

  @override
  String get speakingStop => 'Arrêter';

  @override
  String get speakingRecording => 'À votre écoute…';

  @override
  String get speakingTranscriptLabel => 'Transcription entendue';

  @override
  String get speakingReferenceLabel => 'Phrase';

  @override
  String get speakingDiffLabel => 'Ce que vous avez dit comparé à la phrase';

  @override
  String get speakingAccuracyLabel => 'Précision des mots';

  @override
  String get speakingWordAccuracyNote =>
      'Évalue les mots prononcés, pas votre prononciation.';

  @override
  String get speakingRetry => 'Répéter';

  @override
  String get speakingNext => 'Suivant';

  @override
  String get speakingFinish => 'Terminer';

  @override
  String get speakingOutcomePass => 'Bien dit';

  @override
  String get speakingOutcomeNearMiss => 'Presque';

  @override
  String get speakingOutcomeFail => 'Pas tout à fait';

  @override
  String get speakingEmptySet =>
      'Cette histoire ne contient aucune phrase assez longue pour s’exercer';

  @override
  String get speakingUnavailablePlatform =>
      'L’exercice oral est disponible uniquement sur Android et iOS';

  @override
  String get speakingUnavailableRecognizer =>
      'Aucun moteur de reconnaissance vocale n’est disponible sur cet appareil ; l’exercice oral n’est donc pas disponible';

  @override
  String get speakingUnavailableNoVoice =>
      'Aucune voix de synthèse vocale n’est disponible pour la langue de cette histoire ; la phrase ne peut pas être lue';

  @override
  String get speakingUnavailableLocale =>
      'Le moteur de reconnaissance vocale de cet appareil ne prend pas en charge la langue de cette histoire';

  @override
  String get audioPreparationFailed =>
      'Échec de la préparation audio. Réessayez.';

  @override
  String get speakingTryAgain => 'Réessayer';

  @override
  String get speakingPermissionTitle => 'Accès au microphone';

  @override
  String get speakingPermissionRationale =>
      'L’exercice oral vous enregistre pendant que vous dites la phrase et nécessite donc le microphone. La reconnaissance est effectuée par le moteur vocal de la plateforme, qui peut envoyer l’audio au fournisseur de la plateforme.';

  @override
  String get speakingPermissionAllow => 'Autoriser le microphone';

  @override
  String get speakingPermissionCancel => 'Pas maintenant';

  @override
  String get speakingPermissionDenied =>
      'L’exercice oral nécessite l’accès au microphone';

  @override
  String get speakingPermissionPermanentlyDenied =>
      'L’accès au microphone est désactivé pour cette application. Ouvrez les réglages pour l’autoriser, puis revenez ici.';

  @override
  String get speakingOpenSettings => 'Ouvrir les réglages';

  @override
  String get speakingErrorNoSpeech =>
      'Aucun son n’a été entendu. Appuyez sur Enregistrer et parlez un peu plus fort.';

  @override
  String get speakingErrorBusy =>
      'Le moteur de reconnaissance vocale est occupé. Attendez un instant, puis réessayez.';

  @override
  String get speakingErrorNoMic =>
      'Le microphone n’est pas disponible pour le moment.';

  @override
  String get speakingErrorNetwork =>
      'La reconnaissance vocale nécessite actuellement une connexion réseau.';

  @override
  String get speakingErrorLanguage =>
      'Le moteur de reconnaissance vocale ne peut pas reconnaître la langue de cette histoire.';

  @override
  String get speakingErrorOther =>
      'Échec de la reconnaissance vocale. Réessayez.';

  @override
  String get speakingSummaryTitle => 'Série terminée';

  @override
  String get speakingSummaryScoreLabel => 'Bien dit';

  @override
  String get speakingRestart => 'S’exercer à nouveau';

  @override
  String get practiceModeRead => 'Lire';

  @override
  String get practiceModeListen => 'Écouter';

  @override
  String get practiceModeSpeak => 'Parler';

  @override
  String practiceModeChanged(String mode) {
    return 'Mode $mode';
  }

  @override
  String get storyAutoRepeat => 'Répéter chaque phrase deux fois';

  @override
  String get storyAutoAdvance => 'Passer à la phrase suivante';

  @override
  String get practiceWordTooltip => 'S’exercer avec ce mot';

  @override
  String get practiceWordSearching =>
      'Recherche d’une histoire contenant ce mot…';

  @override
  String get practiceWordNoStoryTitle => 'Pas encore d’histoire';

  @override
  String practiceWordNoStoryMessage(String word) {
    return 'Aucune de vos histoires n’utilise encore « $word ». En générer une maintenant ?';
  }

  @override
  String get practiceWordGenerating => 'Génération d’une histoire…';

  @override
  String get practiceWordGenerateFailed =>
      'Impossible de générer une histoire pour ce mot';

  @override
  String get subscriptionTitle => 'Abonnement';

  @override
  String get subscriptionSettingsEntry => 'Abonnement premium';

  @override
  String get subscriptionPremiumPlan => 'Formule premium';

  @override
  String get subscriptionFreePlan => 'Formule gratuite';

  @override
  String get subscriptionUnlimited => 'Vocabulaire illimité';

  @override
  String subscriptionExpiresOn(String date) {
    return 'Expire le $date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count mots · passez à la formule illimitée';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap mots';
  }

  @override
  String get subscriptionMonthly => 'mensuel';

  @override
  String get subscriptionYearly => 'annuel';

  @override
  String get subscribeButton => 'S’abonner';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get subscriptionProductsUnavailable =>
      'Les prix d’abonnement sont temporairement indisponibles.';

  @override
  String get subscriptionAutoRenewDisclosure =>
      'Le paiement est débité de votre identifiant Apple lors de la confirmation. L’abonnement se renouvelle automatiquement, sauf désactivation au moins 24 heures avant la fin de la période en cours.';

  @override
  String get subscriptionManageCancellation =>
      'Gérez ou annulez votre abonnement dans les réglages de votre compte Apple ID.';

  @override
  String get termsOfUse => 'Conditions d’utilisation';

  @override
  String get subscriptionLinkFailed => 'Impossible d’ouvrir le lien juridique.';

  @override
  String get subscriptionUnavailablePlatform =>
      'Les abonnements ne sont pas encore disponibles sur cette plateforme.';

  @override
  String get subscriptionVerificationFailed =>
      'Impossible de vérifier cet achat. Votre compte n’a pas été mis à niveau.';

  @override
  String get subscriptionPurchaseFailed => 'L’achat n’a pas pu être effectué.';

  @override
  String get subscriptionCancelled => 'Achat annulé.';

  @override
  String get dontHaveAccountRegister =>
      'Vous n’avez pas de compte ? Inscrivez-vous';

  @override
  String get pleaseEnterEmail => 'Veuillez saisir votre e-mail';

  @override
  String get pleaseConfirmPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get emptyLanguageListFallback =>
      'Liste de langues vide reçue, utilisation de la liste de secours.';

  @override
  String get registrationSuccessful => 'Inscription réussie ! Bienvenue.';

  @override
  String get wordDeletedSuccessfully => 'Mot supprimé';

  @override
  String get readStatus => 'Lu';

  @override
  String get unreadStatus => 'Non lu';

  @override
  String moreWords(int count) {
    return '+$count mots supplémentaires';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histoires générées avec succès !',
      one: '1 histoire générée avec succès !',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription =>
      'Créez des histoires d’apprentissage avec des mots de vocabulaire dans votre langue d’apprentissage.';

  @override
  String get generateStoriesTip =>
      'Conseil : utilisez 1 à 10 mots pour de meilleurs résultats. Davantage de mots créeront plusieurs histoires.';

  @override
  String get vocabularySharePrefix => 'Vocabulaire :';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles histoires générées !',
      one: '1 nouvelle histoire générée !',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get storyVocabularyWords => 'Mots de vocabulaire';

  @override
  String createdAt(String date) {
    return 'Créé le $date';
  }

  @override
  String readAt(String date) {
    return 'Lu le $date';
  }

  @override
  String generatedBy(String model) {
    return 'Généré par $model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots appris',
      one: '1 mot appris',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return 'Version : $version';
  }

  @override
  String get loginRequired => 'Connexion requise';

  @override
  String get loginRequiredMessage =>
      'Vous devez être connecté pour supprimer votre compte. Connectez-vous d’abord.';

  @override
  String get reportContent => 'Signaler';

  @override
  String get reportContentTitle => 'Signaler un contenu généré par IA';

  @override
  String get reportContentDescription =>
      'Un e-mail prérempli va s’ouvrir. Vérifiez-le et appuyez sur Envoyer pour transmettre le signalement.';

  @override
  String get reportReasonLabel => 'Motif';

  @override
  String get reportReasonOffensive => 'Offensant';

  @override
  String get reportReasonWrong => 'Incorrect ou trompeur';

  @override
  String get reportReasonOther => 'Autre';

  @override
  String get reportNoteLabel => 'Note supplémentaire (facultatif)';

  @override
  String get reportNoteHint => 'Ajoutez du contexte pour l’équipe';

  @override
  String get reportOpenEmail => 'Ouvrir l’e-mail';

  @override
  String get reportEmailOpened =>
      'E-mail de signalement ouvert. Appuyez sur Envoyer pour le transmettre.';

  @override
  String get reportEmailFailed =>
      'Impossible d’ouvrir votre application de messagerie. Le signalement n’a pas été envoyé.';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get googleSignInFailed => 'Échec de la connexion avec Google.';

  @override
  String get googleSignInUnavailable =>
      'La connexion avec Google n’est pas disponible dans cette version.';

  @override
  String get googleSignInCanceled => 'Connexion avec Google annulée.';

  @override
  String get verifyEmail => 'Vérifier l’e-mail';

  @override
  String get verifyEmailSubtitle =>
      'Envoyez un lien de vérification à votre adresse e-mail.';

  @override
  String get verificationEmailSent => 'E-mail de vérification envoyé.';

  @override
  String get verificationEmailSendFailed =>
      'Impossible d’envoyer l’e-mail de vérification.';

  @override
  String get signInWithApple => 'Se connecter avec Apple';

  @override
  String get appleSignInFailed => 'Échec de la connexion avec Apple.';

  @override
  String get appleSignInUnavailable =>
      'La connexion avec Apple n’est pas disponible dans cette version.';

  @override
  String get appleSignInCanceled => 'Connexion avec Apple annulée.';

  @override
  String get websiteLabel => 'Site web :';
}
