import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/user.dart';

void main() {
  test('parses the UserProfileDto fields without requiring gravatar', () {
    final user = User.fromJson({
      'userId': 42,
      'email': 'learner@example.com',
      'emailVerified': 0,
      'createdAt': 1704067200,
      'nativeLanguage': 'en',
      'currentLearningLanguage': 'zh',
      'languageSetupCompleted': false,
      'hasPassword': true,
    });

    expect(user.userId, 42);
    expect(user.email, 'learner@example.com');
    expect(user.gravatar, isNull);
    expect(user.createdAt, 1704067200);
    expect(user.nativeLanguage, 'en');
    expect(user.currentLearningLanguage, 'zh');
    expect(user.languageSetupCompleted, isFalse);
    expect(user.emailVerified, isFalse);
    expect(user.hasPassword, isTrue);
  });

  test('accepts the supported emailVerified representations', () {
    expect(User.fromJson({'emailVerified': 1}).emailVerified, isTrue);
    expect(User.fromJson({'emailVerified': true}).emailVerified, isTrue);
    expect(User.fromJson({'emailVerified': '0'}).emailVerified, isFalse);
    expect(User.fromJson({'emailVerified': 'false'}).emailVerified, isFalse);
    expect(User.fromJson({'emailVerified': 'yes'}).emailVerified, isTrue);
  });

  test('defaults missing or malformed profile values safely', () {
    final user = User.fromJson({'emailVerified': 'not-a-flag'});

    expect(user.email, isEmpty);
    expect(user.createdAt, 0);
    expect(user.emailVerified, isTrue);
    expect(user.languageSetupCompleted, isNull);
    expect(user.hasPassword, isFalse);
    expect(user.toJson()['emailVerified'], isTrue);
    expect(user.toJson()['hasPassword'], isFalse);
  });
}
