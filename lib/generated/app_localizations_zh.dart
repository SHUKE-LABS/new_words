// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get loginScreenTitle => '登录 / 注册';

  @override
  String get emailLabel => '电子邮件';

  @override
  String get passwordLabel => '密码';

  @override
  String get loginButton => '登录';

  @override
  String get loginSuccessful => '登录成功';

  @override
  String get logoutButton => '退出登录';

  @override
  String get invalidCredentials => '无效的凭证';

  @override
  String get anErrorOccurred => '发生错误';

  @override
  String get pleaseEnterEmailAndPassword => '请输入电子邮件和密码';

  @override
  String get settingsTitle => '设置';

  @override
  String get nativeLanguage => '母语';

  @override
  String get learningLanguage => '学习语言';

  @override
  String get readAloudVoice => '朗读语音';

  @override
  String get readAloudVoiceAutomatic => '自动（最佳可用）';

  @override
  String get readAloudVoiceUnavailable => '此设备没有可用语音';

  @override
  String get readAloudVoiceNeedsConnection => '需要联网';

  @override
  String get ttsVoiceMissingTitle => '未安装语音';

  @override
  String ttsVoiceMissingMessage(String language) {
    return '未安装可用的 $language 文字转语音。打开语音安装器下载后再试。';
  }

  @override
  String get ttsVoiceInstallButton => '安装语音';

  @override
  String get ttsVoiceQueryFailed => '无法检查已安装的语音，请重试。';

  @override
  String ttsVoiceInstallFailed(String language) {
    return '无法打开语音安装器。请打开设备的文字转语音设置，安装 $language 语音后重试。';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return '打开设置 > 辅助功能 > 朗读与说话（旧版系统为“朗读内容”）> 语音，下载 $language 语音后重试。';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return '请打开设备的文字转语音设置，安装 $language 语音后重试。';
  }

  @override
  String get uiLanguage => 'App 语言';

  @override
  String get themeMode => '主题';

  @override
  String get themeModeSystem => '跟随系统';

  @override
  String get themeModeLight => '浅色';

  @override
  String get themeModeDark => '深色';

  @override
  String get loading => '加载中...';

  @override
  String get notSet => '未设置';

  @override
  String get languagesUpdatedSuccessfully => '语言更新成功';

  @override
  String get uiLanguageUpdatedSuccessfully => 'App 语言更新成功';

  @override
  String get loginTitle => '登录';

  @override
  String get registerTitle => '注册';

  @override
  String get confirmPasswordLabel => '确认密码';

  @override
  String get registerButton => '注册';

  @override
  String get alreadyHaveAccountLogin => '已有账户？登录';

  @override
  String get pleaseSelectLanguage => '请选择一种语言';

  @override
  String get nativeLanguageHint => '你说什么语言？';

  @override
  String get learningLanguageHint => '你想学什么语言？';

  @override
  String get loadingLanguagesAccessibility => '加载语言中...';

  @override
  String get newWordsTab => '新单词';

  @override
  String get memoriesTab => '回顾';

  @override
  String get storiesTab => '故事';

  @override
  String get settingsTab => '设置';

  @override
  String get newWordsTitle => '新单词';

  @override
  String get memoriesTitle => '回顾';

  @override
  String get storiesTitle => '故事';

  @override
  String get homeTitle => '首页';

  @override
  String get dailyWordsTitle => '每日单词';

  @override
  String get cancelButton => '取消';

  @override
  String get deleteButton => '删除';

  @override
  String get saveButton => '保存';

  @override
  String get retryButton => '重试';

  @override
  String get refreshButton => '新解释';

  @override
  String get refreshListButton => '刷新';

  @override
  String get okButton => '确定';

  @override
  String get confirmButton => '确认';

  @override
  String get generateButton => '生成';

  @override
  String get addWordConfirmButton => '添加';

  @override
  String get lookupWordTitle => '单词解释';

  @override
  String get addToMyWordsButton => '添加到我的生词';

  @override
  String get addedButton => '已添加';

  @override
  String get closeButton => '关闭';

  @override
  String get searchButton => '搜索';

  @override
  String get goButton => '前往';

  @override
  String get errorPrefix => '错误：';

  @override
  String get failedToDeleteWord => '删除单词失败';

  @override
  String get deleteWordTitle => '删除单词';

  @override
  String get deleteWordConfirmation => '确定要删除这个单词吗？';

  @override
  String get noWordsYet => '还没有添加单词。点击 + 添加第一个单词！';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天有 $count 个单词待复习',
      one: '今天有 1 个单词待复习',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => '添加新单词';

  @override
  String get quickAddWordAction => '记生词';

  @override
  String get myStoriesTab => '我的故事';

  @override
  String get discoverTab => '发现';

  @override
  String get favoritesTab => '收藏';

  @override
  String get generateStoriesTooltip => '生成故事';

  @override
  String get noStoriesYet => '还没有故事。点击 + 生成第一个故事！';

  @override
  String get noDiscoverStories => '暂无可发现的故事。';

  @override
  String get noFavoriteStories => '还没有收藏的故事。点击爱心图标保存故事！';

  @override
  String get storyTitle => '故事';

  @override
  String get shareStoryTooltip => '分享故事';

  @override
  String get regenerateWithSameWordsTooltip => '用相同单词重新生成';

  @override
  String get regenerateStoryTitle => '重新生成故事';

  @override
  String get regenerateButton => '重新生成';

  @override
  String get storyCopiedToClipboard => '故事已复制到剪贴板！';

  @override
  String get generateStoriesTitle => '生成故事';

  @override
  String get useRecentVocabularyTitle => '使用最近的词汇';

  @override
  String get useRecentVocabularySubtitle => '从最近添加的单词生成故事';

  @override
  String get customWordsTitle => '自定义单词';

  @override
  String get customWordsSubtitle => '为故事指定自己的单词';

  @override
  String get wordsCommaSeparatedLabel => '单词（逗号分隔）';

  @override
  String get wordsHintText => '冒险, 山峰, 发现';

  @override
  String get generatingText => '生成中...';

  @override
  String get noMemoriesYet => '还没有记忆';

  @override
  String get startLearningWords => '开始学习单词，在这里查看间隔重复记忆！';

  @override
  String get failedToLoadMemories => '加载记忆失败';

  @override
  String get failedToLoadWords => '加载单词失败';

  @override
  String get noWordsFound => '未找到单词';

  @override
  String get noWordsOnDate => '这个日期没有学习单词。';

  @override
  String get generatedByPrefix => '生成者：';

  @override
  String get unknownModel => '未知';

  @override
  String get refreshingText => '刷新中...';

  @override
  String get explanationRefreshedSuccessfully => '解释刷新成功';

  @override
  String get defaultExplanationUpdated => '默认解释已更新';

  @override
  String get failedToUpdateDefault => '更新默认解释失败';

  @override
  String get newExplanationGenerated => '新解释生成成功';

  @override
  String get preferred => '首选';

  @override
  String get setAsPreferred => '设为首选';

  @override
  String get resetToAutoDetect => '重置为自动检测';

  @override
  String get languageResetToAutoDetect => '语言已重置为自动检测';

  @override
  String get autoDetection => '自动检测';

  @override
  String get changeLanguagesTitle => '更改语言';

  @override
  String get chooseLanguagesTitle => '选择你的语言';

  @override
  String get loadingLanguagesText => '加载语言中...';

  @override
  String get nativeLanguageLabel => '母语';

  @override
  String get learningLanguageLabel => '学习语言';

  @override
  String get usingOfflineLanguageList => '使用离线语言列表';

  @override
  String get failedToUpdateLanguages => '更新语言失败：';

  @override
  String get gotNewWordTitle => '有新单词？';

  @override
  String get enterWordOrPhrase => '输入一个单词或短语。';

  @override
  String get tooLongMaxCharacters => '太长了 -- 最多100个字符。';

  @override
  String get needsAtLeastOneLetter => '至少需要一个字母。';

  @override
  String get couldNotAddWord => '无法添加单词：';

  @override
  String get pleaseEnterEmailOrUsername => '请输入您的邮箱或用户名';

  @override
  String get pleaseEnterValidEmail => '请输入有效的邮箱';

  @override
  String get pleaseEnterPassword => '请输入您的密码';

  @override
  String get loginFailed => '登录失败。请重试。';

  @override
  String get unexpectedError => '发生意外错误：';

  @override
  String get couldNotLoadLanguages => '无法加载语言。使用默认列表。';

  @override
  String get passwordMinLength => '密码至少需要6个字符';

  @override
  String get passwordsDoNotMatch => '密码不匹配';

  @override
  String get pleaseSelectBothLanguages => '请选择母语和学习语言。';

  @override
  String get registrationFailed => '注册失败。请重试。';

  @override
  String get errorLoadingStories => '加载故事错误';

  @override
  String get failedToGenerateStories => '生成故事失败：';

  @override
  String get pleaseEnterAtLeastOneWord => '请至少输入一个单词';

  @override
  String get regenerateStoryDescription => '这将使用相同的词汇生成新故事：';

  @override
  String get regenerateStoryWarning => '这可能需要几分钟。继续？';

  @override
  String get failedToRegenerateStories => '重新生成故事失败：';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get deleteAccountSubtitle => '永久删除您的账户和所有数据';

  @override
  String get deleteAccountWarning => '此操作无法撤销。您的账户和所有相关数据将被永久删除。';

  @override
  String get deleteAccountDataList => '以下数据将被删除：';

  @override
  String get deleteAccountData => '账户信息（邮箱、密码）';

  @override
  String get deleteSettingsData => '用户设置和偏好';

  @override
  String get deleteVocabularyData => '您的词汇和学习进度';

  @override
  String get deleteStoriesData => '您的故事和收藏';

  @override
  String get deleteLearningProgressData => '学习进度和统计';

  @override
  String get deleteAccountFinalWarning => '此操作是永久性的，无法恢复！';

  @override
  String get deleteAccountConfirm => '删除账户';

  @override
  String get deletingAccount => '正在删除账户...';

  @override
  String get accountDeletedSuccessfully => '账户删除成功';

  @override
  String get accountDeletionFailed => '账户删除失败';

  @override
  String get deleteAccountPasswordPrompt => '请输入密码以确认删除。';

  @override
  String get deleteAccountSubscriptionWarning =>
      '删除账户不会取消 App Store 或 Google Play 订阅，请在商店中取消。';

  @override
  String get deleteAccountProfileLoadFailed => '无法加载账户信息，请重试。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicySubtitle => '了解我们如何收集、使用和保护您的信息';

  @override
  String get lastUpdated => '最后更新';

  @override
  String get tableOfContents => '目录';

  @override
  String get informationWeCollect => '我们收集的信息';

  @override
  String get howWeUseInformation => '我们如何使用信息';

  @override
  String get dataStorageAndSecurity => '数据存储与安全';

  @override
  String get thirdPartyServices => '第三方服务';

  @override
  String get aiContentReports => 'AI 生成内容举报';

  @override
  String get yourRights => '您的权利';

  @override
  String get contactInformation => '联系信息';

  @override
  String get policyUpdates => '政策更新';

  @override
  String get informationWeCollectDescription => '当您使用新词汇学习应用时，我们收集您直接提供给我们的信息。';

  @override
  String get personalInformation => '个人信息';

  @override
  String get emailAddress => '电子邮件地址（用于账户创建和身份验证）';

  @override
  String get passwordEncrypted => '密码（加密并安全存储）';

  @override
  String get languagePreferences => '母语和学习语言偏好';

  @override
  String get learningData => '学习数据';

  @override
  String get vocabularyWords => '您添加学习的词汇单词';

  @override
  String get aiGeneratedExplanations => 'AI生成的解释和故事';

  @override
  String get learningProgress => '学习进度和统计';

  @override
  String get storiesAndFavorites => '您创建的故事和收藏';

  @override
  String get howWeUseInformationDescription => '我们使用收集的信息来提供、维护和改善我们的词汇学习服务。';

  @override
  String get provideAppFunctionality => '提供核心应用功能和特性';

  @override
  String get generateAIExplanations => '生成AI驱动的单词解释和故事';

  @override
  String get trackLearningProgress => '跟踪您的学习进度和词汇掌握情况';

  @override
  String get manageUserAccount => '管理您的用户账户和身份验证';

  @override
  String get processSubscriptions => '通过 Apple App Store 处理高级订阅';

  @override
  String get dataStorageDescription => '我们将您的数据存储在您的设备本地和我们的安全服务器上。';

  @override
  String get localStorage => '本地存储（在您的设备上）';

  @override
  String get authenticationTokens => '身份验证令牌和会话数据';

  @override
  String get userPreferences => '用户界面偏好和设置';

  @override
  String get appSettings => '应用配置和离线数据';

  @override
  String get serverStorage => '服务器存储（加密且安全）';

  @override
  String get accountInformation => '账户信息和用户资料';

  @override
  String get vocabularyAndProgress => '词汇单词和学习进度';

  @override
  String get aiGeneratedContent => 'AI生成的解释和故事';

  @override
  String get thirdPartyServicesDescription => '我们使用最少的第三方服务来提供应用功能。';

  @override
  String get aiContentReportsDescription =>
      '当您选择举报 AI 生成内容时，应用会在您的邮件应用中打开一封预填邮件。草稿包含生成的文本以及您添加的任何可选备注。您检查内容并点击“发送”后，邮件应用会使用您的电子邮件地址作为发件人，将邮件发送至 newwords.via.stories@gmail.com。我们会使用已提交的举报来审核 AI 输出。';

  @override
  String get googlePlayBilling => 'Apple App Store：用于处理高级订阅（由 Apple 处理）';

  @override
  String get noAnalyticsTracking => '我们不使用收集您个人信息的分析、广告或跟踪服务。';

  @override
  String get yourRightsDescription => '您对个人数据拥有以下权利：';

  @override
  String get accessYourData => '访问和查看我们拥有的关于您的所有数据';

  @override
  String get updateYourInformation => '更新或更正您的账户信息';

  @override
  String get deleteYourAccount => '永久删除您的账户和所有关联数据';

  @override
  String get accountDeletionAvailable => '提供账户删除功能';

  @override
  String get accountDeletionDescription => '您可以通过我们的安全删除流程永久删除您的账户和所有数据。';

  @override
  String get contactInformationDescription => '如果您对本隐私政策或我们的数据做法有疑问，请联系我们：';

  @override
  String get policyUpdatesDescription =>
      '我们可能会不时更新本隐私政策。我们将通过在应用中发布新的隐私政策并更新「最后更新」日期来通知用户任何重大更改。更改后继续使用应用即表示接受更新后的政策。';

  @override
  String get pronounceWord => '朗读单词';

  @override
  String get pronounceSentence => '朗读句子';

  @override
  String get sampleSentences => '例句';

  @override
  String get downloadingUpdate => '下载更新中...';

  @override
  String get downloadComplete => '下载完成';

  @override
  String get updateFailed => '更新失败';

  @override
  String get failedToDownload => '下载更新失败';

  @override
  String get failedToInstall => '安装更新失败';

  @override
  String get storyReadAloud => '朗读';

  @override
  String get storyPausePlayback => '暂停';

  @override
  String get storyStopPlayback => '停止';

  @override
  String get storyPlaybackSpeed => '播放速度';

  @override
  String get storyReadAloudUnsupported => '此设备不支持朗读';

  @override
  String get storyReadAloudNoVoices => '此设备未安装语音合成语音包';

  @override
  String get storyReadAloudEmptyStory => '这个故事没有可朗读的内容';

  @override
  String get storyReadAloudLanguageMissing => '未安装该故事语言的语音包，可能会使用其他语音朗读';

  @override
  String get listeningTooltip => '听力练习';

  @override
  String get listeningDictationPrompt => '听音并输入整句';

  @override
  String get listeningClozePrompt => '听音并输入缺失的词';

  @override
  String get listeningInputHint => '你听到了什么？';

  @override
  String get listeningPlay => '播放';

  @override
  String get listeningReplay => '重播';

  @override
  String get listeningCheck => '检查';

  @override
  String get listeningShowAnswer => '显示答案';

  @override
  String get listeningRetry => '重试';

  @override
  String get listeningNext => '下一题';

  @override
  String get listeningFinish => '完成';

  @override
  String get listeningOutcomePass => '正确';

  @override
  String get listeningOutcomeNearMiss => '就差一点';

  @override
  String get listeningOutcomeFail => '还不对';

  @override
  String get listeningAnswerShown => '已显示答案';

  @override
  String get listeningReferenceLabel => '参考答案';

  @override
  String get listeningUserAnswerLabel => '你的答案';

  @override
  String get listeningEmptySet => '这个故事没有足够长的句子可供练习';

  @override
  String get listeningUnavailableUnsupported => '听力练习需要语音合成，此设备不支持';

  @override
  String get listeningUnavailableNoVoices => '此设备未安装语音合成语音包，无法进行听力练习';

  @override
  String get listeningUnavailableLanguageMissing => '未安装该故事语言的语音包，无法进行听力练习';

  @override
  String get listeningSummaryTitle => '本组完成';

  @override
  String get listeningSummaryScoreLabel => '正确';

  @override
  String get listeningRestart => '再练一次';

  @override
  String get speakingTooltip => '口语练习';

  @override
  String get speakingPrompt => '先听，再把句子说出来';

  @override
  String get speakingPlay => '播放';

  @override
  String get speakingReplay => '重播';

  @override
  String get speakingRecord => '录音';

  @override
  String get speakingStop => '停止';

  @override
  String get speakingRecording => '正在聆听…';

  @override
  String get speakingTranscriptLabel => '识别结果';

  @override
  String get speakingReferenceLabel => '原句';

  @override
  String get speakingDiffLabel => '你说的内容与原句对比';

  @override
  String get speakingAccuracyLabel => '用词准确率';

  @override
  String get speakingWordAccuracyNote => '只评分你说出的词，不评估发音。';

  @override
  String get speakingRetry => '再说一次';

  @override
  String get speakingNext => '下一句';

  @override
  String get speakingFinish => '完成';

  @override
  String get speakingOutcomePass => '说得很好';

  @override
  String get speakingOutcomeNearMiss => '就差一点';

  @override
  String get speakingOutcomeFail => '还不对';

  @override
  String get speakingEmptySet => '这个故事没有足够长的句子可供练习';

  @override
  String get speakingUnavailablePlatform => '口语练习仅支持 Android 和 iOS';

  @override
  String get speakingUnavailableRecognizer => '此设备没有可用的语音识别引擎，无法进行口语练习';

  @override
  String get speakingUnavailableNoVoice => '没有该故事语言的语音合成语音包，无法播放原句';

  @override
  String get speakingUnavailableLocale => '此设备的语音识别引擎不支持该故事的语言';

  @override
  String get audioPreparationFailed => '音频准备失败，请重试。';

  @override
  String get speakingTryAgain => '重试';

  @override
  String get speakingPermissionTitle => '麦克风权限';

  @override
  String get speakingPermissionRationale =>
      '口语练习需要在你朗读时录音，因此需要麦克风权限。识别由系统语音识别引擎完成，它可能会将音频上传给平台厂商。';

  @override
  String get speakingPermissionAllow => '开启麦克风';

  @override
  String get speakingPermissionCancel => '暂不开启';

  @override
  String get speakingPermissionDenied => '口语练习需要麦克风权限';

  @override
  String get speakingPermissionPermanentlyDenied => '此应用的麦克风权限已关闭。请在设置中开启后返回。';

  @override
  String get speakingOpenSettings => '打开设置';

  @override
  String get speakingErrorNoSpeech => '没有听到声音。请点“录音”并稍大声地说出句子。';

  @override
  String get speakingErrorBusy => '语音识别引擎正忙，请稍后重试。';

  @override
  String get speakingErrorNoMic => '麦克风当前不可用。';

  @override
  String get speakingErrorNetwork => '语音识别当前需要网络连接。';

  @override
  String get speakingErrorLanguage => '语音识别引擎无法识别该故事的语言。';

  @override
  String get speakingErrorOther => '语音识别失败，请重试。';

  @override
  String get speakingSummaryTitle => '本组完成';

  @override
  String get speakingSummaryScoreLabel => '说得好';

  @override
  String get speakingRestart => '再练一次';

  @override
  String get practiceModeRead => '阅读';

  @override
  String get practiceModeListen => '听力';

  @override
  String get practiceModeSpeak => '口语';

  @override
  String practiceModeChanged(String mode) {
    return '$mode模式';
  }

  @override
  String get storyAutoRepeat => '每句重复两次';

  @override
  String get storyAutoAdvance => '自动接着播下一句';

  @override
  String get practiceWordTooltip => '练习这个词';

  @override
  String get practiceWordSearching => '正在查找包含这个词的故事…';

  @override
  String get practiceWordNoStoryTitle => '还没有相关故事';

  @override
  String practiceWordNoStoryMessage(String word) {
    return '你的故事里还没有用到“$word”，现在生成一篇？';
  }

  @override
  String get practiceWordGenerating => '正在生成故事…';

  @override
  String get practiceWordGenerateFailed => '无法为这个词生成故事';

  @override
  String get subscriptionTitle => '订阅';

  @override
  String get subscriptionSettingsEntry => '高级订阅';

  @override
  String get subscriptionPremiumPlan => '高级方案';

  @override
  String get subscriptionFreePlan => '免费方案';

  @override
  String get subscriptionUnlimited => '词汇无限';

  @override
  String subscriptionExpiresOn(String date) {
    return '到期日：$date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '已有 $count 个词 · 升级后不限量';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap 个词';
  }

  @override
  String get subscriptionMonthly => '每月';

  @override
  String get subscriptionYearly => '每年';

  @override
  String get subscribeButton => '订阅';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get subscriptionProductsUnavailable => '订阅价格暂时不可用。';

  @override
  String get subscriptionAutoRenewDisclosure =>
      '确认后，费用将从您的 Apple ID 扣除。订阅会自动续期，除非您在当前周期结束至少 24 小时前关闭自动续期。';

  @override
  String get subscriptionManageCancellation => '请在 Apple ID 账户设置中管理或取消订阅。';

  @override
  String get termsOfUse => '使用条款';

  @override
  String get subscriptionLinkFailed => '无法打开法律链接。';

  @override
  String get subscriptionUnavailablePlatform => '此平台暂不支持订阅。';

  @override
  String get subscriptionVerificationFailed => '无法验证此次购买，未升级您的账户。';

  @override
  String get subscriptionPurchaseFailed => '购买未完成。';

  @override
  String get subscriptionCancelled => '购买已取消。';

  @override
  String get dontHaveAccountRegister => '还没有账户？注册';

  @override
  String get pleaseEnterEmail => '请输入邮箱';

  @override
  String get pleaseConfirmPassword => '请确认密码';

  @override
  String get emptyLanguageListFallback => '收到的语言列表为空，将使用备用列表。';

  @override
  String get registrationSuccessful => '注册成功！欢迎。';

  @override
  String get wordDeletedSuccessfully => '单词删除成功';

  @override
  String get readStatus => '已读';

  @override
  String get unreadStatus => '未读';

  @override
  String moreWords(int count) {
    return '+$count 个单词';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已成功生成 $count 个故事！',
      one: '已成功生成 1 个故事！',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription => '使用学习语言中的词汇创建学习故事。';

  @override
  String get generateStoriesTip => '提示：使用 1-10 个单词可获得最佳效果。单词越多，生成的故事越多。';

  @override
  String get vocabularySharePrefix => '词汇：';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已生成 $count 个新故事！',
      one: '已生成 1 个新故事！',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => '添加到收藏';

  @override
  String get removeFromFavorites => '从收藏中移除';

  @override
  String get storyVocabularyWords => '词汇';

  @override
  String createdAt(String date) {
    return '创建于 $date';
  }

  @override
  String readAt(String date) {
    return '已读于 $date';
  }

  @override
  String generatedBy(String model) {
    return '生成模型：$model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '学会了 $count 个单词',
      one: '学会了 1 个单词',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return '版本：$version';
  }

  @override
  String get loginRequired => '需要登录';

  @override
  String get loginRequiredMessage => '你必须登录后才能删除账户。请先登录。';

  @override
  String get reportContent => '举报';

  @override
  String get reportContentTitle => '举报 AI 生成内容';

  @override
  String get reportContentDescription => '系统会打开一封预填邮件。请检查内容并点击“发送”提交举报。';

  @override
  String get reportReasonLabel => '原因';

  @override
  String get reportReasonOffensive => '内容令人不适';

  @override
  String get reportReasonWrong => '错误或误导性内容';

  @override
  String get reportReasonOther => '其他';

  @override
  String get reportNoteLabel => '补充说明（可选）';

  @override
  String get reportNoteHint => '为团队补充上下文';

  @override
  String get reportOpenEmail => '打开邮件';

  @override
  String get reportEmailOpened => '举报邮件已打开，请点击“发送”提交。';

  @override
  String get reportEmailFailed => '无法打开邮件应用，举报尚未提交。';

  @override
  String get continueWithGoogle => '使用 Google 继续';

  @override
  String get googleSignInFailed => 'Google 登录失败。';

  @override
  String get googleSignInUnavailable => '此版本不支持 Google 登录。';

  @override
  String get googleSignInCanceled => '已取消 Google 登录。';

  @override
  String get verifyEmail => '验证邮箱';

  @override
  String get verifyEmailSubtitle => '向你的邮箱发送验证链接。';

  @override
  String get verificationEmailSent => '验证邮件已发送。';

  @override
  String get verificationEmailSendFailed => '无法发送验证邮件。';

  @override
  String get signInWithApple => '通过 Apple 登录';

  @override
  String get appleSignInFailed => 'Apple 登录失败。';

  @override
  String get appleSignInUnavailable => '此版本不支持 Apple 登录。';

  @override
  String get appleSignInCanceled => '已取消 Apple 登录。';

  @override
  String get websiteLabel => '网站：';
}
