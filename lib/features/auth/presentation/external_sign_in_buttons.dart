import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// A button for each external sign-in that this platform offers.
class ExternalSignInButtons extends StatelessWidget {
  const ExternalSignInButtons({
    super.key,
    required this.googleAuthService,
    required this.appleAuthService,
    this.enabled = true,
    required this.onGooglePressed,
    required this.onWebGoogleIdToken,
    required this.onApplePressed,
  });

  final GoogleAuthService googleAuthService;
  final AppleAuthService appleAuthService;

  /// Has no effect on the web Google button, which Google draws itself.
  final bool enabled;
  final VoidCallback onGooglePressed;

  /// Receives the ID token of a completed sign-in with the web Google button.
  final ValueChanged<String> onWebGoogleIdToken;
  final VoidCallback onApplePressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        if (googleAuthService.isAvailable)
          if (kIsWeb)
            googleAuthService.buildWebSignInButton(
              onIdToken: onWebGoogleIdToken,
            )
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: enabled ? onGooglePressed : null,
                child: Text(localizations.continueWithGoogle),
              ),
            ),
        if (appleAuthService.isAvailable) ...[
          if (googleAuthService.isAvailable) const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SignInWithAppleButton(
              onPressed: enabled ? onApplePressed : null,
              text: localizations.signInWithApple,
              iconAlignment: SignInWithAppleIconAlignment.left,
            ),
          ),
        ],
      ],
    );
  }
}
