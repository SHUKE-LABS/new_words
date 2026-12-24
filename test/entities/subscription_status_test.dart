import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/entities/subscription_tier.dart';

void main() {
  group('EntitlementStatus.fromJson', () {
    test('parses the backend premium shape and Unix expiry', () {
      final status = EntitlementStatus.fromJson({
        'plan': 'premium',
        'premiumPeriod': 'monthly',
        'premiumExpiresAt': 1_704_153_600,
        'savedWordCount': 501,
        'wordCap': 500,
      });

      expect(status.plan, SubscriptionPlan.premium);
      expect(status.isPremium, isTrue);
      expect(status.premiumPeriod, SubscriptionTier.monthly);
      expect(status.premiumExpiresAt, DateTime.utc(2024, 1, 2));
      expect(status.savedWordCount, 501);
      expect(status.wordCap, 500);
      expect(status.toJson(), {
        'plan': 'premium',
        'premiumPeriod': 'monthly',
        'premiumExpiresAt': 1_704_153_600,
        'savedWordCount': 501,
        'wordCap': 500,
      });
    });

    test('parses the yearly premium period', () {
      final status = EntitlementStatus.fromJson({
        'plan': 'premium',
        'premiumPeriod': 'yearly',
        'savedWordCount': 0,
        'wordCap': 0,
      });

      expect(status.premiumPeriod, SubscriptionTier.yearly);
    });

    test('treats a missing or unknown premium period as unspecified', () {
      final missing = EntitlementStatus.fromJson({
        'plan': 'premium',
        'savedWordCount': 0,
        'wordCap': 0,
      });
      final unknown = EntitlementStatus.fromJson({
        'plan': 'premium',
        'premiumPeriod': 'quarterly',
        'savedWordCount': 0,
        'wordCap': 0,
      });

      expect(missing.premiumPeriod, isNull);
      expect(unknown.premiumPeriod, isNull);
    });

    test('parses free users at the cap without marking them grandfathered', () {
      final status = EntitlementStatus.fromJson({
        'plan': 'free',
        'premiumExpiresAt': null,
        'savedWordCount': 500,
        'wordCap': 500,
      });

      expect(status.isPremium, isFalse);
      expect(status.isGrandfatheredFree, isFalse);
      expect(status.premiumPeriod, isNull);
    });

    test('marks a free user above the returned cap as grandfathered', () {
      final status = EntitlementStatus.fromJson({
        'plan': 'free',
        'savedWordCount': 501,
        'wordCap': 500,
      });

      expect(status.isGrandfatheredFree, isTrue);
      expect(status.hasPremiumFeatures, isFalse);
    });

    test('rejects unknown plans and invalid counters', () {
      expect(
        () => EntitlementStatus.fromJson({
          'plan': 'trial',
          'savedWordCount': 0,
          'wordCap': 500,
        }),
        throwsFormatException,
      );
      expect(
        () => EntitlementStatus.fromJson({
          'plan': 'free',
          'savedWordCount': -1,
          'wordCap': 500,
        }),
        throwsFormatException,
      );
      expect(
        () => EntitlementStatus.fromJson({
          'plan': 'free',
          'savedWordCount': 0,
          'wordCap': 500,
          'premiumExpiresAt': 'tomorrow',
        }),
        throwsFormatException,
      );
    });
  });
}
