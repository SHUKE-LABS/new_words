import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:new_words/app_config.dart';

/// Modern account service implementation using BaseService foundation
///
/// This class replaces the old AccountService with standardized error handling,
/// validation patterns, and centralized constants usage.
class AccountServiceV2 extends BaseService {
  final AccountApiV2 _accountApi;
  final UserSettingsServiceV2 _userSettingsService;
  final TokenUtils _tokenUtils;
  final AppLoggerInterface _logger;
  final DateTime Function() _clock;
  Future<void>? _tokenRefreshInFlight;
  DateTime? _lastBackgroundRefresh;

  // Token Payload Keys
  final String _payloadUserIdKey =
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier';
  final String _payloadEmailKey =
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress';

  AccountServiceV2({
    required AccountApiV2 accountApi,
    required UserSettingsServiceV2 userSettingsService,
    required TokenUtils tokenUtils,
    AppLoggerInterface? logger,
    DateTime Function()? clock,
  }) : _accountApi = accountApi,
       _userSettingsService = userSettingsService,
       _tokenUtils = tokenUtils,
       _logger = logger ?? AppLogger.instance,
       _clock = clock ?? DateTime.now;

  /// Login user with email and password
  Future<void> login(String email, String password) async {
    logOperation('login', parameters: {'email': email});

    try {
      final response = await _accountApi.login(email, password);
      final sessionData = processResponse(response);
      await _processLoginOrRegisterSuccess(sessionData);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('login', error);
      throw error;
    }
  }

  /// Authenticate with Google and populate the regular NewWords session.
  Future<void> googleLogin(
    String idToken, {
    String? nativeLanguage,
    String? learningLanguage,
  }) async {
    logOperation('googleLogin');

    try {
      final response = await _accountApi.googleLogin(
        idToken,
        nativeLanguage: nativeLanguage,
        learningLanguage: learningLanguage,
      );
      final sessionData = processResponse(response);
      await _processLoginOrRegisterSuccess(sessionData);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('googleLogin', error);
      throw error;
    }
  }

  /// Authenticate with Apple and populate the regular NewWords session.
  Future<void> appleLogin(String idToken, String authorizationCode) async {
    logOperation('appleLogin');

    try {
      final response = await _accountApi.appleLogin(idToken, authorizationCode);
      final sessionData = processResponse(response);
      await _processLoginOrRegisterSuccess(sessionData);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('appleLogin', error);
      throw error;
    }
  }

  /// Register new user account
  Future<void> register(
    String email,
    String password,
    String nativeLanguage,
    String learningLanguage,
  ) async {
    logOperation(
      'register',
      parameters: {
        'email': email,
        'nativeLanguage': nativeLanguage,
        'learningLanguage': learningLanguage,
      },
    );

    try {
      final response = await _accountApi.register(
        email,
        password,
        nativeLanguage,
        learningLanguage,
      );
      final sessionData = processResponse(response);
      await _processLoginOrRegisterSuccess(sessionData);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('register', error);
      throw error;
    }
  }

  /// Logout current user
  Future<void> logout() async {
    logOperation('logout');

    try {
      await _clearUserSessionAndStorage();
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('logout', error);
      throw error;
    }
  }

  /// Get the current user's profile.
  Future<User> getMyProfile() async {
    logOperation('getMyProfile');

    try {
      final response = await _accountApi.getMyProfile();
      return processResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('getMyProfile', error);
      throw error;
    }
  }

  /// Send a verification link to the current user's email address.
  Future<void> sendVerificationEmail() async {
    logOperation('sendVerificationEmail');

    try {
      final response = await _accountApi.sendVerificationEmail();
      processVoidResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('sendVerificationEmail', error);
      throw error;
    }
  }

  /// Ask for a password reset mail for [email], without being signed in.
  ///
  /// Success does not mean that [email] has an account.
  Future<void> requestPasswordReset(String email) async {
    logOperation('requestPasswordReset');

    try {
      final response = await _accountApi.requestPasswordReset(email);
      processVoidResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('requestPasswordReset', error);
      throw error;
    }
  }

  /// Set the first password of the signed-in account, confirmed by the
  /// [idToken] of a new sign-in with [provider].
  Future<void> setPassword(
    String newPassword,
    ExternalSignInProvider provider,
    String idToken,
  ) async {
    logOperation('setPassword');

    try {
      final response = await _accountApi.setPassword(
        newPassword,
        provider,
        idToken,
      );
      processVoidResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('setPassword', error);
      throw error;
    }
  }

  /// Update user language preferences
  Future<void> updateUserLanguages(
    String nativeLanguage,
    String learningLanguage,
  ) async {
    logOperation(
      'updateUserLanguages',
      parameters: {
        'nativeLanguage': nativeLanguage,
        'learningLanguage': learningLanguage,
      },
    );

    try {
      final response = await _accountApi.updateLanguages(
        nativeLanguage,
        learningLanguage,
      );
      processVoidResponse(response);

      // Update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(StorageKeys.userNativeLanguage, nativeLanguage);
      await prefs.setString(StorageKeys.userLearningLanguage, learningLanguage);
      await _persistLanguageSetupCompletion(true, prefs: prefs);

      // Update UserSession
      UserSession().nativeLanguage = nativeLanguage;
      UserSession().currentLearningLanguage = learningLanguage;
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('updateUserLanguages', error);
      throw error;
    }
  }

  /// End every session of the current user on the server, this one included.
  ///
  /// The local session stays until the caller logs out.
  Future<void> signOutEverywhere() async {
    logOperation('signOutEverywhere');

    try {
      final response = await _accountApi.signOutEverywhere();
      processVoidResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('signOutEverywhere', error);
      throw error;
    }
  }

  /// Delete the user account and personal learning data.
  ///
  /// This will permanently delete:
  /// - User account information (email, password, profile)
  /// - User settings and preferences
  /// - User's vocabulary words and progress
  /// - User's favorites
  ///
  /// AI-written stories and explanations stay, with nothing that links them to
  /// the user. Shared word collections also stay.
  /// [password] is required by the API only for accounts that have one.
  /// After successful deletion, local session data is cleared automatically.
  Future<void> deleteAccount({String? password}) async {
    logOperation('deleteAccount');

    try {
      final response = await _accountApi.deleteAccount(password: password);
      processVoidResponse(response);

      // Clear local data after successful deletion
      await _clearUserSessionAndStorage();
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      logError('deleteAccount', error);
      throw error;
    }
  }

  /// Get stored authentication token.
  ///
  /// With less than [AppConstants.tokenBackgroundRefreshThreshold] left, this
  /// also starts a renewal that the caller neither waits for nor fails with.
  ///
  /// Throws [AuthenticationException] when the stored token is inside the
  /// refresh window and the refresh fails: the old token is only minutes from
  /// expiry and may well be rejected mid-flight, so callers get an actionable
  /// session error instead of a stale token and a later opaque 401.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(StorageKeys.accessToken);

    if (token != null && token.isNotEmpty) {
      // Check if token is about to expire and refresh if needed
      var remainingTime = await _tokenUtils.getTokenRemainingTime(token);
      if (remainingTime.inMinutes <
              AppConstants.tokenRefreshThreshold ~/ 60000 &&
          remainingTime.inSeconds > 0) {
        // Refresh if less than threshold time left but not expired
        try {
          _logger.i("Attempting to refresh token...");
          final refresh = _tokenRefreshInFlight ??= _runTokenRefresh(token);
          await refresh;
          return prefs.getString(
            StorageKeys.accessToken,
          ); // Return potentially new token
        } catch (e) {
          _logger.e("Token refresh failed: $e");
          // Deliberately not falling back to the stored token: it is inside the
          // refresh window, so returning it just moves the failure to the
          // server as an opaque 401. Storage is left untouched so the caller
          // can retry; AuthInterceptor turns this into a session error.
          throw AuthenticationException(
            'Your session could not be refreshed. Please sign in again.',
            cause: e,
          );
        }
      } else if (remainingTime > Duration.zero &&
          remainingTime < AppConstants.tokenBackgroundRefreshThreshold) {
        _refreshTokenInBackground(token);
      }
    }
    return token;
  }

  /// Get valid token for immediate use (doesn't trigger refresh)
  String? getValidToken() {
    // This is a synchronous version that doesn't trigger async operations
    // Used in cases where we need immediate token access
    return UserSession().token;
  }

  /// Check if current token is valid
  bool hasValidToken() {
    try {
      final token = getValidToken();
      if (token == null || token.isEmpty) return false;

      final remainingTime = _tokenUtils.getTokenRemainingTimeSync(token);
      return remainingTime.inSeconds > 0;
    } catch (e) {
      return false;
    }
  }

  /// Check if stored token is valid (async version)
  Future<bool> isValidToken() async {
    if (await _isSameEnv()) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(StorageKeys.accessToken);
      if (token != null && token.isNotEmpty) {
        try {
          return (await _tokenUtils.getTokenRemainingTime(token)).inSeconds > 0;
        } catch (e) {
          _logger.e("isValidToken: Error decoding token or token expired: $e");
          return false;
        }
      }
    }
    return false;
  }

  /// Initialize user session from stored token
  Future<void> setUserSession({String? tokenFromInit}) async {
    logOperation('setUserSession');

    try {
      final tokenToUse = tokenFromInit ?? await getToken();

      if (tokenToUse == null || tokenToUse.isEmpty) {
        await _clearUserSessionAndStorage();
        return;
      }

      final prefs = await SharedPreferences.getInstance();

      // Decode token for essential info like userId
      var payload = await _tokenUtils.decodeToken(tokenToUse);
      UserSession().id = int.tryParse(payload[_payloadUserIdKey] ?? '');
      UserSession().token = tokenToUse;

      // Load other details from SharedPreferences
      UserSession().email =
          prefs.getString(StorageKeys.userEmail) ??
          payload[_payloadEmailKey]; // Fallback to token email
      UserSession().nativeLanguage = prefs.getString(
        StorageKeys.userNativeLanguage,
      );
      UserSession().currentLearningLanguage = prefs.getString(
        StorageKeys.userLearningLanguage,
      );
      UserSession().languageSetupCompleted = prefs.getBool(
        StorageKeys.userLanguageSetupCompleted,
      );

      _loadUserSettingsInBackground();
    } catch (e) {
      _logger.e("Failed to set user session during init: $e");
      await _clearUserSessionAndStorage();
      rethrow;
    }
  }

  /// Process successful login or registration response
  Future<void> _processLoginOrRegisterSuccess(
    Map<String, dynamic> sessionData,
  ) async {
    final token = sessionData['token'] as String?;
    final userId = sessionData['userId'] as int?;
    final email = sessionData['email'] as String?;
    final nativeLanguage = sessionData['nativeLanguage'] as String?;
    final currentLearningLanguage =
        sessionData['currentLearningLanguage'] as String?;

    if (token == null || token.isEmpty) {
      throw DataException('Token not found in API response');
    }

    // Store token and other details in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.accessToken, token);
    await prefs.setString(StorageKeys.baseUrl, AppConfig.apiBaseUrl);

    if (email != null) await prefs.setString(StorageKeys.userEmail, email);
    if (nativeLanguage != null) {
      await prefs.setString(StorageKeys.userNativeLanguage, nativeLanguage);
    }
    if (currentLearningLanguage != null) {
      await prefs.setString(
        StorageKeys.userLearningLanguage,
        currentLearningLanguage,
      );
    }

    if (sessionData.containsKey('languageSetupCompleted')) {
      await _persistLanguageSetupCompletion(
        sessionData['languageSetupCompleted'] as bool?,
        prefs: prefs,
      );
    } else {
      // A legacy response has no explicit pending state. Clear any previous
      // account's value rather than letting it leak into this session.
      await _persistLanguageSetupCompletion(null, prefs: prefs);
    }

    // Populate UserSession singleton
    UserSession().id = userId;
    UserSession().email = email;
    UserSession().token = token;
    UserSession().nativeLanguage = nativeLanguage;
    UserSession().currentLearningLanguage = currentLearningLanguage;

    _loadUserSettingsInBackground();
  }

  /// Load the settings of the user in [UserSession] without waiting for them.
  ///
  /// The token decides whether the user is signed in, not this request: a slow
  /// or missing connection must neither delay nor end the session. A 401 still
  /// signs out through SessionExpiryInterceptor.
  void _loadUserSettingsInBackground() {
    final session = UserSession();
    final userId = session.id;
    session.userSettings = null;

    unawaited(() async {
      try {
        final settings = await _userSettingsService.getAll();
        if (session.isSignedInAs(userId)) session.userSettings = settings;
      } catch (e) {
        _logger.e("Failed to load user settings: $e");
      }
    }());
  }

  /// Clear user session and storage
  Future<void> _clearUserSessionAndStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(StorageKeys.accessToken);
    await prefs.remove(StorageKeys.baseUrl);
    await prefs.remove(StorageKeys.userEmail);
    await prefs.remove(StorageKeys.userNativeLanguage);
    await prefs.remove(StorageKeys.userLearningLanguage);
    await prefs.remove(StorageKeys.userLanguageSetupCompleted);

    UserSession().id = null;
    UserSession().email = null;
    UserSession().token = null;
    UserSession().nativeLanguage = null;
    UserSession().currentLearningLanguage = null;
    UserSession().languageSetupCompleted = null;
    UserSession().userSettings = null;
  }

  Future<void> _persistLanguageSetupCompletion(
    bool? completed, {
    SharedPreferences? prefs,
  }) async {
    final preferences = prefs ?? await SharedPreferences.getInstance();
    if (completed == null) {
      await preferences.remove(StorageKeys.userLanguageSetupCompleted);
    } else {
      await preferences.setBool(
        StorageKeys.userLanguageSetupCompleted,
        completed,
      );
    }
    UserSession().languageSetupCompleted = completed;
  }

  /// Renew [token] without making the caller wait.
  ///
  /// The interval counts from the start of an attempt, whatever its result, so
  /// that an offline app does not send a renewal with every request.
  void _refreshTokenInBackground(String token) {
    if (_tokenRefreshInFlight != null) return;
    final now = _clock();
    final last = _lastBackgroundRefresh;
    if (last != null &&
        now.difference(last) < AppConstants.tokenBackgroundRefreshInterval) {
      return;
    }
    _lastBackgroundRefresh = now;

    final refresh = _tokenRefreshInFlight = _runTokenRefresh(token);
    unawaited(() async {
      try {
        await refresh;
      } catch (e) {
        _logger.e("Background token refresh failed: $e");
      }
    }());
  }

  /// Refresh authentication token
  ///
  /// [currentToken] is the token just read from storage; it is forwarded so the
  /// refresh request can carry its own bearer header without re-entering
  /// `AuthInterceptor`.
  Future<void> _runTokenRefresh(String currentToken) async {
    try {
      await _refreshTokenAndResave(currentToken);
    } finally {
      _tokenRefreshInFlight = null;
    }
  }

  Future<void> _refreshTokenAndResave(String currentToken) async {
    final response = await _accountApi.refreshToken(currentToken);
    final sessionData = processResponse(response);

    final newToken = sessionData['token'] as String?;
    if (newToken != null && newToken.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      // The user may have signed out or switched accounts in the meantime. No
      // await between this check and both writes, or that could happen there.
      if (prefs.getString(StorageKeys.accessToken) != currentToken) {
        _logger.i("Refreshed token discarded: the session has changed.");
        return;
      }
      UserSession().token = newToken;
      await prefs.setString(StorageKeys.accessToken, newToken);
      _logger.i("Token refreshed and resaved successfully.");
    } else {
      throw DataException("No new token in refresh response");
    }
  }

  /// Check if current environment matches stored environment
  Future<bool> _isSameEnv() async {
    final prefs = await SharedPreferences.getInstance();
    final previousBaseUrl = prefs.getString(StorageKeys.baseUrl);
    return previousBaseUrl == null || previousBaseUrl == AppConfig.apiBaseUrl;
  }
}
