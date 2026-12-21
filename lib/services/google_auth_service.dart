import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:new_words/app_config.dart';

import 'google_signin_button_stub.dart'
    if (dart.library.js_interop) 'google_signin_button_web.dart';

/// The only production seam that talks directly to Google Sign-In.
class GoogleAuthService {
  Future<void>? _initFuture;

  bool get isAvailable {
    if (AppConfig.googleServerClientId.isEmpty) return false;
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) {
      return true;
    }
    return defaultTargetPlatform == TargetPlatform.iOS &&
        AppConfig.googleIosClientId.isNotEmpty;
  }

  Future<void> _ensureInitialized() {
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    return _initFuture ??= GoogleSignIn.instance.initialize(
      clientId: kIsWeb
          ? AppConfig.googleServerClientId
          : isIOS
          ? AppConfig.googleIosClientId
          : null,
      serverClientId: kIsWeb ? null : AppConfig.googleServerClientId,
    );
  }

  /// Starts the native account picker and returns an ID token, or null when
  /// the user cancels the picker.
  Future<String?> signInWithButton() async {
    await _ensureInitialized();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// Web GIS owns the button; this widget forwards its authentication event.
  Widget buildWebSignInButton({required ValueChanged<String> onIdToken}) {
    return FutureBuilder<void>(
      future: _ensureInitialized(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.hasError) {
          return const SizedBox.shrink();
        }
        return googleSignInWebButton(onIdToken: onIdToken);
      },
    );
  }

  Future<void> signOut() async {
    if (_initFuture == null) return;
    await GoogleSignIn.instance.signOut();
  }
}
