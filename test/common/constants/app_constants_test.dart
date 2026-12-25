import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    group('Business Logic Limits', () {
      test('word limits are properly defined', () {
        expect(AppConstants.maxWordLength, equals(100));
        expect(AppConstants.minWordLength, equals(1));
        expect(AppConstants.maxWordsPerPage, equals(50));
        expect(AppConstants.maxCustomStoryWords, equals(30));
      });

      test('word limits are logically ordered', () {
        expect(
          AppConstants.minWordLength,
          lessThan(AppConstants.maxWordLength),
        );
        expect(AppConstants.maxWordsPerPage, greaterThan(0));
      });

      test('user input limits are properly defined', () {
        expect(AppConstants.minPasswordLength, equals(6));
        expect(AppConstants.maxPasswordLength, equals(128));
        expect(AppConstants.maxEmailLength, equals(254));
      });

      test('user input limits are logically ordered', () {
        expect(
          AppConstants.minPasswordLength,
          lessThan(AppConstants.maxPasswordLength),
        );
        expect(AppConstants.maxEmailLength, greaterThan(0));
      });
    });

    group('Timing Constants', () {
      test('token refresh threshold is properly defined', () {
        expect(AppConstants.tokenRefreshThreshold, equals(300000)); // 5 minutes
      });
    });

    group('Regex Patterns', () {
      test('isValidEmail accepts something@domain.tld', () {
        for (final email in [
          'test@example.com',
          'user.name@domain.co.uk',
          'user+tag@example.org',
          'a@example.online',
          'a@foo.photography',
          "o'neil@foo.com",
        ]) {
          expect(AppConstants.isValidEmail(email), isTrue, reason: email);
        }
      });

      test('isValidEmail rejects anything else', () {
        for (final email in [
          '',
          'invalid-email',
          'test@',
          '@example.com',
          'a@b',
          'a b@foo.com',
          'a@@foo.com',
          'a@foo.com ',
          'a@foo.com\n',
        ]) {
          expect(AppConstants.isValidEmail(email), isFalse, reason: '"$email"');
        }
      });

      test('isValidEmail enforces the maximum length', () {
        const domain = '@foo.com';
        final longest =
            'a' * (AppConstants.maxEmailLength - domain.length) + domain;
        expect(AppConstants.isValidEmail(longest), isTrue);
        expect(AppConstants.isValidEmail('a$longest'), isFalse);
      });
    });
  });
}
