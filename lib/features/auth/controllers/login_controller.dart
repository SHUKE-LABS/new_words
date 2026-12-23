import 'package:flutter/material.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/utils/util.dart';
import 'package:new_words/providers/auth_provider.dart'; // Required for AuthProvider interaction
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:provider/provider.dart'; // Required for Provider

class LoginController {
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
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  // Callback to notify UI about submission state changes
  void Function(bool)? onSubmittingStateChanged;

  bool get googleSignInAvailable => googleAuthService.isAvailable;
  bool get appleSignInAvailable => appleAuthService.isAvailable;

  String? validateUsername(String? value, AppLocalizations localizations) {
    if (value == null || value.isEmpty) {
      return localizations.pleaseEnterEmailOrUsername;
    }
    if (!value.contains('@')) {
      // Basic email validation
      return localizations.pleaseEnterValidEmail;
    }
    return null;
  }

  String? validatePassword(String? value, AppLocalizations localizations) {
    if (value == null || value.isEmpty) {
      return localizations.pleaseEnterPassword;
    }
    return null;
  }

  Future<void> submitForm(BuildContext context) async {
    if (_isSubmitting) return;
    final localizations = AppLocalizations.of(context)!;
    if (formKey.currentState!.validate()) {
      _isSubmitting = true;
      onSubmittingStateChanged?.call(true);

      final email = emailController.text;
      final password = passwordController.text;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final scaffoldMessenger = ScaffoldMessenger.of(
        context,
      ); // Capture ScaffoldMessenger
      // final navigator = Navigator.of(context); // Navigator is no longer needed here for success case

      try {
        final success = await authProvider.login(email, password);

        if (success) {
          // Navigation is now handled by AuthWrapper reacting to AuthProvider state changes.
          // No explicit navigation here.
          // Optionally, show a success message if desired, though usually not needed for login.
          // Util.showInfo(scaffoldMessenger, 'Login successful!');
        } else {
          // Error is handled by AuthProvider, and we display it via Util.showError
          // If AuthProvider doesn't show a snackbar, we can add one here.
          if (authProvider.error != null) {
            Util.showError(scaffoldMessenger, authProvider.error!);
          } else {
            Util.showError(scaffoldMessenger, localizations.loginFailed);
          }
        }
      } catch (e) {
        Util.showError(
          scaffoldMessenger,
          '${localizations.unexpectedError} ${e.toString()}',
        );
      } finally {
        _isSubmitting = false;
        onSubmittingStateChanged?.call(false);
      }
    }
  }

  Future<void> submitGoogleSignIn(BuildContext context) async {
    if (_isSubmitting || !googleSignInAvailable) return;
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
    if (_isSubmitting) return;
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
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.loginWithGoogle(idToken);
    if (!success && context.mounted) {
      Util.showError(
        scaffoldMessenger,
        authProvider.error ?? localizations.googleSignInFailed,
      );
    }
  }

  Future<void> _completeAppleSignIn(
    BuildContext context,
    AppleAuthCredential credential,
  ) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signInWithApple(
      identityToken: credential.identityToken,
      authorizationCode: credential.authorizationCode,
    );
    if (!success && context.mounted) {
      Util.showError(
        scaffoldMessenger,
        authProvider.error ?? localizations.appleSignInFailed,
      );
    }
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}
