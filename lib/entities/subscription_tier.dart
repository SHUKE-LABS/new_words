/// Represents the store products available in the app.
enum SubscriptionTier {
  /// Backend's free plan. This is not a store product.
  free,

  /// Monthly recurring subscription with full premium features.
  monthly,
  
  /// Yearly recurring subscription with full premium features.
  yearly,
}

/// Extensions for SubscriptionTier enum
extension SubscriptionTierExtension on SubscriptionTier {
  /// Returns the store product ID for this subscription tier.
  String get productId {
    switch (this) {
      case SubscriptionTier.free:
        return '';
      case SubscriptionTier.monthly:
        return 'premium_monthly';
      case SubscriptionTier.yearly:
        return 'premium_yearly';
    }
  }

  /// Returns whether this tier has premium features
  bool get isPremium {
    switch (this) {
      case SubscriptionTier.free:
        return false;
      case SubscriptionTier.monthly:
      case SubscriptionTier.yearly:
        return true;
    }
  }

  /// Returns whether this tier is a recurring subscription
  bool get isRecurring {
    switch (this) {
      case SubscriptionTier.free:
        return false;
      case SubscriptionTier.monthly:
      case SubscriptionTier.yearly:
        return true;
    }
  }

  /// Returns the display name for this tier
  String get displayName {
    switch (this) {
      case SubscriptionTier.free:
        return 'Free';
      case SubscriptionTier.monthly:
        return 'Premium Monthly';
      case SubscriptionTier.yearly:
        return 'Premium Yearly';
    }
  }
}

/// Maps a store product ID to the corresponding client product tier.
SubscriptionTier? subscriptionTierForProductId(String productId) {
  for (final tier in SubscriptionTier.values) {
    if (tier.productId == productId && tier != SubscriptionTier.free) {
      return tier;
    }
  }
  return null;
}
