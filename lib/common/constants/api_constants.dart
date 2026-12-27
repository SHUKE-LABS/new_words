/// Centralized constants for API endpoints, headers, and response fields
///
/// This class contains all API-related constants to eliminate magic strings
/// and ensure consistency across the application.
class ApiConstants {
  // Private constructor to prevent instantiation
  ApiConstants._();

  // ======================
  // API ENDPOINTS
  // ======================

  // Authentication endpoints
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authGoogleLogin = '/Auth/GoogleLogin';
  static const String authAppleLogin = '/Auth/AppleLogin';
  static const String accountRefreshToken = '/account/refreshToken';
  static const String userMyProfile = '/User/MyProfile';
  static const String accountSendVerificationEmail =
      '/Account/SendVerificationEmail';
  static const String accountRequestPasswordReset =
      '/Account/RequestPasswordReset';
  static const String accountSetPassword = '/Account/SetPassword';
  static const String accountUpdateLanguages = '/account/updateLanguages';
  static const String accountDelete = '/account/delete';
  static const String accountSignOutEverywhere = '/account/signOutEverywhere';

  // Settings endpoints
  static const String settingsLanguages = '/settings/languages';
  static const String settingsGetAll = '/settings/getAll';
  static const String settingsUpsert = '/settings/upsert';

  // Stories endpoints
  static const String storiesMyStories = '/stories/MyStories';
  static const String storiesStorySquare = '/stories/StorySquare';
  static const String storiesMyFavorite = '/stories/MyFavorite';
  static const String storiesGenerate = '/stories/Generate';
  static const String storiesToggleFavorite = '/stories/ToggleFavorite';
  static const String storiesMarkAsRead = '/stories/MarkAsRead';

  // Vocabulary endpoints
  static const String vocabularyAdd = '/vocabulary/add';
  static const String vocabularyLookup = '/vocabulary/lookup';
  static const String vocabularyList = '/vocabulary/list';
  static const String vocabularyDelete = '/vocabulary/delete';
  static const String vocabularyRefreshExplanation =
      '/vocabulary/refreshExplanation';
  static const String vocabularyMemories = '/vocabulary/Memories';
  static const String vocabularyMemoriesOn = '/vocabulary/MemoriesOn';
  static const String vocabularyReviewDue = '/vocabulary/Review/Due';
  static const String vocabularyReviewGrade = '/vocabulary/Review/Grade';
  static const String vocabularyExplanations = '/vocabulary/explanations';
  static const String vocabularySwitchExplanation =
      '/vocabulary/switchExplanation';

  // Entitlement endpoints
  static const String entitlementStatus = '/Entitlement/Status';
  static const String entitlementVerifyApple = '/Entitlement/VerifyApple';
  static const String entitlementVerifyGoogle = '/Entitlement/VerifyGoogle';

  // Backend business error codes
  static const int identityNotConfirmedErrorCode = 40301;
  static const int explanationModelsExhaustedErrorCode = 40901;
  static const int passwordAlreadySetErrorCode = 40902;
  static const int freeWordCapReachedErrorCode = 42901;
  static const int appleVerificationFailedErrorCode = 42902;
  static const int lookupRateLimitErrorCode = 42903;
  static const int storyGenerationRateLimitErrorCode = 42904;
  static const int addWordRateLimitErrorCode = 42905;
  static const int failedLoginLimitErrorCode = 42906;
  static const int googleVerificationFailedErrorCode = 42907;

  // ======================
  // HTTP HEADERS
  // ======================

  static const String headerContentType = 'Content-Type';
  static const String headerAuthorization = 'Authorization';
  static const String headerAllowAnonymous = 'AllowAnonymous';
  static const String headerAccept = 'Accept';
  static const String headerUserAgent = 'User-Agent';

  // Header values
  static const String contentTypeJson = 'application/json';
  static const String contentTypeFormData = 'application/x-www-form-urlencoded';
  static const String bearerPrefix = 'Bearer ';
  static const String allowAnonymousValue = 'true';

  // ======================
  // RESPONSE FIELDS
  // ======================

  // Standard response fields
  static const String responseFieldSuccessful = 'successful';
  static const String responseFieldData = 'data';
  static const String responseFieldMessage = 'message';
  static const String responseFieldErrorCode = 'errorCode';

  // Authentication response fields
  static const String responseFieldToken = 'token';
  static const String responseFieldUserId = 'userId';
  static const String responseFieldEmail = 'email';
  static const String responseFieldNativeLanguage = 'nativeLanguage';
  static const String responseFieldCurrentLearningLanguage =
      'currentLearningLanguage';
  static const String responseFieldEmailVerified = 'emailVerified';

  // Pagination fields
  static const String requestFieldPageNumber = 'pageNumber';
  static const String requestFieldPageSize = 'pageSize';
  static const String requestFieldLocalTimezone = 'localTimezone';
  static const String requestFieldYyyyMMdd = 'yyyyMMdd';

  // ======================
  // QUERY PARAMETERS
  // ======================

  // Common query parameters
  static const String paramEmail = 'email';
  static const String paramPassword = 'password';
  static const String paramNativeLanguage = 'nativeLanguage';
  static const String paramLearningLanguage = 'learningLanguage';
  static const String paramIdToken = 'idToken';
  static const String paramNewPassword = 'newPassword';
  static const String paramProvider = 'provider';
  static const String paramAuthorizationCode = 'authorizationCode';
  static const String paramPageNumber = 'pageNumber';
  static const String paramPageSize = 'pageSize';
  static const String paramLocalTimezone = 'localTimezone';
  static const String paramYyyyMMdd = 'yyyyMMdd';

  // ======================
  // DEFAULT VALUES
  // ======================

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  static const int minPageSize = 1;
  static const int defaultTimeout = 30000; // 30 seconds
  static const int longRunningTimeout =
      300000; // 5 minutes for story generation

  // ======================
  // UTILITY METHODS
  // ======================

  /// Get all endpoint paths as a set for validation
  static Set<String> get allEndpoints => {
    authLogin,
    authRegister,
    authGoogleLogin,
    authAppleLogin,
    accountRefreshToken,
    userMyProfile,
    accountSendVerificationEmail,
    accountRequestPasswordReset,
    accountSetPassword,
    accountUpdateLanguages,
    accountDelete,
    accountSignOutEverywhere,
    settingsLanguages,
    settingsGetAll,
    settingsUpsert,
    storiesMyStories,
    storiesStorySquare,
    storiesMyFavorite,
    storiesGenerate,
    storiesToggleFavorite,
    storiesMarkAsRead,
    vocabularyAdd,
    vocabularyLookup,
    vocabularyList,
    vocabularyDelete,
    vocabularyRefreshExplanation,
    vocabularyMemories,
    vocabularyMemoriesOn,
    vocabularyReviewDue,
    vocabularyReviewGrade,
    vocabularyExplanations,
    vocabularySwitchExplanation,
    entitlementStatus,
    entitlementVerifyApple,
    entitlementVerifyGoogle,
  };

  /// Get all header names as a set for validation
  static Set<String> get allHeaders => {
    headerContentType,
    headerAuthorization,
    headerAllowAnonymous,
    headerAccept,
    headerUserAgent,
  };

  /// Get all response field names as a set for validation
  static Set<String> get allResponseFields => {
    responseFieldSuccessful,
    responseFieldData,
    responseFieldMessage,
    responseFieldErrorCode,
    responseFieldToken,
    responseFieldUserId,
    responseFieldEmail,
    responseFieldNativeLanguage,
    responseFieldCurrentLearningLanguage,
    responseFieldEmailVerified,
  };

  /// Validate that an endpoint exists in the defined constants
  static bool isValidEndpoint(String endpoint) {
    return allEndpoints.contains(endpoint);
  }

  /// Get endpoints grouped by category for better organization
  static Map<String, Set<String>> get endpointsByCategory => {
    'authentication': {
      authLogin,
      authRegister,
      authGoogleLogin,
      authAppleLogin,
      accountRefreshToken,
      userMyProfile,
      accountSendVerificationEmail,
      accountRequestPasswordReset,
      accountSetPassword,
      accountUpdateLanguages,
      accountDelete,
      accountSignOutEverywhere,
    },
    'settings': {settingsLanguages, settingsGetAll, settingsUpsert},
    'stories': {
      storiesMyStories,
      storiesStorySquare,
      storiesMyFavorite,
      storiesGenerate,
      storiesToggleFavorite,
      storiesMarkAsRead,
    },
    'vocabulary': {
      vocabularyAdd,
      vocabularyLookup,
      vocabularyList,
      vocabularyDelete,
      vocabularyRefreshExplanation,
      vocabularyMemories,
      vocabularyMemoriesOn,
      vocabularyReviewDue,
      vocabularyReviewGrade,
      vocabularyExplanations,
      vocabularySwitchExplanation,
    },
    'entitlement': {
      entitlementStatus,
      entitlementVerifyApple,
      entitlementVerifyGoogle,
    },
  };
}
