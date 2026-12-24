import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/auth/controllers/register_controller.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class RegisterPage extends StatefulWidget {
  static const routeName = '/register';

  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final RegisterController _controller = RegisterController();
  bool _isSubmittingUI = false;
  bool _isLoadingLanguagesUI =
      true; // Start true as languages load in initState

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
    _controller.onLoadingLanguagesStateChanged = (isLoading) {
      if (mounted) {
        setState(() {
          _isLoadingLanguagesUI = isLoading;
        });
      }
    };
    // Load languages when the page initializes, after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Check mounted again before calling
        _controller.loadLanguages(context).then((_) {
          // Ensure UI updates after languages are loaded, if not already handled by callback
          if (mounted &&
              _isLoadingLanguagesUI != _controller.isLoadingLanguages) {
            setState(() {
              _isLoadingLanguagesUI = _controller.isLoadingLanguages;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToLogin(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(); // Login is the page below.
    } else {
      navigator.pushReplacementNamed(Routes.login);
    }
  }

  Widget _buildLanguageDropdown({
    required String? currentValue,
    required ValueChanged<String?> onChanged,
    required String hintText,
    required AppLocalizations localizations,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: hintText),
      initialValue: currentValue,
      hint: Text(hintText),
      isExpanded: true,
      items: _controller.supportedLanguages.map((Language lang) {
        return DropdownMenuItem<String>(
          value: lang.code,
          child: Text(lang.name),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) =>
          value == null ? localizations.pleaseSelectLanguage : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final textTheme = Theme.of(context).textTheme;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.registerTitle)),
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
                      _controller.validateEmail(value, localizations),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _controller.passwordController,
                  decoration: InputDecoration(
                    labelText: localizations.passwordLabel,
                  ),
                  obscureText: true,
                  validator: (value) =>
                      _controller.validatePassword(value, localizations),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _controller.confirmPasswordController,
                  decoration: InputDecoration(
                    labelText: localizations.confirmPasswordLabel,
                  ),
                  obscureText: true,
                  validator: (value) =>
                      _controller.validateConfirmPassword(value, localizations),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) {
                    if (!_isLoadingLanguagesUI && !_isSubmittingUI) {
                      _controller.submitForm(context);
                    }
                  },
                ),
                const SizedBox(height: 12),
                _buildLanguageDropdown(
                  currentValue: _controller.selectedNativeLanguage,
                  onChanged: (String? newValue) {
                    setState(() {
                      _controller.selectedNativeLanguage = newValue;
                    });
                  },
                  hintText: localizations.nativeLanguageHint,
                  localizations: localizations,
                ),
                const SizedBox(height: 12),
                _buildLanguageDropdown(
                  currentValue: _controller.selectedLearningLanguage,
                  onChanged: (String? newValue) {
                    setState(() {
                      _controller.selectedLearningLanguage = newValue;
                    });
                  },
                  hintText: localizations.learningLanguageHint,
                  localizations: localizations,
                ),
                const SizedBox(height: 20),
                if (_isLoadingLanguagesUI)
                  CircularProgressIndicator(
                    semanticsLabel: localizations.loadingLanguagesAccessibility,
                  )
                else if (_isSubmittingUI)
                  const CircularProgressIndicator()
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _controller.submitForm(context),
                      child: Text(localizations.registerButton),
                    ),
                  ),
                if (!_isLoadingLanguagesUI &&
                    (_controller.googleSignInAvailable ||
                        _controller.appleSignInAvailable)) ...[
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
                  onPressed: () => _navigateToLogin(context),
                  child: Text(localizations.alreadyHaveAccountLogin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
