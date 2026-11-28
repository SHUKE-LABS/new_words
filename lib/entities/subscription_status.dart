import 'subscription_tier.dart';

/// The backend-authoritative subscription plan.
enum SubscriptionPlan {
  free,
  premium,
}

/// Entitlement status returned by the backend.
///
/// Store events and cached word counts are deliberately absent from this
/// model. A successful `/Entitlement/Status` or `/Entitlement/VerifyApple`
/// response is the only source that can update this state.
class EntitlementStatus {
  final SubscriptionPlan plan;
  final DateTime? premiumExpiresAt;
  final int savedWordCount;
  final int wordCap;

  const EntitlementStatus({
    required this.plan,
    required this.savedWordCount,
    required this.wordCap,
    this.premiumExpiresAt,
  });

  const EntitlementStatus.free({
    required this.savedWordCount,
    required this.wordCap,
  })  : plan = SubscriptionPlan.free,
        premiumExpiresAt = null;

  const EntitlementStatus.premium({
    required this.savedWordCount,
    required this.wordCap,
    this.premiumExpiresAt,
  }) : plan = SubscriptionPlan.premium;

  /// A zero-cap placeholder used before the first backend response.
  const EntitlementStatus.empty()
      : plan = SubscriptionPlan.free,
        premiumExpiresAt = null,
        savedWordCount = 0,
        wordCap = 0;

  factory EntitlementStatus.fromJson(Map<String, dynamic> json) {
    final rawPlan = json['plan']?.toString().toLowerCase();
    final plan = switch (rawPlan) {
      'free' => SubscriptionPlan.free,
      'premium' => SubscriptionPlan.premium,
      _ => throw FormatException('Unknown entitlement plan: $rawPlan'),
    };

    final savedWordCount = _readNonNegativeInt(json['savedWordCount'], 'savedWordCount');
    final wordCap = _readNonNegativeInt(json['wordCap'], 'wordCap');
    final expiresAt = _readUnixSeconds(json['premiumExpiresAt']);

    return EntitlementStatus(
      plan: plan,
      premiumExpiresAt: expiresAt,
      savedWordCount: savedWordCount,
      wordCap: wordCap,
    );
  }

  static int _readNonNegativeInt(dynamic value, String field) {
    if (value is! num || value < 0 || value % 1 != 0) {
      throw FormatException('Invalid entitlement $field: $value');
    }
    return value.toInt();
  }

  static DateTime? _readUnixSeconds(dynamic value) {
    if (value == null) return null;
    if (value is! num || !value.isFinite) {
      throw FormatException('Invalid premiumExpiresAt: $value');
    }
    return DateTime.fromMillisecondsSinceEpoch(
      (value * Duration.millisecondsPerSecond).round(),
      isUtc: true,
    );
  }

  bool get isPremium => plan == SubscriptionPlan.premium;
  bool get hasPremiumFeatures => isPremium;
  bool get isGrandfatheredFree => !isPremium && savedWordCount > wordCap;

  // Compatibility aliases for existing callers while the UI migrates to the
  // backend vocabulary.
  int get currentWordCount => savedWordCount;
  DateTime? get expiresAt => premiumExpiresAt;
  bool get isActive => true;
  SubscriptionTier get tier =>
      isPremium ? SubscriptionTier.monthly : SubscriptionTier.free;

  Map<String, dynamic> toJson() {
    return {
      'plan': plan.name,
      'premiumExpiresAt': premiumExpiresAt == null
          ? null
          : premiumExpiresAt!.millisecondsSinceEpoch ~/ 1000,
      'savedWordCount': savedWordCount,
      'wordCap': wordCap,
    };
  }

  @override
  String toString() {
    return 'EntitlementStatus(plan: ${plan.name}, '
        'savedWordCount: $savedWordCount, wordCap: $wordCap, '
        'premiumExpiresAt: $premiumExpiresAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EntitlementStatus &&
            other.plan == plan &&
            other.premiumExpiresAt == premiumExpiresAt &&
            other.savedWordCount == savedWordCount &&
            other.wordCap == wordCap;
  }

  @override
  int get hashCode => Object.hash(
        plan,
        premiumExpiresAt,
        savedWordCount,
        wordCap,
      );
}

/// Backwards-compatible name for code that used the old subscription model.
typedef SubscriptionStatus = EntitlementStatus;
