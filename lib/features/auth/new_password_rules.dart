import 'package:new_words/common/constants/app_constants.dart';
import 'package:new_words/generated/app_localizations.dart';

/// Checks a password that a person chooses. Returns the problem, or null.
String? validateNewPassword(String? value, AppLocalizations localizations) {
  if (value == null || value.isEmpty) {
    return localizations.pleaseEnterPassword;
  }
  if (value.length < AppConstants.minPasswordLength) {
    return localizations.passwordMinLength;
  }
  return null;
}

/// Checks the second entry of the chosen [password].
String? validatePasswordConfirmation(
  String? value,
  String password,
  AppLocalizations localizations,
) {
  if (value == null || value.isEmpty) {
    return localizations.pleaseConfirmPassword;
  }
  if (value != password) {
    return localizations.passwordsDoNotMatch;
  }
  return null;
}
