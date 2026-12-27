import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/generated/app_localizations.dart';

/// The text that tells the user about a failed request, in the app language.
///
/// Only a business error without a known code shows its own message, which the
/// server wrote for the user. All other messages are for logs.
String errorText(AppLocalizations l10n, Object? error) {
  return switch (error) {
    NetworkException(kind: NetworkFailureKind.timeout) =>
      l10n.requestErrorTimeout,
    NetworkException(kind: NetworkFailureKind.noConnection) =>
      l10n.requestErrorNoConnection,
    ServerException() => l10n.requestErrorServer,
    AuthenticationException(isAuthorizationError: false) =>
      l10n.requestErrorSignIn,
    ApiBusinessException(:final errorCode, :final message) =>
      switch (errorCode) {
        ApiConstants.freeWordCapReachedErrorCode =>
          l10n.requestErrorFreeWordLimit,
        ApiConstants.lookupRateLimitErrorCode ||
        ApiConstants.storyGenerationRateLimitErrorCode ||
        ApiConstants.addWordRateLimitErrorCode =>
          l10n.requestErrorTooManyRequests,
        ApiConstants.failedLoginLimitErrorCode =>
          l10n.requestErrorTooManySignIns,
        ApiConstants.identityNotConfirmedErrorCode => l10n.signInMismatch,
        ApiConstants.passwordAlreadySetErrorCode => l10n.passwordAlreadySet,
        _ => message,
      },
    _ => l10n.requestErrorGeneral,
  };
}
