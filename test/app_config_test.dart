import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/timezone_helper.dart';

import 'helpers/device_timezone.dart';

void main() {
  group('AppConfig.apiBaseUrl', () {
    test('throws when API_BASE_URL is absent', () {
      dotenv.testLoad(fileInput: '');

      expect(() => AppConfig.apiBaseUrl, throwsStateError);
    });

    test('throws when API_BASE_URL is blank', () {
      dotenv.testLoad(fileInput: 'API_BASE_URL=\n');

      expect(() => AppConfig.apiBaseUrl, throwsStateError);
    });

    test('returns the configured value', () {
      dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');

      expect(AppConfig.apiBaseUrl, 'https://test.example.com');
    });
  });

  group('AppConfig.timezone', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    tearDown(() {
      UserSession().userSettings = null;
      TimezoneHelper.resetForTesting();
    });

    test('is New Zealand without a setting or a device zone', () {
      expect(AppConfig.timezone, 'Pacific/Auckland');
    });

    test('prefers the device zone to the default', () async {
      mockDeviceTimezone(() async => 'Europe/Berlin');
      await TimezoneHelper.refreshDeviceTimezone();

      expect(AppConfig.timezone, 'Europe/Berlin');
    });

    test('prefers the setting to the device zone', () async {
      mockDeviceTimezone(() async => 'Europe/Berlin');
      await TimezoneHelper.refreshDeviceTimezone();
      UserSession().userSettings = [
        UserSettings(
          id: 1,
          userId: 1,
          settingName: SettingKeys.timezone,
          settingValue: 'Pacific/Kiritimati',
        ),
      ];

      expect(AppConfig.timezone, 'Pacific/Kiritimati');
    });
  });

  group('Google OAuth client IDs', () {
    test(
      'reads the public server and iOS client IDs by their release keys',
      () {
        dotenv.testLoad(
          fileInput: '''
GOOGLE_SIGN_IN_SERVER_CLIENT_ID=server.apps.googleusercontent.com
GOOGLE_SIGN_IN_IOS_CLIENT_ID=ios.apps.googleusercontent.com
''',
        );

        expect(
          AppConfig.googleServerClientId,
          'server.apps.googleusercontent.com',
        );
        expect(AppConfig.googleIosClientId, 'ios.apps.googleusercontent.com');
      },
    );

    test('returns empty IDs when dotenv has not supplied them', () {
      dotenv.testLoad(fileInput: '');

      expect(AppConfig.googleServerClientId, isEmpty);
      expect(AppConfig.googleIosClientId, isEmpty);
    });
  });
}
