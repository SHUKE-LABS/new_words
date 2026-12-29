import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/timezone_helper.dart';

import 'package:new_words/common/constants/setting_keys.dart';

class AppConfig {
  AppConfig._();

  static String _envValue(String key) {
    try {
      return dotenv.env[key]?.trim() ?? '';
    } on NotInitializedError {
      return '';
    }
  }

  static String get apiBaseUrl {
    String? value;
    try {
      value = dotenv.env['API_BASE_URL'];
    } on NotInitializedError {
      value = null;
    }
    if (value == null || value.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is not configured. Ensure the .env file is bundled and '
        'loaded (dotenv.load) and defines a non-empty API_BASE_URL.',
      );
    }
    return value;
  }

  static int get pageSize {
    final pageSizeStr =
        UserSession().settings(SettingKeys.pageSize) ?? dotenv.env['PAGE_SIZE'];
    return pageSizeStr == null ? 20 : int.parse(pageSizeStr);
  }

  static bool get isIOSWeb {
    return kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  }

  // duplicate request error, which shouldn't bother to show anything
  static int quietErrorCode = 105;

  /// The timezone that decides the user's calendar day, for API calls and
  /// labels alike.
  static String get timezone {
    final timezone = UserSession().settings(SettingKeys.timezone);
    return timezone ?? TimezoneHelper.deviceTimezone ?? 'Pacific/Auckland';
  }

  static String get fontFamily {
    final fontFamily = UserSession().settings(SettingKeys.fontFamily);
    return fontFamily ?? 'Noto Sans';
  }

  static String get version {
    return dotenv.env['VERSION'] ?? 'version-place-holder';
  }

  static bool get debugging {
    return dotenv.env['DEBUGGING'] == '1';
  }

  /// The OAuth client whose audience the API validates. It is also the web
  /// client ID and Android serverClientId; it must match NewWords.Api's
  /// GoogleOAuth:ClientId configuration.
  static String get googleServerClientId =>
      _envValue('GOOGLE_SIGN_IN_SERVER_CLIENT_ID');

  /// The native iOS OAuth client used for the redirect URL scheme. The ID
  /// token audience still comes from [googleServerClientId].
  static String get googleIosClientId =>
      _envValue('GOOGLE_SIGN_IN_IOS_CLIENT_ID');

  /// The app's store pages, linked from the web app. Empty when not set.
  static String get googlePlayUrl => _envValue('GOOGLE_PLAY_URL');
  static String get appStoreUrl => _envValue('APP_STORE_URL');

  static bool get isProduction {
    return !apiBaseUrl.contains('.dev.shukebeta.com');
  }

  // Map to store property access functions
  static final Map<String, dynamic Function()> _propertyAccessors = {
    SettingKeys.apiBaseUrl: () => apiBaseUrl,
    SettingKeys.pageSize: () => pageSize,
    SettingKeys.quietErrorCode: () => quietErrorCode,
    SettingKeys.timezone: () => timezone,
    SettingKeys.fontFamily: () => fontFamily,
    SettingKeys.isIOSWeb: () => isIOSWeb,
    SettingKeys.version: () => version,
    SettingKeys.debugging: () => debugging,
  };

  // Method to get property value by name
  static dynamic getProperty(String name) {
    final accessor = _propertyAccessors[name];
    if (accessor != null) {
      return accessor();
    } else {
      throw ArgumentError('No such property: $name');
    }
  }

  static String mastodonRedirectUri(String instanceUrl) {
    return '$apiBaseUrl/mastodonAuth/callback?instanceUrl=${Uri.encodeFull(instanceUrl)}';
  }
}
