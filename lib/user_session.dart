import 'package:flutter/material.dart';

import 'entities/user_settings.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  static final routeObserver = RouteObserver<ModalRoute>();

  int? id;
  String? email;
  String? token;
  String? nativeLanguage;
  String? currentLearningLanguage;

  /// Explicit server-backed setup state. Null means a legacy response did not
  /// include the additive field and must not be inferred from language equality.
  bool? languageSetupCompleted;
  List<UserSettings>? userSettings;
  bool isDesktop = false;

  factory UserSession() {
    return _instance;
  }

  UserSession._internal();

  /// Whether the user with this [userId] is still the signed-in one.
  ///
  /// For work that finishes in the background. The id is compared, not the
  /// token, because a refresh replaces the token of the same user.
  bool isSignedInAs(int? userId) => token != null && id == userId;

  String? settings(String key) {
    if (userSettings != null) {
      try {
        final settings = userSettings!.firstWhere((w) => w.settingName == key);
        return settings.settingValue;
      } catch (e) {
        // did nothing;
      }
    }
    return null;
  }
}
