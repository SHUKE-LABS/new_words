import 'package:flutter/material.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/utils/util.dart';

/// Asks the API to mail a password reset link.
///
/// The new password is set in the browser, on the page behind that link. The
/// API answers the same for known and unknown addresses, so nothing here may
/// say whether an account exists.
class RequestPasswordResetScreen extends StatefulWidget {
  final String initialEmail;

  const RequestPasswordResetScreen({super.key, this.initialEmail = ''});

  @override
  State<RequestPasswordResetScreen> createState() =>
      _RequestPasswordResetScreenState();
}

class _RequestPasswordResetScreenState
    extends State<RequestPasswordResetScreen> {
  static final RegExp _emailPattern = RegExp(AppConstants.emailRegex);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  bool _isSubmitting = false;
  bool _isRequested = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value, AppLocalizations localizations) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return localizations.pleaseEnterEmail;
    if (email.length > AppConstants.maxEmailLength ||
        !_emailPattern.hasMatch(email)) {
      return localizations.pleaseEnterValidEmail;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context)!;
    scaffoldMessenger.hideCurrentSnackBar();
    setState(() => _isSubmitting = true);

    try {
      await locator<AccountServiceV2>().requestPasswordReset(
        _emailController.text.trim(),
      );
      if (mounted) setState(() => _isRequested = true);
    } catch (_) {
      // The service has already logged the cause.
      if (mounted) {
        Util.showError(
          scaffoldMessenger,
          localizations.passwordResetRequestFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.resetPasswordTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _isRequested
              ? Text(
                  localizations.passwordResetRequested,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                )
              : _buildForm(localizations),
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations localizations) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(labelText: localizations.emailLabel),
            keyboardType: TextInputType.emailAddress,
            validator: (value) => _validateEmail(value, localizations),
            onFieldSubmitted: (_) => _submit(),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 20),
          if (_isSubmitting)
            const CircularProgressIndicator()
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(localizations.sendResetEmailButton),
              ),
            ),
        ],
      ),
    );
  }
}
