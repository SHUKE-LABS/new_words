/// Centralized constants for app-wide values
///
/// This class contains the validation limits and patterns used throughout the
/// app. Configuration/user-setting names live in `SettingKeys`,
/// SharedPreferences keys in `StorageKeys`, and route names in `Routes`.
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ======================
  // BUSINESS LOGIC LIMITS
  // ======================

  // Word management
  static const int maxWordLength = 100;
  static const int minWordLength = 1;
  static const int maxWordsPerPage = 50;

  /// Custom words in one story request, duplicates included. The server rejects
  /// more (`StoryConstants.MaxCustomWordsPerRequest`).
  static const int maxCustomStoryWords = 30;

  // User input validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 128;
  static const int maxEmailLength = 254;

  // ======================
  // TIMING CONSTANTS
  // ======================

  // Session management
  static const int tokenRefreshThreshold = 300000; // 5 minutes before expiry

  /// With less than this left, the token is renewed in the background.
  static const Duration tokenBackgroundRefreshThreshold = Duration(days: 90);

  /// Shortest time between the starts of two background renewals.
  static const Duration tokenBackgroundRefreshInterval = Duration(hours: 1);

  // ======================
  // REGEX PATTERNS
  // ======================

  /// `something@domain.tld`: one `@`, no whitespace. Deliberately loose, since
  /// the server decides which addresses are valid.
  static final RegExp emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// A word or phrase must contain a match: at least one letter, any script.
  static final RegExp letterPattern = RegExp(r'\p{L}', unicode: true);

  /// The email rule for forms. Expects [email] without surrounding whitespace.
  static bool isValidEmail(String email) =>
      email.length <= maxEmailLength && emailPattern.hasMatch(email);
}
