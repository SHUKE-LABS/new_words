import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/download_qr.dart';
import '../../../common/widgets/hedgehog.dart';
import '../../../common/widgets/store_badges.dart';
import '../../../entities/subscription_tier.dart';
import '../../../generated/app_localizations.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/legal_link_launcher.dart';
import '../../../theme/new_words_theme.dart';
import '../../../utils/platform_info.dart';
import '../../legal/presentation/open_legal_link.dart';

class SubscriptionPaywallScreen extends StatefulWidget {
  const SubscriptionPaywallScreen({
    super.key,
    this.platform = PlatformInfo.current,
    this.legalLinkLauncher = const UrlLauncherLegalLinkLauncher(),
  });

  final PlatformInfo platform;
  final LegalLinkLauncher legalLinkLauncher;

  @override
  State<SubscriptionPaywallScreen> createState() =>
      _SubscriptionPaywallScreenState();
}

class _SubscriptionPaywallScreenState extends State<SubscriptionPaywallScreen> {
  bool get _isGooglePlay => isGooglePlaySubscriptionPlatform(widget.platform);
  bool get _canPurchase =>
      _isGooglePlay || isAppleSubscriptionPlatform(widget.platform);

  @override
  void initState() {
    super.initState();
    if (!_canPurchase) return;
    // Loading notifies listeners, which is not allowed during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SubscriptionProvider>().loadAvailableProducts();
    });
  }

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
              if (_canPurchase)
                _buildProducts(context, provider, localizations)
              else if (widget.platform.isWeb)
                _buildPhoneAppCard(context, localizations)
              else
                _buildUnsupportedPlatform(context, localizations),
              const SizedBox(height: 20),
              // The web app sells nothing, so no store's terms apply to it.
              if (!widget.platform.isWeb) ...[
                _buildDisclosure(context, localizations),
                const SizedBox(height: 12),
              ],
              _buildLegalLinks(context, localizations, provider),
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
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final status = provider.subscriptionStatus;
    final children = <Widget>[
      Text(
        status.isPremium
            ? _premiumLabel(localizations, status.premiumPeriod)
            : localizations.subscriptionFreePlan,
        style: theme.textTheme.titleLarge?.copyWith(color: colors.ink),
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
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.danger),
          ),
        );
    }

    return _buildNoteCard(
      context,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hedgehog(
            pose: status.isPremium ? HedgehogPose.happy : HedgehogPose.idle,
            size: 88,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProducts(
    BuildContext context,
    SubscriptionProvider provider,
    AppLocalizations localizations,
  ) {
    final tiers = [SubscriptionTier.monthly, SubscriptionTier.yearly];
    final colors = context.newWordsPalette;
    final status = provider.subscriptionStatus;
    final hasActivePlan = status.isPremium && status.premiumPeriod != null;
    final cards = <Widget>[];
    for (final tier in tiers) {
      final product = provider.getProductDetails(tier);
      if (product == null) continue;
      final isCurrentPlan = hasActivePlan && status.premiumPeriod == tier;
      final action = isCurrentPlan
          ? Text(
              localizations.subscriptionCurrentPlan,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w800,
              ),
            )
          : FilledButton(
              onPressed: provider.isPurchasing
                  ? null
                  : () => provider.purchaseSubscription(tier),
              child: provider.isPurchasingTier(tier)
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      hasActivePlan
                          ? localizations.switchPlanButton
                          : localizations.subscribeButton,
                      textAlign: TextAlign.center,
                    ),
            );
      cards.add(
        _buildNoteCard(
          context,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${product.price} · ${tier == SubscriptionTier.monthly ? localizations.subscriptionMonthly : localizations.subscriptionYearly}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Long labels wrap, so the title keeps its room on narrow phones.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: action,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
      if (tier != tiers.last) cards.add(const SizedBox(height: 8));
    }

    if (cards.isEmpty) {
      cards.add(
        _buildNoteCard(
          context,
          Text(
            provider.isLoadingProducts
                ? localizations.loading
                : localizations.subscriptionProductsUnavailable,
          ),
        ),
      );
      if (_isGooglePlay && !provider.isLoadingProducts) {
        cards
          ..add(const SizedBox(height: 8))
          ..add(
            OutlinedButton(
              onPressed: () => provider.loadAvailableProducts(),
              child: Text(localizations.retryButton),
            ),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );
  }

  Widget _buildPhoneAppCard(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return _buildNoteCard(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.subscriptionBuyInPhoneApp),
          const SizedBox(height: 16),
          StoreBadges(
            platform: widget.platform,
            linkLauncher: widget.legalLinkLauncher,
          ),
          DownloadQr(platform: widget.platform),
        ],
      ),
    );
  }

  Widget _buildUnsupportedPlatform(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return _buildNoteCard(
      context,
      Text(localizations.subscriptionUnavailablePlatform),
    );
  }

  Widget _buildDisclosure(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    final (renewal, cancellation) = _isGooglePlay
        ? (
            localizations.subscriptionAutoRenewDisclosurePlay,
            localizations.subscriptionManageCancellationPlay,
          )
        : (
            localizations.subscriptionAutoRenewDisclosure,
            localizations.subscriptionManageCancellation,
          );
    return Text(
      '$renewal\n\n$cancellation',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }

  Widget _buildLegalLinks(
    BuildContext context,
    AppLocalizations localizations,
    SubscriptionProvider provider,
  ) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        if (_canPurchase)
          TextButton(
            onPressed: provider.isLoading
                ? null
                : () => provider.restorePurchases(),
            child: Text(localizations.restorePurchases),
          ),
        if (!widget.platform.isWeb)
          TextButton(
            onPressed: () => openLegalLink(
              context,
              widget.legalLinkLauncher,
              _isGooglePlay
                  ? UrlLauncherLegalLinkLauncher.googlePlayTerms
                  : UrlLauncherLegalLinkLauncher.appleStandardEula,
            ),
            child: Text(localizations.termsOfUse),
          ),
        TextButton(
          onPressed: () => openLegalLink(
            context,
            widget.legalLinkLauncher,
            newWordsPrivacyPolicy,
          ),
          child: Text(localizations.privacyPolicy),
        ),
      ],
    );
  }

  String _premiumLabel(
    AppLocalizations localizations,
    SubscriptionTier? premiumPeriod,
  ) {
    return switch (premiumPeriod) {
      SubscriptionTier.monthly => localizations.subscriptionPremiumMonthly,
      SubscriptionTier.yearly => localizations.subscriptionPremiumYearly,
      _ => localizations.subscriptionPremiumPlan,
    };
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
      case SubscriptionProviderErrorKind.pending:
        return localizations.subscriptionPurchasePending;
      case SubscriptionProviderErrorKind.generic:
        final reference = provider.errorReference;
        final message = localizations.subscriptionGenericError;
        return reference == null || reference.isEmpty
            ? message
            : '$message (ref: $reference)';
      case null:
        return provider.errorMessage;
    }
  }
}

Widget _buildNoteCard(
  BuildContext context,
  Widget child, {
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
}) {
  final colors = context.newWordsPalette;
  final radii = context.newWordsRadii;

  return Card(
    margin: EdgeInsets.zero,
    color: colors.card,
    elevation: 3,
    shadowColor: colors.cardShadow,
    shape: RoundedRectangleBorder(
      borderRadius: radii.card,
      side: BorderSide(color: colors.line),
    ),
    child: Padding(padding: padding, child: child),
  );
}
