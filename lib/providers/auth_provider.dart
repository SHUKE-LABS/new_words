import 'dart:async';

import 'package:flutter/material.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/session_expiry_notifier.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/dependency_injection.dart'; // For locator
import 'package:shared_preferences/shared_preferences.dart'; // For initAuth token check
import 'package:new_words/user_session.dart'; // Import UserSession
import 'package:new_words/services/google_auth_service.dart';

/// Owns the authentication state.
///
/// `AuthWrapper` is the root route and picks its screen from this state, but it
/// cannot remove pages pushed above it. Every successful sign-in or sign-up
/// here therefore also unwinds to the root; a failed one leaves the page alone.
class AuthProvider with ChangeNotifier {
  final AccountServiceV2 _accountService = locator<AccountServiceV2>();

  String? _token;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  /// Whether the signed-in user still has to choose their languages.
  ///
  /// The API owns this decision. A missing field is a legacy session and is
  /// treated as complete; equal language codes are a valid deliberate choice.
  bool get needsLanguageSetup {
    return isAuthenticated && UserSession().languageSetupCompleted == false;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized; // To track if initAuth has run

  GoogleAuthService? get _googleAuthService {
    if (!locator.isRegistered<GoogleAuthService>()) return null;
    return locator<GoogleAuthService>();
  }

  AuthProvider() {
    _registerSessionExpiryHandler();
    initAuth();
  }

  void _registerSessionExpiryHandler() {
    try {
      locator<SessionExpiryNotifier>().registerHandler(handleSessionExpired);
    } catch (e) {
      // The notifier is optional wiring: provider tests construct this class
      // without a fully populated locator, and losing auto-logout there is
      // preferable to failing construction.
      debugPrint('AuthProvider: session-expiry notifier unavailable: $e');
    }
  }

  /// Clears the session after the server rejected our token, then unwinds any
  /// routes pushed above the root so `AuthWrapper` shows the login screen.
  ///
  /// Returns early when already signed out, so stale 401s from requests that
  /// were still in flight during logout are no-ops.
  @visibleForTesting
  Future<void> handleSessionExpired() async {
    if (!isAuthenticated) return;

    await logout();
    AppNavigator.popToRoot();
  }

  Future<void> initAuth() async {
    if (_isInitialized) return; // Prevent multiple initializations

    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString(
        StorageKeys.accessToken,
      ); // Use centralized storage key

      if (storedToken != null && storedToken.isNotEmpty) {
        // Validate token and populate UserSession
        // AccountService.isValidToken() also refreshes if needed.
        if (await _accountService.isValidToken()) {
          _token = storedToken;
          // UserSession should be populated by AccountService.setUserSession or similar logic
          // called during isValidToken or by a dedicated method if token is valid.
          // For now, we assume AccountService handles UserSession population on successful token validation/refresh.
          // If not, we might need to explicitly call setUserSession here.
          await _accountService.setUserSession(
            tokenFromInit: _token,
          ); // Ensure session is populated
          if (UserSession().languageSetupCompleted == false) {
            _reconcilePendingLanguageSetup();
          }
        } else {
          _token = null; // Token is invalid or expired
          await _accountService.logout(); // Clear any stale session data
        }
      }
    } catch (e) {
      _error = 'Failed to initialize authentication: ${e.toString()}';
      _token = null;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    debugPrint('AuthProvider: Login started');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _accountService.login(email, password);
      // After successful login, AccountService should have populated UserSession
      // and stored the token. We need to get the token for our state.
      _token = UserSession().token;
      _token ??= await _accountService.getToken();
      _error = null;
      debugPrint('AuthProvider: Login successful');
      notifyListeners();
      AppNavigator.popToRoot();
      return true;
    } catch (e) {
      _error = _messageForError(e);
      _token = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle(
    String idToken, {
    String? nativeLanguage,
    String? learningLanguage,
  }) async {
    return _externalLogin(
      () => _accountService.googleLogin(
        idToken,
        nativeLanguage: nativeLanguage,
        learningLanguage: learningLanguage,
      ),
    );
  }

  Future<bool> signInWithApple({
    required String identityToken,
    required String authorizationCode,
  }) async {
    return _externalLogin(
      () => _accountService.appleLogin(identityToken, authorizationCode),
    );
  }

  Future<bool> _externalLogin(Future<void> Function() login) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await login();
      _token = UserSession().token;
      _token ??= await _accountService.getToken();
      _error = null;
      notifyListeners();
      AppNavigator.popToRoot();
      return true;
    } catch (e) {
      _error = _messageForError(e);
      _token = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(
    String email,
    String password,
    String nativeLanguage,
    String learningLanguage,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _accountService.register(
        email,
        password,
        nativeLanguage,
        learningLanguage,
      );
      // After successful registration, AccountService should have populated UserSession
      // and stored the token.
      _token = UserSession().token;
      _token ??= await _accountService.getToken();
      _error = null;
      notifyListeners();
      AppNavigator.popToRoot();
      return true;
    } catch (e) {
      _error = _messageForError(e);
      _token = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves the first language choice and lets `AuthWrapper` move on.
  Future<void> completeLanguageSetup(
    String nativeLanguage,
    String learningLanguage,
  ) async {
    await _accountService.updateUserLanguages(nativeLanguage, learningLanguage);
    notifyListeners();
  }

  void _reconcilePendingLanguageSetup() {
    final expectedToken = UserSession().token;
    if (expectedToken == null || expectedToken.isEmpty) return;

    unawaited(() async {
      try {
        final profile = await _accountService.getMyProfile();
        if (UserSession().token != expectedToken) return;

        final completed = profile.languageSetupCompleted;
        if (completed != true) return;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(StorageKeys.userLanguageSetupCompleted, true);
        UserSession().languageSetupCompleted = true;
        if (hasListeners) notifyListeners();
      } catch (e) {
        // Keep the explicit local pending state when the server confirmation
        // cannot be read; equality is never a fallback signal.
        debugPrint('AuthProvider: language setup reconciliation failed: $e');
      }
    }());
  }

  Future<void> logout() async {
    debugPrint('AuthProvider: Logout started');
    _isLoading = true;
    notifyListeners();

    await _accountService.logout();

    try {
      await _googleAuthService?.signOut();
    } catch (e) {
      debugPrint('AuthProvider: Google sign-out failed: $e');
    }

    _token = null;
    _error = null;
    // UserSession().id = null; // AccountService._clearToken handles this
    // UserSession().email = null;
    // UserSession().nativeLanguage = null;
    // UserSession().currentLearningLanguage = null;
    // UserSession().userSettings = null;

    _isLoading = false;
    debugPrint('AuthProvider: Logout completed');
    notifyListeners();

    // Data clearing is now handled automatically by AppStateProvider
    // listening to auth state changes
  }

  String _messageForError(Object error) {
    if (error is ServiceException) return error.message;
    return error.toString();
  }
}
