import 'package:flutter/material.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/features/auth/new_password_rules.dart';
import 'package:new_words/features/auth/presentation/external_sign_in_buttons.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/utils/error_text.dart';
import 'package:new_words/utils/util.dart';

/// Sets the first password of an account made with Google or Apple.
///
/// The sign-in buttons appear only after both entries pass the check: Google
/// draws its own button on the web, so a tap on it cannot be held back.
class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({
    super.key,
    required this.email,
    required this.onHasPassword,
  });

  final String email;

  /// Called when the account turns out to have a password, set here or
  /// elsewhere, also after the person has left this page.
  final VoidCallback onHasPassword;

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final GoogleAuthService _googleAuthService = locator<GoogleAuthService>();
  final AppleAuthService _appleAuthService = locator<AppleAuthService>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  bool _entriesChecked = false;
  bool _isBusy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _checkEntries() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _entriesChecked = true);
  }

  void _onEdited(String _) {
    if (_entriesChecked) setState(() => _entriesChecked = false);
  }

  /// [signIn] returns null when the person closed the sign-in.
  Future<void> _confirm(
    ExternalSignInProvider provider,
    Future<String?> Function() signIn,
  ) async {
    if (_isBusy) return;
    final localizations = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    setState(() => _isBusy = true);

    try {
      final String? idToken;
      try {
        idToken = await signIn();
      } catch (_) {
        if (!mounted) return;
        Util.showError(scaffoldMessenger, switch (provider) {
          ExternalSignInProvider.google => localizations.googleSignInFailed,
          ExternalSignInProvider.apple => localizations.appleSignInFailed,
        });
        return;
      }
      if (idToken == null || !mounted) return;

      await locator<AccountServiceV2>().setPassword(
        _passwordController.text,
        provider,
        idToken,
      );
      widget.onHasPassword();
      if (!mounted) return;
      Util.showInfo(scaffoldMessenger, localizations.passwordSetSuccessfully);
      Navigator.of(context).pop();
    } catch (error) {
      final alreadySet =
          error is ApiBusinessException &&
          error.errorCode == ApiConstants.passwordAlreadySetErrorCode;
      if (alreadySet) widget.onHasPassword();
      if (!mounted) return;
      Util.showError(scaffoldMessenger, errorText(localizations, error));
      if (alreadySet) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final canSignIn =
        _googleAuthService.isAvailable || _appleAuthService.isAvailable;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.setPassword)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: canSignIn
            ? _buildForm(localizations)
            : Text(localizations.setPasswordSignInUnavailable),
      ),
    );
  }

  Widget _buildForm(AppLocalizations localizations) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Text(localizations.setPasswordDescription(widget.email)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            enabled: !_isBusy,
            obscureText: true,
            decoration: InputDecoration(labelText: localizations.passwordLabel),
            onChanged: _onEdited,
            validator: (value) => validateNewPassword(value, localizations),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmationController,
            enabled: !_isBusy,
            obscureText: true,
            decoration: InputDecoration(
              labelText: localizations.confirmPasswordLabel,
            ),
            onChanged: _onEdited,
            validator: (value) => validatePasswordConfirmation(
              value,
              _passwordController.text,
              localizations,
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _checkEntries(),
          ),
          const SizedBox(height: 20),
          if (_isBusy)
            const CircularProgressIndicator()
          else if (_entriesChecked) ...[
            Text(localizations.setPasswordConfirmWithSignIn),
            const SizedBox(height: 16),
            ExternalSignInButtons(
              googleAuthService: _googleAuthService,
              appleAuthService: _appleAuthService,
              onGooglePressed: () => _confirm(
                ExternalSignInProvider.google,
                _googleAuthService.signInWithButton,
              ),
              onWebGoogleIdToken: (idToken) =>
                  _confirm(ExternalSignInProvider.google, () async => idToken),
              onApplePressed: () => _confirm(
                ExternalSignInProvider.apple,
                () async =>
                    (await _appleAuthService.signInWithButton())?.identityToken,
              ),
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _checkEntries,
                child: Text(localizations.setPasswordContinue),
              ),
            ),
        ],
      ),
    );
  }
}
