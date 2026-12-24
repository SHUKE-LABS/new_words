import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/features/auth/controllers/login_controller.dart';
import 'package:new_words/features/auth/presentation/request_password_reset_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController _controller = LoginController();
  bool _isPasswordVisible = false;
  // _isSubmitting will be managed by the controller's callback
  bool _isSubmittingUI = false;

  @override
  void initState() {
    super.initState();
    _controller.onSubmittingStateChanged = (isSubmitting) {
      if (mounted) {
        setState(() {
          _isSubmittingUI = isSubmitting;
        });
      }
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToRegister(BuildContext context) {
    Navigator.of(context).pushNamed(Routes.register);
  }

  void _navigateToPasswordReset(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestPasswordResetScreen(
          initialEmail: _controller.emailController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final textTheme = Theme.of(context).textTheme;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.loginTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _controller.formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Hedgehog(pose: HedgehogPose.idle, size: 120),
                const SizedBox(height: 8),
                Text(
                  localizations.newWordsTitle,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _controller.emailController,
                  decoration: InputDecoration(
                    labelText: localizations.emailLabel,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      _controller.validateUsername(value, localizations),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _controller.passwordController,
                  decoration: InputDecoration(
                    labelText: localizations.passwordLabel,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  obscureText: !_isPasswordVisible,
                  validator: (value) =>
                      _controller.validatePassword(value, localizations),
                  onFieldSubmitted: (_) {
                    if (!_isSubmittingUI) {
                      _controller.submitForm(context);
                    }
                  },
                  textInputAction: TextInputAction.done,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: colors.accent),
                    onPressed: () => _navigateToPasswordReset(context),
                    child: Text(localizations.forgotPassword),
                  ),
                ),
                const SizedBox(height: 12),
                if (_isSubmittingUI)
                  const CircularProgressIndicator()
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _controller.submitForm(context),
                      child: Text(localizations.loginButton),
                    ),
                  ),
                if (_controller.googleSignInAvailable ||
                    _controller.appleSignInAvailable) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  if (_controller.googleSignInAvailable) ...[
                    if (kIsWeb)
                      _controller.googleAuthService.buildWebSignInButton(
                        onIdToken: (idToken) =>
                            _controller.handleGoogleIdToken(context, idToken),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isSubmittingUI
                              ? null
                              : () => _controller.submitGoogleSignIn(context),
                          child: Text(localizations.continueWithGoogle),
                        ),
                      ),
                  ],
                  if (_controller.appleSignInAvailable) ...[
                    if (_controller.googleSignInAvailable)
                      const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SignInWithAppleButton(
                        onPressed: _isSubmittingUI
                            ? null
                            : () => _controller.submitAppleSignIn(context),
                        text: localizations.signInWithApple,
                        iconAlignment: SignInWithAppleIconAlignment.left,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: colors.accent),
                  onPressed: () => _navigateToRegister(context),
                  child: Text(localizations.dontHaveAccountRegister),
                ),
                const SizedBox(height: 16),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: colors.accent),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.privacyPolicy),
                  child: Text(localizations.privacyPolicy),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
