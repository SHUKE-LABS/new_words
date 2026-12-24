// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get loginScreenTitle => '로그인 / 회원가입';

  @override
  String get emailLabel => '이메일';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get loginButton => '로그인';

  @override
  String get loginSuccessful => '로그인 성공';

  @override
  String get logoutButton => '로그아웃';

  @override
  String get invalidCredentials => '잘못된 인증 정보';

  @override
  String get anErrorOccurred => '오류가 발생했습니다';

  @override
  String get pleaseEnterEmailAndPassword => '이메일과 비밀번호를 입력하세요';

  @override
  String get settingsTitle => '설정';

  @override
  String get nativeLanguage => '모국어';

  @override
  String get learningLanguage => '학습 언어';

  @override
  String get readAloudVoice => '읽어주기 음성';

  @override
  String get readAloudVoiceAutomatic => '자동(최적 음성)';

  @override
  String get readAloudVoiceUnavailable => '이 기기에서 사용할 수 있는 음성이 없습니다';

  @override
  String get readAloudVoiceNeedsConnection => '인터넷 필요';

  @override
  String get ttsVoiceMissingTitle => '음성이 설치되지 않음';

  @override
  String ttsVoiceMissingMessage(String language) {
    return '사용할 수 있는 $language 텍스트 음성 변환 음성이 설치되어 있지 않습니다. 음성 설치 프로그램을 열어 다운로드한 뒤 다시 시도하세요.';
  }

  @override
  String get ttsVoiceInstallButton => '음성 설치';

  @override
  String get ttsVoiceQueryFailed => '설치된 음성을 확인할 수 없습니다. 다시 시도하세요.';

  @override
  String ttsVoiceInstallFailed(String language) {
    return '음성 설치 프로그램을 열 수 없습니다. 기기의 텍스트 음성 변환 설정에서 $language 음성을 설치한 뒤 다시 시도하세요.';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return '설정 > 손쉬운 사용 > 읽기 및 말하기(이전 시스템에서는 말하기 콘텐츠) > 음성을 열고 $language 음성을 다운로드한 뒤 다시 시도하세요.';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return '기기의 텍스트 음성 변환 설정을 열고 $language 음성을 설치한 뒤 다시 시도하세요.';
  }

  @override
  String get uiLanguage => 'App 언어';

  @override
  String get themeMode => '테마';

  @override
  String get themeModeSystem => '시스템';

  @override
  String get themeModeLight => '라이트';

  @override
  String get themeModeDark => '다크';

  @override
  String get loading => '로딩 중...';

  @override
  String get notSet => '설정되지 않음';

  @override
  String get languagesUpdatedSuccessfully => '언어가 성공적으로 업데이트되었습니다';

  @override
  String get uiLanguageUpdatedSuccessfully => '앱 언어가 성공적으로 업데이트되었습니다';

  @override
  String get loginTitle => '로그인';

  @override
  String get registerTitle => '회원가입';

  @override
  String get confirmPasswordLabel => '비밀번호 확인';

  @override
  String get registerButton => '회원가입';

  @override
  String get alreadyHaveAccountLogin => '이미 계정이 있으신가요? 로그인';

  @override
  String get pleaseSelectLanguage => '언어를 선택하세요';

  @override
  String get nativeLanguageHint => '어떤 언어를 사용하시나요?';

  @override
  String get learningLanguageHint => '어떤 언어를 배우고 싶으신가요?';

  @override
  String get loadingLanguagesAccessibility => '언어 로딩 중...';

  @override
  String get newWordsTab => '새 단어';

  @override
  String get memoriesTab => '복습';

  @override
  String get storiesTab => '스토리';

  @override
  String get settingsTab => '설정';

  @override
  String get newWordsTitle => '새 단어';

  @override
  String get memoriesTitle => '복습';

  @override
  String get storiesTitle => '스토리';

  @override
  String get homeTitle => '홈';

  @override
  String get dailyWordsTitle => '오늘의 단어';

  @override
  String get cancelButton => '취소';

  @override
  String get deleteButton => '삭제';

  @override
  String get saveButton => '저장';

  @override
  String get retryButton => '다시 시도';

  @override
  String get refreshButton => '새 설명';

  @override
  String get refreshListButton => '새로고침';

  @override
  String get okButton => '확인';

  @override
  String get confirmButton => '확인';

  @override
  String get generateButton => '생성';

  @override
  String get addWordConfirmButton => '추가';

  @override
  String get lookupWordTitle => '단어 설명';

  @override
  String get addToMyWordsButton => '내 단어에 추가';

  @override
  String get addedButton => '추가됨';

  @override
  String get closeButton => '닫기';

  @override
  String get searchButton => '검색';

  @override
  String get goButton => '실행';

  @override
  String get errorPrefix => '오류:';

  @override
  String get failedToDeleteWord => '단어 삭제 실패';

  @override
  String get deleteWordTitle => '단어 삭제';

  @override
  String get deleteWordConfirmation => '이 단어를 삭제하시겠습니까?';

  @override
  String get noWordsYet => '아직 추가된 단어가 없습니다. +를 눌러 첫 번째 단어를 추가하세요!';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 복습할 단어 $count개',
      one: '오늘 복습할 단어 1개',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => '새 단어 추가';

  @override
  String get quickAddWordAction => '단어 추가';

  @override
  String get myStoriesTab => '내 스토리';

  @override
  String get discoverTab => '발견';

  @override
  String get favoritesTab => '즐겨찾기';

  @override
  String get generateStoriesTooltip => '스토리 생성';

  @override
  String get noStoriesYet => '아직 스토리가 없습니다. +를 눌러 첫 번째 스토리를 생성하세요!';

  @override
  String get noDiscoverStories => '아직 발견할 스토리가 없습니다.';

  @override
  String get noFavoriteStories => '아직 즐겨찾기 스토리가 없습니다. 하트 아이콘을 눌러 스토리를 저장하세요!';

  @override
  String get storyTitle => '스토리';

  @override
  String get shareStoryTooltip => '스토리 공유';

  @override
  String get regenerateWithSameWordsTooltip => '같은 단어로 재생성';

  @override
  String get regenerateStoryTitle => '스토리 재생성';

  @override
  String get regenerateButton => '재생성';

  @override
  String get storyCopiedToClipboard => '스토리가 클립보드에 복사되었습니다!';

  @override
  String get generateStoriesTitle => '스토리 생성';

  @override
  String get useRecentVocabularyTitle => '최근 어휘 사용';

  @override
  String get useRecentVocabularySubtitle => '최근 추가한 단어로 스토리 생성';

  @override
  String get customWordsTitle => '사용자 정의 단어';

  @override
  String get customWordsSubtitle => '스토리에 사용할 단어 직접 지정';

  @override
  String get wordsCommaSeparatedLabel => '단어 (쉼표로 구분)';

  @override
  String get wordsHintText => '모험, 산, 발견';

  @override
  String get generatingText => '생성 중...';

  @override
  String get noMemoriesYet => '아직 복습할 내용이 없습니다';

  @override
  String get startLearningWords => '단어 학습을 시작하여 간격 반복 복습을 확인하세요!';

  @override
  String get failedToLoadMemories => '복습 내용 로드 실패';

  @override
  String get failedToLoadWords => '단어 로드 실패';

  @override
  String get noWordsFound => '단어를 찾을 수 없습니다';

  @override
  String get noWordsOnDate => '이 날짜에 학습한 단어가 없습니다.';

  @override
  String get generatedByPrefix => '생성자:';

  @override
  String get unknownModel => '알 수 없음';

  @override
  String get refreshingText => '새로고침 중...';

  @override
  String get explanationRefreshedSuccessfully => '설명이 성공적으로 새로고침되었습니다';

  @override
  String get defaultExplanationUpdated => '기본 설명이 업데이트되었습니다';

  @override
  String get failedToUpdateDefault => '기본값 업데이트 실패';

  @override
  String get newExplanationGenerated => '새로운 설명이 성공적으로 생성되었습니다';

  @override
  String get preferred => '선호';

  @override
  String get setAsPreferred => '선호로 설정';

  @override
  String get resetToAutoDetect => '자동 감지로 재설정';

  @override
  String get languageResetToAutoDetect => '언어가 자동 감지로 재설정되었습니다';

  @override
  String get autoDetection => '자동 감지';

  @override
  String get changeLanguagesTitle => '언어 변경';

  @override
  String get chooseLanguagesTitle => '언어 선택';

  @override
  String get loadingLanguagesText => '언어 로딩 중...';

  @override
  String get nativeLanguageLabel => '모국어';

  @override
  String get learningLanguageLabel => '학습 언어';

  @override
  String get usingOfflineLanguageList => '오프라인 언어 목록 사용';

  @override
  String get failedToUpdateLanguages => '언어 업데이트 실패:';

  @override
  String get gotNewWordTitle => '새로운 단어가 있나요?';

  @override
  String get enterWordOrPhrase => '단어나 구문을 입력하세요.';

  @override
  String get tooLongMaxCharacters => '너무 깁니다 -- 최대 100자.';

  @override
  String get needsAtLeastOneLetter => '최소 한 글자가 필요합니다.';

  @override
  String get couldNotAddWord => '단어를 추가할 수 없습니다:';

  @override
  String get pleaseEnterEmailOrUsername => '이메일 또는 사용자명을 입력하세요';

  @override
  String get pleaseEnterValidEmail => '유효한 이메일을 입력하세요';

  @override
  String get pleaseEnterPassword => '비밀번호를 입력하세요';

  @override
  String get loginFailed => '로그인에 실패했습니다. 다시 시도해주세요.';

  @override
  String get unexpectedError => '예상치 못한 오류가 발생했습니다:';

  @override
  String get couldNotLoadLanguages => '언어를 로드할 수 없습니다. 기본 목록을 사용합니다.';

  @override
  String get passwordMinLength => '비밀번호는 최소 6자 이상이어야 합니다';

  @override
  String get passwordsDoNotMatch => '비밀번호가 일치하지 않습니다';

  @override
  String get pleaseSelectBothLanguages => '모국어와 학습 언어를 모두 선택하세요.';

  @override
  String get registrationFailed => '회원가입에 실패했습니다. 다시 시도해주세요.';

  @override
  String get errorLoadingStories => '스토리 로딩 오류';

  @override
  String get failedToGenerateStories => '스토리 생성 실패:';

  @override
  String get pleaseEnterAtLeastOneWord => '최소 한 개의 단어를 입력하세요';

  @override
  String get regenerateStoryDescription => '동일한 어휘 단어를 사용하여 새로운 스토리를 생성합니다:';

  @override
  String get regenerateStoryWarning => '몇 분이 걸릴 수 있습니다. 계속하시겠습니까?';

  @override
  String get failedToRegenerateStories => '스토리 재생성 실패:';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountSubtitle => '계정과 모든 데이터를 영구적으로 삭제';

  @override
  String get deleteAccountWarning =>
      '이 작업은 취소할 수 없습니다. 계정과 관련된 모든 데이터가 영구적으로 삭제됩니다.';

  @override
  String get deleteAccountDataList => '다음 데이터가 삭제됩니다:';

  @override
  String get deleteAccountData => '계정 정보(이메일, 비밀번호)';

  @override
  String get deleteSettingsData => '사용자 설정과 기본 설정';

  @override
  String get deleteVocabularyData => '어휘 단어와 진도';

  @override
  String get deleteStoriesData => '스토리와 즐겨찾기';

  @override
  String get deleteLearningProgressData => '학습 진도와 통계';

  @override
  String get deleteAccountFinalWarning => '이 작업은 영구적이며 되돌릴 수 없습니다!';

  @override
  String get deleteAccountConfirm => '계정 삭제';

  @override
  String get deletingAccount => '계정 삭제 중...';

  @override
  String get accountDeletedSuccessfully => '계정이 성공적으로 삭제되었습니다';

  @override
  String get accountDeletionFailed => '계정 삭제 실패';

  @override
  String get deleteAccountPasswordPrompt => '삭제를 확인하려면 비밀번호를 입력하세요.';

  @override
  String get deleteAccountSubscriptionWarning =>
      '계정을 삭제해도 App Store 또는 Google Play 구독은 취소되지 않습니다. 스토어에서 취소하세요.';

  @override
  String get deleteAccountProfileLoadFailed => '계정 정보를 불러오지 못했습니다. 다시 시도해 주세요.';

  @override
  String get privacyPolicy => '개인정보 보호정책';

  @override
  String get privacyPolicySubtitle => '정보 수집, 사용, 보호 방법 알아보기';

  @override
  String get lastUpdated => '최종 업데이트';

  @override
  String get tableOfContents => '목차';

  @override
  String get informationWeCollect => '수집하는 정보';

  @override
  String get howWeUseInformation => '정보 사용 방법';

  @override
  String get dataStorageAndSecurity => '데이터 저장 및 보안';

  @override
  String get thirdPartyServices => '타사 서비스';

  @override
  String get aiContentReports => 'AI 생성 콘텐츠 신고';

  @override
  String get yourRights => '귀하의 권리';

  @override
  String get contactInformation => '연락처 정보';

  @override
  String get policyUpdates => '정책 업데이트';

  @override
  String get informationWeCollectDescription =>
      'New Words 어휘 학습 앱을 사용할 때 귀하가 직접 제공하는 정보를 수집합니다.';

  @override
  String get personalInformation => '개인 정보';

  @override
  String get emailAddress => '이메일 주소(계정 생성 및 인증용)';

  @override
  String get passwordEncrypted => '비밀번호(암호화되어 안전하게 저장됨)';

  @override
  String get languagePreferences => '모국어 및 학습 언어 기본 설정';

  @override
  String get learningData => '학습 데이터';

  @override
  String get vocabularyWords => '학습을 위해 추가한 어휘 단어';

  @override
  String get aiGeneratedExplanations => 'AI 생성 설명 및 스토리';

  @override
  String get learningProgress => '학습 진도 및 통계';

  @override
  String get storiesAndFavorites => '생성한 스토리와 즐겨찾기';

  @override
  String get howWeUseInformationDescription =>
      '수집한 정보를 어휘 학습 서비스를 제공, 유지 및 개선하는 데 사용합니다.';

  @override
  String get provideAppFunctionality => '앱의 핵심 기능 및 특성 제공';

  @override
  String get generateAIExplanations => 'AI 기반 단어 설명 및 스토리 생성';

  @override
  String get trackLearningProgress => '학습 진도 및 어휘 숙달도 추적';

  @override
  String get manageUserAccount => '사용자 계정 및 인증 관리';

  @override
  String get processSubscriptions => 'Apple App Store를 통한 프리미엄 구독 처리';

  @override
  String get dataStorageDescription => '데이터를 기기와 안전한 서버 모두에 저장합니다.';

  @override
  String get localStorage => '로컬 저장소(기기)';

  @override
  String get authenticationTokens => '인증 토큰 및 세션 데이터';

  @override
  String get userPreferences => '사용자 인터페이스 기본 설정 및 설정';

  @override
  String get appSettings => '앱 구성 및 오프라인 데이터';

  @override
  String get serverStorage => '서버 저장소(암호화되어 안전함)';

  @override
  String get accountInformation => '계정 정보 및 사용자 프로필';

  @override
  String get vocabularyAndProgress => '어휘 단어 및 학습 진도';

  @override
  String get aiGeneratedContent => 'AI 생성 설명 및 스토리';

  @override
  String get thirdPartyServicesDescription =>
      '앱 기능을 제공하기 위해 최소한의 타사 서비스를 사용합니다.';

  @override
  String get aiContentReportsDescription =>
      'AI 생성 콘텐츠에서 신고를 선택하면 앱이 메일 앱에서 미리 작성된 이메일을 엽니다. 초안에는 생성된 텍스트와 추가한 선택적 메모가 포함됩니다. 내용을 확인하고 보내기를 누르면 메일 앱이 귀하의 이메일 주소를 발신자로 하여 newwords.via.stories@gmail.com으로 보냅니다. 제출된 신고는 AI 출력을 검토하는 데 사용합니다.';

  @override
  String get googlePlayBilling => 'Apple App Store: 프리미엄 구독 처리용(Apple 관리)';

  @override
  String get noAnalyticsTracking =>
      '귀하의 개인 정보를 수집하는 분석, 광고 또는 추적 서비스를 사용하지 않습니다.';

  @override
  String get yourRightsDescription => '개인 데이터와 관련하여 다음과 같은 권리가 있습니다:';

  @override
  String get accessYourData => '당사가 보유한 귀하에 대한 모든 데이터 접근 및 확인';

  @override
  String get updateYourInformation => '계정 정보 업데이트 또는 수정';

  @override
  String get deleteYourAccount => '계정과 관련된 모든 데이터 영구 삭제';

  @override
  String get accountDeletionAvailable => '계정 삭제 가능';

  @override
  String get accountDeletionDescription =>
      '안전한 삭제 프로세스를 통해 계정과 모든 데이터를 영구적으로 삭제할 수 있습니다.';

  @override
  String get contactInformationDescription =>
      '이 개인정보 보호정책 또는 데이터 처리 관행에 대한 질문이 있으시면 문의하십시오:';

  @override
  String get policyUpdatesDescription =>
      '이 개인정보 보호정책은 때때로 업데이트될 수 있습니다. 앱에 새로운 개인정보 보호정책을 게시하고 \"최종 업데이트\" 날짜를 업데이트하여 사용자에게 중요한 변경 사항을 알립니다. 변경 후 앱을 계속 사용하면 업데이트된 정책에 동의한 것으로 간주됩니다.';

  @override
  String get pronounceWord => '단어 발음';

  @override
  String get pronounceSentence => '문장 발음';

  @override
  String get sampleSentences => '예문';

  @override
  String get downloadingUpdate => '업데이트 다운로드 중...';

  @override
  String get downloadComplete => '다운로드 완료';

  @override
  String get updateFailed => '업데이트 실패';

  @override
  String get failedToDownload => '업데이트를 다운로드하지 못했습니다';

  @override
  String get failedToInstall => '업데이트를 설치하지 못했습니다';

  @override
  String get storyReadAloud => '소리 내어 읽기';

  @override
  String get storyPausePlayback => '일시정지';

  @override
  String get storyStopPlayback => '중지';

  @override
  String get storyPlaybackSpeed => '재생 속도';

  @override
  String get storyReadAloudUnsupported => '이 기기에서는 소리 내어 읽기를 사용할 수 없습니다';

  @override
  String get storyReadAloudNoVoices => '이 기기에 TTS 음성이 설치되어 있지 않습니다';

  @override
  String get storyReadAloudEmptyStory => '이 스토리에는 소리 내어 읽을 내용이 없습니다';

  @override
  String get storyReadAloudLanguageMissing =>
      '이 스토리의 언어에 해당하는 음성이 설치되어 있지 않아 다른 음성이 사용될 수 있습니다';

  @override
  String get listeningTooltip => '듣기 연습';

  @override
  String get listeningDictationPrompt => '전체 문장을 듣고 입력하세요';

  @override
  String get listeningClozePrompt => '듣고 빠진 단어를 입력하세요';

  @override
  String get listeningInputHint => '무엇을 들었나요?';

  @override
  String get listeningPlay => '재생';

  @override
  String get listeningReplay => '다시 재생';

  @override
  String get listeningCheck => '확인';

  @override
  String get listeningShowAnswer => '정답 보기';

  @override
  String get listeningRetry => '다시 시도';

  @override
  String get listeningNext => '다음';

  @override
  String get listeningFinish => '완료';

  @override
  String get listeningOutcomePass => '정답';

  @override
  String get listeningOutcomeNearMiss => '거의 맞았어요';

  @override
  String get listeningOutcomeFail => '아직 정확하지 않아요';

  @override
  String get listeningAnswerShown => '정답 표시됨';

  @override
  String get listeningReferenceLabel => '기준 문장';

  @override
  String get listeningUserAnswerLabel => '내 답변';

  @override
  String get listeningEmptySet => '이 스토리에는 연습할 만큼 긴 문장이 없습니다';

  @override
  String get listeningUnavailableUnsupported =>
      '듣기 연습에는 TTS가 필요하며 이 기기는 TTS를 지원하지 않습니다';

  @override
  String get listeningUnavailableNoVoices =>
      'TTS 음성이 설치되어 있지 않아 듣기 연습을 사용할 수 없습니다';

  @override
  String get listeningUnavailableLanguageMissing =>
      '이 스토리의 언어에 해당하는 음성이 설치되어 있지 않아 듣기 연습을 사용할 수 없습니다';

  @override
  String get listeningSummaryTitle => '세트 완료';

  @override
  String get listeningSummaryScoreLabel => '정답';

  @override
  String get listeningRestart => '다시 연습';

  @override
  String get speakingTooltip => '말하기 연습';

  @override
  String get speakingPrompt => '듣고 문장을 따라 말하세요';

  @override
  String get speakingPlay => '재생';

  @override
  String get speakingReplay => '다시 재생';

  @override
  String get speakingRecord => '녹음';

  @override
  String get speakingStop => '중지';

  @override
  String get speakingRecording => '듣고 있습니다…';

  @override
  String get speakingTranscriptLabel => '인식된 내용';

  @override
  String get speakingReferenceLabel => '문장';

  @override
  String get speakingDiffLabel => '내가 말한 내용과 문장 비교';

  @override
  String get speakingAccuracyLabel => '단어 정확도';

  @override
  String get speakingWordAccuracyNote => '발음이 아니라 말한 단어를 평가합니다.';

  @override
  String get speakingRetry => '다시 말하기';

  @override
  String get speakingNext => '다음';

  @override
  String get speakingFinish => '완료';

  @override
  String get speakingOutcomePass => '잘했어요';

  @override
  String get speakingOutcomeNearMiss => '거의 맞았어요';

  @override
  String get speakingOutcomeFail => '아직 정확하지 않아요';

  @override
  String get speakingEmptySet => '이 스토리에는 연습할 만큼 긴 문장이 없습니다';

  @override
  String get speakingUnavailablePlatform =>
      '말하기 연습은 Android와 iOS에서만 사용할 수 있습니다';

  @override
  String get speakingUnavailableRecognizer =>
      '이 기기에서 음성 인식기를 사용할 수 없어 말하기 연습을 사용할 수 없습니다';

  @override
  String get speakingUnavailableNoVoice =>
      '이 스토리의 언어에 사용할 수 있는 TTS 음성이 없어 문장을 재생할 수 없습니다';

  @override
  String get speakingUnavailableLocale => '이 기기의 음성 인식기는 이 스토리의 언어를 지원하지 않습니다';

  @override
  String get audioPreparationFailed => '오디오 준비에 실패했습니다. 다시 시도해 주세요.';

  @override
  String get speakingTryAgain => '다시 시도';

  @override
  String get speakingPermissionTitle => '마이크 권한';

  @override
  String get speakingPermissionRationale =>
      '문장을 말하는 동안 녹음하려면 마이크가 필요합니다. 인식은 플랫폼 음성 인식기가 수행하며 오디오가 플랫폼 제공업체로 전송될 수 있습니다.';

  @override
  String get speakingPermissionAllow => '마이크 허용';

  @override
  String get speakingPermissionCancel => '나중에';

  @override
  String get speakingPermissionDenied => '말하기 연습에는 마이크 권한이 필요합니다';

  @override
  String get speakingPermissionPermanentlyDenied =>
      '이 앱의 마이크 권한이 꺼져 있습니다. 설정에서 허용한 후 돌아오세요.';

  @override
  String get speakingOpenSettings => '설정 열기';

  @override
  String get speakingErrorNoSpeech =>
      '아무것도 들리지 않았습니다. 녹음을 누르고 조금 더 크게 문장을 말해 보세요.';

  @override
  String get speakingErrorBusy => '음성 인식기가 사용 중입니다. 잠시 기다린 후 다시 시도하세요.';

  @override
  String get speakingErrorNoMic => '현재 마이크를 사용할 수 없습니다.';

  @override
  String get speakingErrorNetwork => '음성 인식에는 지금 네트워크 연결이 필요합니다.';

  @override
  String get speakingErrorLanguage => '음성 인식기가 이 스토리의 언어를 인식할 수 없습니다.';

  @override
  String get speakingErrorOther => '음성 인식에 실패했습니다. 다시 시도하세요.';

  @override
  String get speakingSummaryTitle => '세트 완료';

  @override
  String get speakingSummaryScoreLabel => '잘 말했어요';

  @override
  String get speakingRestart => '다시 연습';

  @override
  String get practiceModeRead => '읽기';

  @override
  String get practiceModeListen => '듣기';

  @override
  String get practiceModeSpeak => '말하기';

  @override
  String practiceModeChanged(String mode) {
    return '$mode 모드';
  }

  @override
  String get storyAutoRepeat => '각 문장 두 번 반복';

  @override
  String get storyAutoAdvance => '다음 문장으로 계속';

  @override
  String get practiceWordTooltip => '이 단어 연습';

  @override
  String get practiceWordSearching => '이 단어가 포함된 스토리를 찾는 중…';

  @override
  String get practiceWordNoStoryTitle => '아직 스토리가 없습니다';

  @override
  String practiceWordNoStoryMessage(String word) {
    return '내 스토리에는 아직 “$word”이(가) 사용되지 않았습니다. 지금 생성할까요?';
  }

  @override
  String get practiceWordGenerating => '스토리 생성 중…';

  @override
  String get practiceWordGenerateFailed => '이 단어의 스토리를 생성하지 못했습니다';

  @override
  String get subscriptionTitle => '구독';

  @override
  String get subscriptionSettingsEntry => '프리미엄 구독';

  @override
  String get subscriptionPremiumPlan => '프리미엄 요금제';

  @override
  String get subscriptionFreePlan => '무료 요금제';

  @override
  String get subscriptionUnlimited => '어휘 무제한';

  @override
  String subscriptionExpiresOn(String date) {
    return '만료일: $date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count개 단어 · 무제한으로 업그레이드';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap개 단어';
  }

  @override
  String get subscriptionMonthly => '월간';

  @override
  String get subscriptionYearly => '연간';

  @override
  String get subscribeButton => '구독하기';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get subscriptionProductsUnavailable => '구독 가격을 일시적으로 사용할 수 없습니다.';

  @override
  String get subscriptionAutoRenewDisclosure =>
      '확인 시 Apple ID로 결제됩니다. 현재 기간 종료 24시간 전까지 자동 갱신을 끄지 않으면 구독이 자동으로 갱신됩니다.';

  @override
  String get subscriptionManageCancellation =>
      'Apple ID 계정 설정에서 구독을 관리하거나 취소할 수 있습니다.';

  @override
  String get termsOfUse => '이용 약관';

  @override
  String get subscriptionLinkFailed => '법률 링크를 열 수 없습니다.';

  @override
  String get subscriptionUnavailablePlatform => '이 플랫폼에서는 아직 구독을 사용할 수 없습니다.';

  @override
  String get subscriptionVerificationFailed =>
      '구매를 확인할 수 없습니다. 계정이 업그레이드되지 않았습니다.';

  @override
  String get subscriptionPurchaseFailed => '구매를 완료할 수 없습니다.';

  @override
  String get subscriptionCancelled => '구매가 취소되었습니다.';

  @override
  String get dontHaveAccountRegister => '계정이 없으신가요? 회원가입';

  @override
  String get pleaseEnterEmail => '이메일을 입력하세요';

  @override
  String get pleaseConfirmPassword => '비밀번호를 확인하세요';

  @override
  String get emptyLanguageListFallback => '언어 목록이 비어 있어 기본 목록을 사용합니다.';

  @override
  String get registrationSuccessful => '가입되었습니다! 환영합니다.';

  @override
  String get wordDeletedSuccessfully => '단어가 삭제되었습니다';

  @override
  String get readStatus => '읽음';

  @override
  String get unreadStatus => '읽지 않음';

  @override
  String moreWords(int count) {
    return '+$count개 단어 더';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '스토리 $count개가 성공적으로 생성되었습니다!',
      one: '스토리 1개가 성공적으로 생성되었습니다!',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription => '학습 언어의 어휘를 사용해 학습 이야기를 만듭니다.';

  @override
  String get generateStoriesTip =>
      '팁: 최상의 결과를 위해 1~10개 단어를 사용하세요. 단어가 많으면 여러 이야기가 만들어집니다.';

  @override
  String get vocabularySharePrefix => '어휘:';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 스토리 $count개가 생성되었습니다!',
      one: '새 스토리 1개가 생성되었습니다!',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => '즐겨찾기에 추가';

  @override
  String get removeFromFavorites => '즐겨찾기에서 삭제';

  @override
  String get storyVocabularyWords => '어휘 단어';

  @override
  String createdAt(String date) {
    return '생성일 $date';
  }

  @override
  String readAt(String date) {
    return '읽은 시간 $date';
  }

  @override
  String generatedBy(String model) {
    return '$model에서 생성';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '단어 $count개를 학습했습니다',
      one: '단어 1개를 학습했습니다',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return '버전: $version';
  }

  @override
  String get loginRequired => '로그인이 필요합니다';

  @override
  String get loginRequiredMessage => '계정을 삭제하려면 로그인해야 합니다. 먼저 로그인하세요.';

  @override
  String get reportContent => '신고';

  @override
  String get reportContentTitle => 'AI 생성 콘텐츠 신고';

  @override
  String get reportContentDescription =>
      '미리 작성된 이메일이 열립니다. 내용을 확인한 뒤 보내기를 눌러 신고를 제출하세요.';

  @override
  String get reportReasonLabel => '사유';

  @override
  String get reportReasonOffensive => '불쾌한 콘텐츠';

  @override
  String get reportReasonWrong => '잘못되었거나 오해의 소지가 있음';

  @override
  String get reportReasonOther => '기타';

  @override
  String get reportNoteLabel => '추가 메모(선택사항)';

  @override
  String get reportNoteHint => '팀에 전달할 맥락을 추가하세요';

  @override
  String get reportOpenEmail => '이메일 열기';

  @override
  String get reportEmailOpened => '신고 이메일을 열었습니다. 보내기를 눌러 제출하세요.';

  @override
  String get reportEmailFailed => '이메일 앱을 열 수 없습니다. 신고가 제출되지 않았습니다.';

  @override
  String get continueWithGoogle => 'Google로 계속하기';

  @override
  String get googleSignInFailed => 'Google 로그인에 실패했습니다.';

  @override
  String get googleSignInUnavailable => '이 빌드에서는 Google 로그인을 사용할 수 없습니다.';

  @override
  String get googleSignInCanceled => 'Google 로그인을 취소했습니다.';

  @override
  String get verifyEmail => '이메일 인증';

  @override
  String get verifyEmailSubtitle => '이메일 주소로 인증 링크를 보냅니다.';

  @override
  String get verificationEmailSent => '인증 이메일을 보냈습니다.';

  @override
  String get verificationEmailSendFailed => '인증 이메일을 보내지 못했습니다.';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get appleSignInFailed => 'Apple 로그인에 실패했습니다.';

  @override
  String get appleSignInUnavailable => '이 빌드에서는 Apple 로그인을 사용할 수 없습니다.';

  @override
  String get appleSignInCanceled => 'Apple 로그인을 취소했습니다.';

  @override
  String get websiteLabel => '웹사이트:';
}
