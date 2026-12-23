import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:new_words/services/apple_auth_service.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('is available only on iOS', () {
    final service = AppleAuthService();

    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        service.isAvailable,
        platform == TargetPlatform.iOS,
        reason: 'unexpected Apple availability for $platform',
      );
    }
  });

  test('returns the identity token and authorization code', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final service = AppleAuthService(
      requestCredential: () async => const AuthorizationCredentialAppleID(
        userIdentifier: 'apple-user',
        givenName: 'Apple',
        familyName: 'User',
        authorizationCode: 'apple-authorization-code',
        email: 'apple@example.com',
        identityToken: 'apple-id-token',
        state: null,
      ),
    );

    final credential = await service.signInWithButton();

    expect(credential?.identityToken, 'apple-id-token');
    expect(credential?.authorizationCode, 'apple-authorization-code');
  });

  test('maps cancellation to null', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final service = AppleAuthService(
      requestCredential: () async =>
          throw const SignInWithAppleAuthorizationException(
            code: AuthorizationErrorCode.canceled,
            message: 'user canceled',
          ),
    );

    expect(await service.signInWithButton(), isNull);
  });

  test('rethrows non-cancellation authorization failures', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final service = AppleAuthService(
      requestCredential: () async =>
          throw const SignInWithAppleAuthorizationException(
            code: AuthorizationErrorCode.failed,
            message: 'authorization failed',
          ),
    );

    expect(
      service.signInWithButton,
      throwsA(isA<SignInWithAppleAuthorizationException>()),
    );
  });

  test('does not request a credential when unavailable', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var requestCalls = 0;
    final service = AppleAuthService(
      requestCredential: () async {
        requestCalls++;
        return const AuthorizationCredentialAppleID(
          userIdentifier: 'apple-user',
          givenName: null,
          familyName: null,
          authorizationCode: 'apple-authorization-code',
          email: null,
          identityToken: 'apple-id-token',
          state: null,
        );
      },
    );

    expect(await service.signInWithButton(), isNull);
    expect(requestCalls, 0);
  });
}
