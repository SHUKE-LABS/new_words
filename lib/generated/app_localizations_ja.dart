// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get loginScreenTitle => 'ログイン / 登録';

  @override
  String get emailLabel => 'メール';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get loginButton => 'ログイン';

  @override
  String get loginSuccessful => 'ログイン成功';

  @override
  String get logoutButton => 'ログアウト';

  @override
  String get invalidCredentials => '認証情報が無効です';

  @override
  String get anErrorOccurred => 'エラーが発生しました';

  @override
  String get pleaseEnterEmailAndPassword => 'メールとパスワードを入力してください';

  @override
  String get settingsTitle => '設定';

  @override
  String get nativeLanguage => '母国語';

  @override
  String get learningLanguage => '学習言語';

  @override
  String get readAloudVoice => '読み上げ音声';

  @override
  String get readAloudVoiceAutomatic => '自動（最適な音声）';

  @override
  String get readAloudVoiceUnavailable => 'この端末に利用できる音声がありません';

  @override
  String get readAloudVoiceNeedsConnection => 'インターネットが必要';

  @override
  String get ttsVoiceMissingTitle => '音声がインストールされていません';

  @override
  String ttsVoiceMissingMessage(String language) {
    return '$language の使用できる音声がインストールされていません。音声インストーラーを開いてダウンロードしてから、もう一度お試しください。';
  }

  @override
  String get ttsVoiceInstallButton => '音声をインストール';

  @override
  String get ttsVoiceQueryFailed => 'インストール済みの音声を確認できませんでした。もう一度お試しください。';

  @override
  String ttsVoiceInstallFailed(String language) {
    return '音声インストーラーを開けませんでした。端末のテキスト読み上げ設定を開き、$language の音声をインストールしてから、もう一度お試しください。';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return '設定 > アクセシビリティ > 読み上げコンテンツ（旧システムでは「読み上げ」）> 声 を開き、$language の音声をダウンロードしてから、もう一度お試しください。';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return '端末のテキスト読み上げ設定を開き、$language の音声をインストールしてから、もう一度お試しください。';
  }

  @override
  String get uiLanguage => 'App 言語';

  @override
  String get themeMode => 'テーマ';

  @override
  String get themeModeSystem => 'システム';

  @override
  String get themeModeLight => 'ライト';

  @override
  String get themeModeDark => 'ダーク';

  @override
  String get loading => '読み込み中...';

  @override
  String get notSet => '未設定';

  @override
  String get languagesUpdatedSuccessfully => '言語が正常に更新されました';

  @override
  String get uiLanguageUpdatedSuccessfully => 'アプリ言語が正常に更新されました';

  @override
  String get loginTitle => 'ログイン';

  @override
  String get registerTitle => '登録';

  @override
  String get confirmPasswordLabel => 'パスワードの確認';

  @override
  String get registerButton => '登録';

  @override
  String get alreadyHaveAccountLogin => 'すでにアカウントをお持ちですか？ログイン';

  @override
  String get pleaseSelectLanguage => '言語を選択してください';

  @override
  String get nativeLanguageHint => 'どの言語を話しますか？';

  @override
  String get learningLanguageHint => 'どの言語を学びたいですか？';

  @override
  String get loadingLanguagesAccessibility => '言語を読み込み中...';

  @override
  String get newWordsTab => '新しい単語';

  @override
  String get memoriesTab => '復習';

  @override
  String get storiesTab => 'ストーリー';

  @override
  String get settingsTab => '設定';

  @override
  String get newWordsTitle => '新しい単語';

  @override
  String get memoriesTitle => '復習';

  @override
  String get storiesTitle => 'ストーリー';

  @override
  String get homeTitle => 'ホーム';

  @override
  String get dailyWordsTitle => '今日の単語';

  @override
  String get cancelButton => 'キャンセル';

  @override
  String get deleteButton => '削除';

  @override
  String get saveButton => '保存';

  @override
  String get retryButton => '再試行';

  @override
  String get refreshButton => '新しい説明';

  @override
  String get refreshListButton => '更新';

  @override
  String get okButton => 'OK';

  @override
  String get confirmButton => '確認';

  @override
  String get generateButton => '生成';

  @override
  String get addWordConfirmButton => '追加';

  @override
  String get lookupWordTitle => '単語の説明';

  @override
  String get addToMyWordsButton => '自分の単語に追加';

  @override
  String get addedButton => '追加済み';

  @override
  String get closeButton => '閉じる';

  @override
  String get searchButton => '検索';

  @override
  String get goButton => '実行';

  @override
  String get errorPrefix => 'エラー：';

  @override
  String get failedToDeleteWord => '単語の削除に失敗しました';

  @override
  String get deleteWordTitle => '単語を削除';

  @override
  String get deleteWordConfirmation => 'この単語を削除してもよろしいですか？';

  @override
  String get noWordsYet => 'まだ単語が追加されていません。+をタップして最初の単語を追加してください！';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日復習する単語は$count語',
      one: '今日復習する単語は1語',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => '新しい単語を追加';

  @override
  String get quickAddWordAction => '単語を追加';

  @override
  String get myStoriesTab => 'マイストーリー';

  @override
  String get discoverTab => '発見';

  @override
  String get favoritesTab => 'お気に入り';

  @override
  String get generateStoriesTooltip => 'ストーリーを生成';

  @override
  String get noStoriesYet => 'まだストーリーがありません。+をタップして最初のストーリーを生成してください！';

  @override
  String get noDiscoverStories => '発見するストーリーがまだありません。';

  @override
  String get noFavoriteStories =>
      'お気に入りのストーリーがまだありません。ハートアイコンをタップしてストーリーを保存してください！';

  @override
  String get storyTitle => 'ストーリー';

  @override
  String get shareStoryTooltip => 'ストーリーを共有';

  @override
  String get regenerateWithSameWordsTooltip => '同じ単語で再生成';

  @override
  String get regenerateStoryTitle => 'ストーリーを再生成';

  @override
  String get regenerateButton => '再生成';

  @override
  String get storyCopiedToClipboard => 'ストーリーがクリップボードにコピーされました！';

  @override
  String get generateStoriesTitle => 'ストーリーを生成';

  @override
  String get useRecentVocabularyTitle => '最近の語彙を使用';

  @override
  String get useRecentVocabularySubtitle => '最近追加した単語からストーリーを生成';

  @override
  String get customWordsTitle => 'カスタム単語';

  @override
  String get customWordsSubtitle => 'ストーリー用の独自の単語を指定';

  @override
  String get wordsCommaSeparatedLabel => '単語（カンマ区切り）';

  @override
  String get wordsHintText => '冒険、山、発見';

  @override
  String get generatingText => '生成中...';

  @override
  String get noMemoriesYet => 'まだ復習がありません';

  @override
  String get startLearningWords => '単語学習を始めて、間隔反復記憶をここで確認しましょう！';

  @override
  String get failedToLoadMemories => '復習の読み込みに失敗しました';

  @override
  String get failedToLoadWords => '単語の読み込みに失敗しました';

  @override
  String get noWordsFound => '単語が見つかりませんでした';

  @override
  String get noWordsOnDate => 'この日付に学習した単語はありません。';

  @override
  String get generatedByPrefix => '生成者：';

  @override
  String get unknownModel => '不明';

  @override
  String get refreshingText => '更新中...';

  @override
  String get explanationRefreshedSuccessfully => '説明が正常に更新されました';

  @override
  String get defaultExplanationUpdated => 'デフォルトの説明を更新しました';

  @override
  String get failedToUpdateDefault => 'デフォルトの更新に失敗しました';

  @override
  String get newExplanationGenerated => '新しい説明の生成に成功しました';

  @override
  String get preferred => '優先';

  @override
  String get setAsPreferred => '優先に設定';

  @override
  String get resetToAutoDetect => '自動検出にリセット';

  @override
  String get languageResetToAutoDetect => '言語が自動検出にリセットされました';

  @override
  String get autoDetection => '自動検出';

  @override
  String get changeLanguagesTitle => '言語を変更';

  @override
  String get chooseLanguagesTitle => '言語を選択';

  @override
  String get loadingLanguagesText => '言語を読み込み中...';

  @override
  String get nativeLanguageLabel => '母国語';

  @override
  String get learningLanguageLabel => '学習言語';

  @override
  String get usingOfflineLanguageList => 'オフライン言語リストを使用';

  @override
  String get failedToUpdateLanguages => '言語の更新に失敗しました：';

  @override
  String get gotNewWordTitle => '新しい単語がありますか？';

  @override
  String get enterWordOrPhrase => '単語または句を入力してください。';

  @override
  String get tooLongMaxCharacters => '長すぎます -- 最大100文字。';

  @override
  String get needsAtLeastOneLetter => '少なくとも1つの文字が必要です。';

  @override
  String get couldNotAddWord => '単語を追加できませんでした：';

  @override
  String get pleaseEnterEmailOrUsername => 'メールまたはユーザー名を入力してください';

  @override
  String get pleaseEnterValidEmail => '有効なメールを入力してください';

  @override
  String get pleaseEnterPassword => 'パスワードを入力してください';

  @override
  String get loginFailed => 'ログインに失敗しました。もう一度お試しください。';

  @override
  String get unexpectedError => '予期しないエラーが発生しました：';

  @override
  String get couldNotLoadLanguages => '言語を読み込めませんでした。デフォルトのリストを使用します。';

  @override
  String get passwordMinLength => 'パスワードは6文字以上である必要があります';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません';

  @override
  String get pleaseSelectBothLanguages => '母国語と学習言語の両方を選択してください。';

  @override
  String get registrationFailed => '登録に失敗しました。もう一度お試しください。';

  @override
  String get errorLoadingStories => 'ストーリーの読み込みエラー';

  @override
  String get failedToGenerateStories => 'ストーリーの生成に失敗しました：';

  @override
  String get pleaseEnterAtLeastOneWord => '少なくとも1つの単語を入力してください';

  @override
  String get regenerateStoryDescription => '同じ語彙単語を使用して新しいストーリーを生成します：';

  @override
  String get regenerateStoryWarning => 'これには数分かかる場合があります。続行しますか？';

  @override
  String get failedToRegenerateStories => 'ストーリーの再生成に失敗しました：';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountSubtitle => 'アカウントとすべてのデータを永久に削除';

  @override
  String get deleteAccountWarning =>
      'この操作は元に戻すことができません。アカウントと関連するすべてのデータが永久に削除されます。';

  @override
  String get deleteAccountDataList => '以下のデータが削除されます：';

  @override
  String get deleteAccountData => 'アカウント情報（メール、パスワード）';

  @override
  String get deleteSettingsData => 'ユーザー設定と特性';

  @override
  String get deleteVocabularyData => '語彙単語と進捗';

  @override
  String get deleteStoriesData => 'ストーリーとお気に入り';

  @override
  String get deleteLearningProgressData => '学習進捗と統計';

  @override
  String get deleteAccountFinalWarning => 'この操作は永久的で元に戻すことができません！';

  @override
  String get deleteAccountConfirm => 'アカウントを削除';

  @override
  String get deletingAccount => 'アカウントを削除中...';

  @override
  String get accountDeletedSuccessfully => 'アカウントが正常に削除されました';

  @override
  String get accountDeletionFailed => 'アカウントの削除に失敗しました';

  @override
  String get deleteAccountPasswordPrompt => '削除を確認するにはパスワードを入力してください。';

  @override
  String get deleteAccountSubscriptionWarning =>
      'アカウントを削除しても、App StoreまたはGoogle Playのサブスクリプションは解約されません。ストアで解約してください。';

  @override
  String get deleteAccountProfileLoadFailed =>
      'アカウント情報を読み込めませんでした。もう一度お試しください。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get privacyPolicySubtitle => '情報の収集、使用、保護の方法について';

  @override
  String get lastUpdated => '最終更新日';

  @override
  String get tableOfContents => '目次';

  @override
  String get informationWeCollect => '収集する情報';

  @override
  String get howWeUseInformation => '情報の使用方法';

  @override
  String get dataStorageAndSecurity => 'データの保存とセキュリティ';

  @override
  String get thirdPartyServices => 'サードパーティサービス';

  @override
  String get aiContentReports => 'AI生成コンテンツの報告';

  @override
  String get yourRights => 'あなたの権利';

  @override
  String get contactInformation => '連絡先情報';

  @override
  String get policyUpdates => 'ポリシーの更新';

  @override
  String get informationWeCollectDescription =>
      'New Words語彙学習アプリの使用時に直接提供していただく情報を収集します。';

  @override
  String get personalInformation => '個人情報';

  @override
  String get emailAddress => 'メールアドレス（アカウント作成と認証用）';

  @override
  String get passwordEncrypted => 'パスワード（暗号化され安全に保存）';

  @override
  String get languagePreferences => '母国語と学習言語の設定';

  @override
  String get learningData => '学習データ';

  @override
  String get vocabularyWords => '学習のために追加した語彙単語';

  @override
  String get aiGeneratedExplanations => 'AI生成の説明とストーリー';

  @override
  String get learningProgress => '学習進捗と統計';

  @override
  String get storiesAndFavorites => '作成したストーリーとお気に入り';

  @override
  String get howWeUseInformationDescription =>
      '収集した情報を使用して、語彙学習サービスの提供、維持、改善を行います。';

  @override
  String get provideAppFunctionality => 'アプリの中核機能と特性を提供';

  @override
  String get generateAIExplanations => 'AI駆動の単語説明とストーリーを生成';

  @override
  String get trackLearningProgress => '学習進捗と語彙習熟度を追跡';

  @override
  String get manageUserAccount => 'ユーザーアカウントと認証を管理';

  @override
  String get processSubscriptions => 'Apple App Storeを通じてプレミアムサブスクリプションを処理';

  @override
  String get dataStorageDescription => 'デバイス上とセキュアなサーバーの両方にデータを保存します。';

  @override
  String get localStorage => 'ローカルストレージ（デバイス上）';

  @override
  String get authenticationTokens => '認証トークンとセッションデータ';

  @override
  String get userPreferences => 'ユーザーインターフェースの設定と環境設定';

  @override
  String get appSettings => 'アプリ設定とオフラインデータ';

  @override
  String get serverStorage => 'サーバーストレージ（暗号化され安全）';

  @override
  String get accountInformation => 'アカウント情報とユーザープロフィール';

  @override
  String get vocabularyAndProgress => '語彙単語と学習進捗';

  @override
  String get aiGeneratedContent => 'AI生成の説明とストーリー';

  @override
  String get thirdPartyServicesDescription =>
      'アプリ機能を提供するために最小限のサードパーティサービスを使用します。';

  @override
  String get aiContentReportsDescription =>
      'AI生成コンテンツで「報告」を選択すると、アプリはメールアプリで本文が入力されたメールを開きます。下書きには生成されたテキストと、追加した任意のメモが含まれます。内容を確認して「送信」をタップすると、メールアプリからあなたのメールアドレスを送信元として newwords.via.stories@gmail.com に送信されます。送信された報告はAIの出力を確認するために使用します。';

  @override
  String get googlePlayBilling =>
      'Apple App Store：プレミアムサブスクリプションの処理用（Appleが管理）';

  @override
  String get noAnalyticsTracking => '個人情報を収集する分析、広告、追跡サービスは使用していません。';

  @override
  String get yourRightsDescription => '個人データに関して以下の権利があります：';

  @override
  String get accessYourData => '当社が保有するすべてのデータにアクセスして表示';

  @override
  String get updateYourInformation => 'アカウント情報の更新または修正';

  @override
  String get deleteYourAccount => 'アカウントと関連するすべてのデータを永久に削除';

  @override
  String get accountDeletionAvailable => 'アカウント削除が利用可能';

  @override
  String get accountDeletionDescription =>
      'セキュアな削除プロセスを通じてアカウントとすべてのデータを永久に削除できます。';

  @override
  String get contactInformationDescription =>
      'このプライバシーポリシーまたはデータ慣行について質問がある場合は、お問い合わせください：';

  @override
  String get policyUpdatesDescription =>
      'このプライバシーポリシーは時々更新される場合があります。重要な変更についてはアプリ内で新しいプライバシーポリシーを投稿し、「最終更新日」を更新することによりユーザーに通知します。変更後もアプリを引き続き使用することは、更新されたポリシーの受諾を構成します。';

  @override
  String get pronounceWord => '単語を読み上げ';

  @override
  String get pronounceSentence => '文を読み上げ';

  @override
  String get sampleSentences => '例文';

  @override
  String get downloadingUpdate => '更新をダウンロード中…';

  @override
  String get downloadComplete => 'ダウンロード完了';

  @override
  String get updateFailed => '更新に失敗しました';

  @override
  String get failedToDownload => '更新をダウンロードできませんでした';

  @override
  String get failedToInstall => '更新をインストールできませんでした';

  @override
  String get storyReadAloud => '音読';

  @override
  String get storyPausePlayback => '一時停止';

  @override
  String get storyStopPlayback => '停止';

  @override
  String get storyPlaybackSpeed => '再生速度';

  @override
  String get storyReadAloudUnsupported => 'このデバイスでは音読を利用できません';

  @override
  String get storyReadAloudNoVoices => 'このデバイスに音声合成の音声がインストールされていません';

  @override
  String get storyReadAloudEmptyStory => 'このストーリーには音読する内容がありません';

  @override
  String get storyReadAloudLanguageMissing =>
      'このストーリーの言語の音声がインストールされていないため、別の音声が使用される場合があります';

  @override
  String get listeningTooltip => 'リスニング練習';

  @override
  String get listeningDictationPrompt => '聞こえた文をすべて入力してください';

  @override
  String get listeningClozePrompt => '聞こえた欠けている単語を入力してください';

  @override
  String get listeningInputHint => '何と聞こえましたか？';

  @override
  String get listeningPlay => '再生';

  @override
  String get listeningReplay => 'もう一度再生';

  @override
  String get listeningCheck => '確認';

  @override
  String get listeningShowAnswer => '答えを表示';

  @override
  String get listeningRetry => '再試行';

  @override
  String get listeningNext => '次へ';

  @override
  String get listeningFinish => '完了';

  @override
  String get listeningOutcomePass => '正解';

  @override
  String get listeningOutcomeNearMiss => 'もう少し';

  @override
  String get listeningOutcomeFail => '不正解';

  @override
  String get listeningAnswerShown => '答えを表示しました';

  @override
  String get listeningReferenceLabel => '正解文';

  @override
  String get listeningUserAnswerLabel => 'あなたの答え';

  @override
  String get listeningEmptySet => 'このストーリーには練習できる長さの文がありません';

  @override
  String get listeningUnavailableUnsupported =>
      'このデバイスは音声合成に対応していないため、リスニング練習を利用できません';

  @override
  String get listeningUnavailableNoVoices =>
      '音声合成の音声がインストールされていないため、リスニング練習を利用できません';

  @override
  String get listeningUnavailableLanguageMissing =>
      'このストーリーの言語の音声がインストールされていないため、リスニング練習を利用できません';

  @override
  String get listeningSummaryTitle => 'セット完了';

  @override
  String get listeningSummaryScoreLabel => '正解';

  @override
  String get listeningRestart => 'もう一度練習';

  @override
  String get speakingTooltip => 'スピーキング練習';

  @override
  String get speakingPrompt => '聞いて、文を言い返してください';

  @override
  String get speakingPlay => '再生';

  @override
  String get speakingReplay => 'もう一度再生';

  @override
  String get speakingRecord => '録音';

  @override
  String get speakingStop => '停止';

  @override
  String get speakingRecording => '音声を確認しています…';

  @override
  String get speakingTranscriptLabel => '認識された内容';

  @override
  String get speakingReferenceLabel => '文';

  @override
  String get speakingDiffLabel => 'あなたの発話と文の比較';

  @override
  String get speakingAccuracyLabel => '単語の正確さ';

  @override
  String get speakingWordAccuracyNote => '発音ではなく、発話した単語を採点します。';

  @override
  String get speakingRetry => 'もう一度言う';

  @override
  String get speakingNext => '次へ';

  @override
  String get speakingFinish => '完了';

  @override
  String get speakingOutcomePass => 'よくできました';

  @override
  String get speakingOutcomeNearMiss => 'もう少し';

  @override
  String get speakingOutcomeFail => '不正解';

  @override
  String get speakingEmptySet => 'このストーリーには練習できる長さの文がありません';

  @override
  String get speakingUnavailablePlatform => 'スピーキング練習はAndroidとiOSでのみ利用できます';

  @override
  String get speakingUnavailableRecognizer =>
      'このデバイスで音声認識を利用できないため、スピーキング練習を利用できません';

  @override
  String get speakingUnavailableNoVoice =>
      'このストーリーの言語の音声合成音声が利用できないため、文を再生できません';

  @override
  String get speakingUnavailableLocale => 'このデバイスの音声認識はこのストーリーの言語に対応していません';

  @override
  String get audioPreparationFailed => '音声の準備に失敗しました。もう一度お試しください。';

  @override
  String get speakingTryAgain => 'もう一度試す';

  @override
  String get speakingPermissionTitle => 'マイクへのアクセス';

  @override
  String get speakingPermissionRationale =>
      '文を言う間、録音するためマイクが必要です。認識はプラットフォームの音声認識機能で行われ、音声がプラットフォーム提供元に送信される場合があります。';

  @override
  String get speakingPermissionAllow => 'マイクを許可';

  @override
  String get speakingPermissionCancel => '今はしない';

  @override
  String get speakingPermissionDenied => 'スピーキング練習にはマイクへのアクセスが必要です';

  @override
  String get speakingPermissionPermanentlyDenied =>
      'このアプリのマイクへのアクセスがオフになっています。設定で許可してから戻ってください。';

  @override
  String get speakingOpenSettings => '設定を開く';

  @override
  String get speakingErrorNoSpeech =>
      '何も聞き取れませんでした。「録音」をタップして、もう少し大きな声で文を言ってください。';

  @override
  String get speakingErrorBusy => '音声認識が使用中です。少し待ってからもう一度お試しください。';

  @override
  String get speakingErrorNoMic => 'マイクを現在利用できません。';

  @override
  String get speakingErrorNetwork => '音声認識には現在ネットワーク接続が必要です。';

  @override
  String get speakingErrorLanguage => '音声認識でこのストーリーの言語を認識できません。';

  @override
  String get speakingErrorOther => '音声認識に失敗しました。もう一度お試しください。';

  @override
  String get speakingSummaryTitle => 'セット完了';

  @override
  String get speakingSummaryScoreLabel => '上手に言えました';

  @override
  String get speakingRestart => 'もう一度練習';

  @override
  String get practiceModeRead => '読む';

  @override
  String get practiceModeListen => '聞く';

  @override
  String get practiceModeSpeak => '話す';

  @override
  String practiceModeChanged(String mode) {
    return '$modeモード';
  }

  @override
  String get storyAutoRepeat => '各文を2回繰り返す';

  @override
  String get storyAutoAdvance => '次の文に進む';

  @override
  String get practiceWordTooltip => 'この単語を練習';

  @override
  String get practiceWordSearching => 'この単語を使ったストーリーを探しています…';

  @override
  String get practiceWordNoStoryTitle => 'まだストーリーはありません';

  @override
  String practiceWordNoStoryMessage(String word) {
    return 'あなたのストーリーにはまだ「$word」が使われていません。今すぐ生成しますか？';
  }

  @override
  String get practiceWordGenerating => 'ストーリーを生成中…';

  @override
  String get practiceWordGenerateFailed => 'この単語のストーリーを生成できませんでした';

  @override
  String get subscriptionTitle => 'サブスクリプション';

  @override
  String get subscriptionSettingsEntry => 'プレミアムサブスクリプション';

  @override
  String get subscriptionPremiumPlan => 'プレミアムプラン';

  @override
  String get subscriptionFreePlan => '無料プラン';

  @override
  String get subscriptionUnlimited => '語彙を無制限で保存';

  @override
  String subscriptionExpiresOn(String date) {
    return '有効期限：$date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count語 · 無制限プランにアップグレード';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap語';
  }

  @override
  String get subscriptionMonthly => '月額';

  @override
  String get subscriptionYearly => '年額';

  @override
  String get subscribeButton => '購読する';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get subscriptionProductsUnavailable => 'サブスクリプション価格を一時的に取得できません。';

  @override
  String get subscriptionAutoRenewDisclosure =>
      '確認時にApple IDへ請求されます。現在の期間終了の24時間前までに自動更新をオフにしない限り、サブスクリプションは自動更新されます。';

  @override
  String get subscriptionManageCancellation =>
      'Apple IDアカウント設定でサブスクリプションを管理またはキャンセルできます。';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get subscriptionLinkFailed => '法的リンクを開けませんでした。';

  @override
  String get subscriptionUnavailablePlatform =>
      'このプラットフォームではまだサブスクリプションを利用できません。';

  @override
  String get subscriptionVerificationFailed =>
      '購入を確認できませんでした。プレミアムには変更されていません。';

  @override
  String get subscriptionPurchaseFailed => '購入を完了できませんでした。';

  @override
  String get subscriptionCancelled => '購入をキャンセルしました。';

  @override
  String get dontHaveAccountRegister => 'アカウントをお持ちでないですか？登録';

  @override
  String get pleaseEnterEmail => 'メールアドレスを入力してください';

  @override
  String get pleaseConfirmPassword => 'パスワードを確認してください';

  @override
  String get emptyLanguageListFallback => '言語リストが空のため、代替リストを使用します。';

  @override
  String get registrationSuccessful => '登録に成功しました！ようこそ。';

  @override
  String get wordDeletedSuccessfully => '単語を削除しました';

  @override
  String get readStatus => '既読';

  @override
  String get unreadStatus => '未読';

  @override
  String moreWords(int count) {
    return '+$count語';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のストーリーを生成しました！',
      one: '1件のストーリーを生成しました！',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription => '学習言語の単語を使って学習ストーリーを作成します。';

  @override
  String get generateStoriesTip =>
      'ヒント：最適な結果を得るには1～10語を使用してください。単語が多いと複数のストーリーが作成されます。';

  @override
  String get vocabularySharePrefix => '語彙：';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の新しいストーリーを生成しました！',
      one: '1件の新しいストーリーを生成しました！',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'お気に入りに追加';

  @override
  String get removeFromFavorites => 'お気に入りから削除';

  @override
  String get storyVocabularyWords => '語彙';

  @override
  String createdAt(String date) {
    return '作成日時：$date';
  }

  @override
  String readAt(String date) {
    return '既読日時：$date';
  }

  @override
  String generatedBy(String model) {
    return '生成元：$model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count語を学習しました',
      one: '1語を学習しました',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return 'バージョン：$version';
  }

  @override
  String get loginRequired => 'ログインが必要です';

  @override
  String get loginRequiredMessage => 'アカウントを削除するにはログインが必要です。先にログインしてください。';

  @override
  String get reportContent => '報告';

  @override
  String get reportContentTitle => 'AI 生成コンテンツを報告';

  @override
  String get reportContentDescription =>
      '入力済みのメールが開きます。内容を確認し、「送信」をタップして報告してください。';

  @override
  String get reportReasonLabel => '理由';

  @override
  String get reportReasonOffensive => '不快な内容';

  @override
  String get reportReasonWrong => '誤りまたは誤解を招く内容';

  @override
  String get reportReasonOther => 'その他';

  @override
  String get reportNoteLabel => '追加メモ（任意）';

  @override
  String get reportNoteHint => 'チームへの補足を入力';

  @override
  String get reportOpenEmail => 'メールを開く';

  @override
  String get reportEmailOpened => '報告メールを開きました。「送信」をタップしてください。';

  @override
  String get reportEmailFailed => 'メールアプリを開けませんでした。報告は送信されていません。';

  @override
  String get continueWithGoogle => 'Google で続行';

  @override
  String get googleSignInFailed => 'Google ログインに失敗しました。';

  @override
  String get googleSignInUnavailable => 'このビルドでは Google ログインを利用できません。';

  @override
  String get googleSignInCanceled => 'Google ログインをキャンセルしました。';

  @override
  String get verifyEmail => 'メールアドレスを確認';

  @override
  String get verifyEmailSubtitle => 'メールアドレスに確認リンクを送信します。';

  @override
  String get verificationEmailSent => '確認メールを送信しました。';

  @override
  String get verificationEmailSendFailed => '確認メールを送信できませんでした。';

  @override
  String get signInWithApple => 'Apple でサインイン';

  @override
  String get appleSignInFailed => 'Apple ログインに失敗しました。';

  @override
  String get appleSignInUnavailable => 'このビルドでは Apple ログインを利用できません。';

  @override
  String get appleSignInCanceled => 'Apple ログインをキャンセルしました。';

  @override
  String get websiteLabel => 'ウェブサイト：';
}
