import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/entities/user.dart';

/// Modern account API implementation using BaseApi foundation
///
/// This class replaces the old AccountApi with standardized error handling,
/// type-safe responses, and centralized constants usage.
class AccountApiV2 extends BaseApi {
  /// Create AccountApiV2 instance with optional custom Dio for testing
  AccountApiV2([super.customDio]);

  /// Authenticate user with email and password
  Future<ApiResponseV2<Map<String, dynamic>>> login(
    String email,
    String password,
  ) async {
    validateInput({'email': email, 'password': password});

    validateStringField(
      email,
      'email',
      minLength: 3,
      maxLength: AppConstants.maxEmailLength,
      pattern: RegExp(AppConstants.emailRegex),
      patternDescription: 'Valid email address required',
    );

    validateStringField(
      password,
      'password',
      minLength: AppConstants.minPasswordLength,
      maxLength: AppConstants.maxPasswordLength,
    );

    return await post<Map<String, dynamic>>(
      ApiConstants.authLogin,
      data: {'email': email, 'password': password},
      options: createAnonymousOptions(),
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  /// Register new user account
  Future<ApiResponseV2<Map<String, dynamic>>> register(
    String email,
    String password,
    String nativeLanguage,
    String learningLanguage,
  ) async {
    validateInput({
      'email': email,
      'password': password,
      'nativeLanguage': nativeLanguage,
      'learningLanguage': learningLanguage,
    });

    validateStringField(
      email,
      'email',
      minLength: 3,
      maxLength: AppConstants.maxEmailLength,
      pattern: RegExp(AppConstants.emailRegex),
      patternDescription: 'Valid email address required',
    );

    validateStringField(
      password,
      'password',
      minLength: AppConstants.minPasswordLength,
      maxLength: AppConstants.maxPasswordLength,
      pattern: RegExp(AppConstants.passwordRegex),
      patternDescription:
          'Password must contain at least one uppercase letter, one lowercase letter, and one number',
    );

    validateStringField(
      nativeLanguage,
      'nativeLanguage',
      minLength: 2,
      maxLength: 10,
    );

    validateStringField(
      learningLanguage,
      'learningLanguage',
      minLength: 2,
      maxLength: 10,
    );

    return await post<Map<String, dynamic>>(
      ApiConstants.authRegister,
      data: {
        'email': email,
        'password': password,
        'nativeLanguage': nativeLanguage,
        'learningLanguage': learningLanguage,
      },
      options: createAnonymousOptions(),
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  /// Authenticate with a Google ID token.
  Future<ApiResponseV2<Map<String, dynamic>>> googleLogin(
    String idToken, {
    String? nativeLanguage,
    String? learningLanguage,
  }) async {
    validateInput({'idToken': idToken});
    if (idToken.trim().isEmpty) {
      throw DataException.validation('idToken', 'Google ID token is required');
    }

    if (nativeLanguage != null) {
      validateStringField(
        nativeLanguage,
        'nativeLanguage',
        minLength: 2,
        maxLength: 10,
      );
    }
    if (learningLanguage != null) {
      validateStringField(
        learningLanguage,
        'learningLanguage',
        minLength: 2,
        maxLength: 10,
      );
    }

    final data = <String, dynamic>{ApiConstants.paramIdToken: idToken};
    if (nativeLanguage != null && learningLanguage != null) {
      data['nativeLanguage'] = nativeLanguage;
      data['learningLanguage'] = learningLanguage;
    }

    return await post<Map<String, dynamic>>(
      ApiConstants.authGoogleLogin,
      data: data,
      options: createAnonymousOptions(),
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  /// Authenticate with an Apple identity token and authorization code.
  Future<ApiResponseV2<Map<String, dynamic>>> appleLogin(
    String idToken,
    String authorizationCode,
  ) async {
    validateInput({'idToken': idToken, 'authorizationCode': authorizationCode});
    if (idToken.trim().isEmpty) {
      throw DataException.validation('idToken', 'Apple ID token is required');
    }
    if (authorizationCode.trim().isEmpty) {
      throw DataException.validation(
        'authorizationCode',
        'Apple authorization code is required',
      );
    }

    return await post<Map<String, dynamic>>(
      ApiConstants.authAppleLogin,
      data: {
        ApiConstants.paramIdToken: idToken,
        ApiConstants.paramAuthorizationCode: authorizationCode,
      },
      options: createAnonymousOptions(),
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  /// Refresh authentication token
  ///
  /// [currentToken] is the still-valid access token being renewed.
  ///
  /// This request is marked anonymous so `AuthInterceptor` skips it: the
  /// interceptor renews an about-to-expire token, so letting it process the
  /// renewal itself makes every refresh trigger further refreshes. Skipping it
  /// also means nothing else attaches `Authorization`, and the endpoint is
  /// authenticated, so the bearer header is supplied explicitly here.
  Future<ApiResponseV2<Map<String, dynamic>>> refreshToken(
    String currentToken,
  ) async {
    return await post<Map<String, dynamic>>(
      ApiConstants.accountRefreshToken,
      data: {},
      options: createAnonymousOptions(
        headers: {ApiConstants.headerAuthorization: 'Bearer $currentToken'},
      ),
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  /// Get the current user's profile.
  Future<ApiResponseV2<User>> getMyProfile() async {
    return await get<User>(
      ApiConstants.userMyProfile,
      fromJson: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Send an authenticated email-verification link.
  Future<ApiResponseV2<void>> sendVerificationEmail() async {
    return requestVoid('POST', ApiConstants.accountSendVerificationEmail);
  }

  /// Ask for a password reset mail, without being signed in.
  ///
  /// The API answers the same whether or not [email] has an account.
  Future<ApiResponseV2<void>> requestPasswordReset(String email) async {
    validateStringField(
      email,
      'email',
      minLength: 3,
      maxLength: AppConstants.maxEmailLength,
      pattern: RegExp(AppConstants.emailRegex),
      patternDescription: 'Valid email address required',
    );

    return requestVoid(
      'POST',
      ApiConstants.accountRequestPasswordReset,
      data: {'email': email},
      options: createAnonymousOptions(),
    );
  }

  /// Change user password
  Future<ApiResponseV2<void>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    validateInput({
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });

    validateStringField(
      currentPassword,
      'currentPassword',
      minLength: AppConstants.minPasswordLength,
      maxLength: AppConstants.maxPasswordLength,
    );

    validateStringField(
      newPassword,
      'newPassword',
      minLength: AppConstants.minPasswordLength,
      maxLength: AppConstants.maxPasswordLength,
      pattern: RegExp(AppConstants.passwordRegex),
      patternDescription:
          'Password must contain at least one uppercase letter, one lowercase letter, and one number',
    );

    return await post<void>(
      ApiConstants.accountChangePassword,
      data: {'CurrentPassword': currentPassword, 'NewPassword': newPassword},
    );
  }

  /// Update user language preferences
  Future<ApiResponseV2<void>> updateLanguages(
    String nativeLanguage,
    String learningLanguage,
  ) async {
    validateInput({
      'nativeLanguage': nativeLanguage,
      'learningLanguage': learningLanguage,
    });

    validateStringField(
      nativeLanguage,
      'nativeLanguage',
      minLength: 2,
      maxLength: 10,
    );

    validateStringField(
      learningLanguage,
      'learningLanguage',
      minLength: 2,
      maxLength: 10,
    );

    return await put<void>(
      ApiConstants.accountUpdateLanguages,
      data: {
        'nativeLanguage': nativeLanguage,
        'learningLanguage': learningLanguage,
      },
    );
  }

  /// Delete the user account and personal learning data.
  ///
  /// This will permanently delete:
  /// - User account information (email, password, profile)
  /// - User settings and preferences
  /// - User's vocabulary words and progress
  /// - User's favorites
  ///
  /// AI-written stories and explanations stay, with nothing that links them to
  /// the user. Shared word collections also stay.
  Future<ApiResponseV2<void>> deleteAccount({String? password}) async {
    if (password == null || password.isEmpty) {
      return await delete<void>(ApiConstants.accountDelete);
    }
    return await delete<void>(
      ApiConstants.accountDelete,
      data: {ApiConstants.paramPassword: password},
    );
  }
}
