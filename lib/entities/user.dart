class User {
  int? userId;
  String email;
  String? gravatar;
  int createdAt;
  String? nativeLanguage; // Added
  String? currentLearningLanguage; // Added
  bool? languageSetupCompleted;
  bool emailVerified;
  bool hasPassword;

  User({
    required this.email,
    this.userId,
    this.gravatar,
    required this.createdAt,
    this.nativeLanguage, // Added
    this.currentLearningLanguage, // Added
    this.languageSetupCompleted,
    this.emailVerified = true,
    this.hasPassword = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: _parseInt(json['userId']),
      email: json['email'] as String? ?? '',
      // UserProfileDto does not expose gravatar; keep it optional for older
      // profile payloads that did.
      gravatar: json['gravatar'] as String?,
      createdAt: _parseInt(json['createdAt']) ?? 0,
      nativeLanguage: json['nativeLanguage'] as String?, // Added
      currentLearningLanguage:
          json['currentLearningLanguage'] as String?, // Added
      languageSetupCompleted: json['languageSetupCompleted'] as bool?,
      emailVerified: _parseEmailVerified(json['emailVerified']),
      hasPassword: json['hasPassword'] as bool? ?? false,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  /// The API currently sends 0/1, while older clients and fixtures may use
  /// booleans or strings. Missing values retain the historical verified
  /// default so a legacy profile is not blocked by the new row.
  static bool _parseEmailVerified(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == 'yes') return true;
      if (normalized == 'false' || normalized == 'no') return false;
      final parsed = int.tryParse(normalized);
      if (parsed != null) return parsed != 0;
    }
    return true;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['email'] = email;
    data['gravatar'] = gravatar;
    data['createdAt'] = createdAt;
    data['nativeLanguage'] = nativeLanguage; // Added
    data['currentLearningLanguage'] = currentLearningLanguage; // Added
    data['languageSetupCompleted'] = languageSetupCompleted;
    data['emailVerified'] = emailVerified;
    data['hasPassword'] = hasPassword;
    return data;
  }
}
