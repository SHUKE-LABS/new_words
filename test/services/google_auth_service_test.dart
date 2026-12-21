import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:new_words/services/google_auth_service.dart';

class _FakeGoogleSignInPlatform extends GoogleSignInPlatform {
  InitParameters? initParameters;
  int signOutCalls = 0;

  @override
  Future<void> init(InitParameters params) async {
    initParameters = params;
  }

  @override
  Future<AuthenticationResults?> attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) async => null;

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    return const AuthenticationResults(
      user: GoogleSignInUserData(
        email: 'learner@example.com',
        id: 'google-user-id',
      ),
      authenticationTokens: AuthenticationTokenData(idToken: 'google-id-token'),
    );
  }

  @override
  bool authorizationRequiresUserInteraction() => true;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<void> signOut(SignOutParams params) async {
    signOutCalls++;
  }

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

void main() {
  test(
    'initializes with the server audience and returns the ID token',
    () async {
      dotenv.testLoad(
        fileInput: '''
GOOGLE_SIGN_IN_SERVER_CLIENT_ID=server-client.apps.googleusercontent.com
GOOGLE_SIGN_IN_IOS_CLIENT_ID=ios-client.apps.googleusercontent.com
''',
      );
      final previousPlatform = GoogleSignInPlatform.instance;
      final platform = _FakeGoogleSignInPlatform();
      GoogleSignInPlatform.instance = platform;
      addTearDown(() => GoogleSignInPlatform.instance = previousPlatform);

      final service = GoogleAuthService();

      expect(await service.signInWithButton(), 'google-id-token');
      expect(
        platform.initParameters?.serverClientId,
        'server-client.apps.googleusercontent.com',
      );
      // Linux has no native client redirect; Android and iOS supply their
      // platform-specific client ID through the corresponding build target.
      expect(platform.initParameters?.clientId, isNull);

      await service.signOut();
      expect(platform.signOutCalls, 1);
    },
  );
}
