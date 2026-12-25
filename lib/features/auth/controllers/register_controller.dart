import 'package:flutter/material.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/common/constants/app_constants.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/utils/error_text.dart';
import 'package:new_words/utils/util.dart';
import 'package:provider/provider.dart';

class RegisterController {
  final SettingsServiceV2 _settingsService = locator<SettingsServiceV2>();
  final GoogleAuthService googleAuthService =
      locator.isRegistered<GoogleAuthService>()
      ? locator<GoogleAuthService>()
      : GoogleAuthService();
  final AppleAuthService appleAuthService =
      locator.isRegistered<AppleAuthService>()
      ? locator<AppleAuthService>()
      : AppleAuthService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? selectedNativeLanguage;
  String? selectedLearningLanguage;
  List<Language> supportedLanguages = [];
  bool isLoadingLanguages = false;
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  // Callback to notify UI about submission state changes
  void Function(bool)? onSubmittingStateChanged;
  void Function(bool)? onLoadingLanguagesStateChanged;

  bool get googleSignInAvailable => googleAuthService.isAvailable;
  bool get appleSignInAvailable => appleAuthService.isAvailable;

  // Failsafe language list
  static const List<Language> _fallbackLanguages =
      LanguageConstants.supportedLanguages;

  Future<void> loadLanguages(BuildContext context) async {
    isLoadingLanguages = true;
    onLoadingLanguagesStateChanged?.call(true);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context)!;

    try {
      final languages = await _settingsService.getSupportedLanguages();
      if (languages.isNotEmpty) {
        supportedLanguages = languages;
      } else {
        supportedLanguages = _fallbackLanguages;
        Util.showInfo(
          scaffoldMessenger,
          localizations.emptyLanguageListFallback,
        );
      }
    } catch (e) {
      supportedLanguages = _fallbackLanguages;
      Util.showError(scaffoldMessenger, localizations.couldNotLoadLanguages);
      debugPrint('Failed to load languages: $e'); // Log for developers
    } finally {
      isLoadingLanguages = false;
      onLoadingLanguagesStateChanged?.call(false);
    }
  }

  String? validateEmail(String? value, AppLocalizations localizations) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return localizations.pleaseEnterEmail;
    }
    if (!AppConstants.isValidEmail(email)) {
      return localizations.pleaseEnterValidEmail;
    }
    return null;
  }

  String? validatePassword(String? value, AppLocalizations localizations) {
    if (value == null || value.isEmpty) {
      return localizations.pleaseEnterPassword;
    }
    if (value.length < 6) {
      return localizations.passwordMinLength;
    }
    return null;
  }

  String? validateConfirmPassword(
    String? value,
    AppLocalizations localizations,
  ) {
    if (value == null || value.isEmpty) {
      return localizations.pleaseConfirmPassword;
    }
    if (value != passwordController.text) {
      return localizations.passwordsDoNotMatch;
    }
    return null;
  }

  Future<void> submitForm(BuildContext context) async {
    if (_isSubmitting) return;
    final localizations = AppLocalizations.of(context)!;
    if (formKey.currentState!.validate()) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      if (!_validateLanguages(context)) return;

      _isSubmitting = true;
      onSubmittingStateChanged?.call(true);

      final email = emailController.text.trim();
      final password = passwordController.text;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      try {
        final success = await authProvider.register(
          email,
          password,
          selectedNativeLanguage!,
          selectedLearningLanguage!,
        );

        if (success) {
          // AuthProvider.register has signed the user in and returned to the
          // root route, where AuthWrapper shows the signed-in screen.
          Util.showInfo(
            scaffoldMessenger,
            localizations.registrationSuccessful,
          );
        } else {
          if (authProvider.error != null) {
            Util.showError(
              scaffoldMessenger,
              errorText(localizations, authProvider.error),
            );
          } else {
            Util.showError(scaffoldMessenger, localizations.registrationFailed);
          }
        }
      } catch (e) {
        Util.showError(scaffoldMessenger, errorText(localizations, e));
      } finally {
        _isSubmitting = false;
        onSubmittingStateChanged?.call(false);
      }
    }
  }

  bool _validateLanguages(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    if (selectedNativeLanguage == null || selectedLearningLanguage == null) {
      Util.showError(
        scaffoldMessenger,
        localizations.pleaseSelectBothLanguages,
      );
      return false;
    }
    return true;
  }

  Future<void> submitGoogleSignIn(BuildContext context) async {
    if (_isSubmitting ||
        !googleSignInAvailable ||
        !_validateLanguages(context)) {
      return;
    }
    final localizations = AppLocalizations.of(context)!;
    _isSubmitting = true;
    onSubmittingStateChanged?.call(true);
    try {
      final idToken = await googleAuthService.signInWithButton();
      if (idToken == null || !context.mounted) return;
      await _completeGoogleSignIn(context, idToken);
    } catch (e) {
      if (context.mounted) {
        Util.showError(
          ScaffoldMessenger.of(context),
          localizations.googleSignInFailed,
        );
      }
    } finally {
      _isSubmitting = false;
      onSubmittingStateChanged?.call(false);
    }
  }

  Future<void> handleGoogleIdToken(BuildContext context, String idToken) async {
    if (_isSubmitting || !_validateLanguages(context)) return;
    final localizations = AppLocalizations.of(context)!;
    _isSubmitting = true;
    onSubmittingStateChanged?.call(true);
    try {
      await _completeGoogleSignIn(context, idToken);
    } catch (_) {
      if (context.mounted) {
        Util.showError(
          ScaffoldMessenger.of(context),
          localizations.googleSignInFailed,
        );
      }
    } finally {
      _isSubmitting = false;
      onSubmittingStateChanged?.call(false);
    }
  }

  Future<void> submitAppleSignIn(BuildContext context) async {
    if (_isSubmitting || !appleSignInAvailable) return;
    final localizations = AppLocalizations.of(context)!;
    _isSubmitting = true;
    onSubmittingStateChanged?.call(true);
    try {
      final credential = await appleAuthService.signInWithButton();
      if (credential == null || !context.mounted) return;
      await _completeAppleSignIn(context, credential);
    } catch (e) {
      if (context.mounted) {
        Util.showError(
          ScaffoldMessenger.of(context),
          localizations.appleSignInFailed,
        );
      }
    } finally {
      _isSubmitting = false;
      onSubmittingStateChanged?.call(false);
    }
  }

  Future<void> _completeGoogleSignIn(
    BuildContext context,
    String idToken,
  ) async {
    final localizations = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.loginWithGoogle(
      idToken,
      nativeLanguage: selectedNativeLanguage,
      learningLanguage: selectedLearningLanguage,
    );
    if (!success && context.mounted) {
      Util.showError(
        scaffoldMessenger,
        authProvider.error == null
            ? localizations.googleSignInFailed
            : errorText(localizations, authProvider.error),
      );
    }
  }

  Future<void> _completeAppleSignIn(
    BuildContext context,
    AppleAuthCredential credential,
  ) async {
    final localizations = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signInWithApple(
      identityToken: credential.identityToken,
      authorizationCode: credential.authorizationCode,
    );
    if (!success && context.mounted) {
      Util.showError(
        scaffoldMessenger,
        authProvider.error == null
            ? localizations.appleSignInFailed
            : errorText(localizations, authProvider.error),
      );
    }
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
