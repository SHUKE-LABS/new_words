import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common/constants/routes.dart';
import '../../../entities/subscription_tier.dart';
import '../../../generated/app_localizations.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/legal_link_launcher.dart';
import '../../../theme/new_words_theme.dart';
import '../../../utils/platform_info.dart';

class SubscriptionPaywallScreen extends StatelessWidget {
  const SubscriptionPaywallScreen({
    super.key,
    this.platform = PlatformInfo.current,
    this.legalLinkLauncher = const UrlLauncherLegalLinkLauncher(),
  });

  final PlatformInfo platform;
  final LegalLinkLauncher legalLinkLauncher;

  bool get _isApplePlatform => isAppleSubscriptionPlatform(platform);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.subscriptionTitle)),
      body: Consumer<SubscriptionProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildStatus(context, provider, localizations),
              const SizedBox(height: 24),
              if (_isApplePlatform)
                _buildAppleProducts(context, provider, localizations)
              else
                _buildUnsupportedPlatform(localizations),
              const SizedBox(height: 20),
              _buildDisclosure(context, localizations),
              const SizedBox(height: 12),
              _buildLegalLinks(context, localizations),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatus(
    BuildContext context,
    SubscriptionProvider provider,
    AppLocalizations localizations,
  ) {
    final status = provider.subscriptionStatus;
    final children = <Widget>[
      Text(
        status.isPremium
            ? localizations.subscriptionPremiumPlan
            : localizations.subscriptionFreePlan,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
    ];

    if (status.isPremium) {
      children.add(Text(localizations.subscriptionUnlimited));
      if (status.premiumExpiresAt != null) {
        final date = DateFormat.yMMMd(
          Localizations.localeOf(context).toLanguageTag(),
        ).format(status.premiumExpiresAt!.toLocal());
        children.add(Text(localizations.subscriptionExpiresOn(date)));
      }
    } else if (status.wordCap <= 0 && provider.isLoading) {
      children.add(Text(localizations.loading));
    } else if (status.isGrandfatheredFree) {
      children.add(
        Text(
          localizations.subscriptionGrandfatheredWords(status.savedWordCount),
        ),
      );
    } else {
      children.add(
        Text(
          localizations.subscriptionWordCount(
            status.savedWordCount,
            status.wordCap,
          ),
        ),
      );
    }

    final error = _localizedError(provider, localizations);
    if (error != null) {
      children
        ..add(const SizedBox(height: 12))
        ..add(
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.newWordsPalette.danger,
            ),
          ),
        );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _buildAppleProducts(
    BuildContext context,
    SubscriptionProvider provider,
    AppLocalizations localizations,
  ) {
    final tiers = [SubscriptionTier.monthly, SubscriptionTier.yearly];
    final cards = <Widget>[];
    for (final tier in tiers) {
      final product = provider.getProductDetails(tier);
      if (product == null) continue;
      cards.add(
        Card(
          child: ListTile(
            title: Text(product.title),
            subtitle: Text(
              '${product.price} · ${tier == SubscriptionTier.monthly ? localizations.subscriptionMonthly : localizations.subscriptionYearly}',
            ),
            trailing: FilledButton(
              onPressed:
                  provider.isPurchasing
                      ? null
                      : () => provider.purchaseSubscription(tier),
              child: Text(localizations.subscribeButton),
            ),
          ),
        ),
      );
    }

    if (cards.isEmpty) {
      cards.add(Text(localizations.subscriptionProductsUnavailable));
    }

    cards.add(const SizedBox(height: 8));
    cards.add(
      Align(
        alignment: Alignment.center,
        child: TextButton.icon(
          onPressed:
              provider.isLoading ? null : () => provider.restorePurchases(),
          icon: const Icon(Icons.restore),
          label: Text(localizations.restorePurchases),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );
  }

  Widget _buildUnsupportedPlatform(AppLocalizations localizations) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(localizations.subscriptionUnavailablePlatform),
      ),
    );
  }

  Widget _buildDisclosure(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return Text(
      '${localizations.subscriptionAutoRenewDisclosure}\n\n'
      '${localizations.subscriptionManageCancellation}',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }

  Widget _buildLegalLinks(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        TextButton(
          onPressed: () async {
            final opened = await legalLinkLauncher.open(
              UrlLauncherLegalLinkLauncher.appleStandardEula,
            );
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(localizations.subscriptionLinkFailed)),
              );
            }
          },
          child: Text(localizations.termsOfUse),
        ),
        TextButton(
          onPressed:
              () => Navigator.of(context).pushNamed(Routes.privacyPolicy),
          child: Text(localizations.privacyPolicy),
        ),
      ],
    );
  }

  String? _localizedError(
    SubscriptionProvider provider,
    AppLocalizations localizations,
  ) {
    switch (provider.errorKind) {
      case SubscriptionProviderErrorKind.verificationFailed:
        return localizations.subscriptionVerificationFailed;
      case SubscriptionProviderErrorKind.platformUnavailable:
        return localizations.subscriptionUnavailablePlatform;
      case SubscriptionProviderErrorKind.purchaseFailed:
        return localizations.subscriptionPurchaseFailed;
      case SubscriptionProviderErrorKind.cancelled:
        return localizations.subscriptionCancelled;
      case SubscriptionProviderErrorKind.generic:
      case null:
        return provider.errorMessage;
    }
  }
}
