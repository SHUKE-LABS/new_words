import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// The entries Play returns for one subscription: an optional introductory
/// offer first, then the regular base plan.
List<GooglePlayProductDetails> playProducts(
  String id, {
  required String price,
  String? offerPrice,
}) {
  SubscriptionOfferDetailsWrapper offer(String? offerId, String price) =>
      SubscriptionOfferDetailsWrapper(
        basePlanId: 'base',
        offerId: offerId,
        offerTags: const [],
        offerIdToken: '${offerId ?? 'base'}-token',
        pricingPhases: [
          PricingPhaseWrapper(
            billingCycleCount: 0,
            billingPeriod: 'P1M',
            formattedPrice: price,
            priceAmountMicros: 1000000,
            priceCurrencyCode: 'USD',
            recurrenceMode: RecurrenceMode.infiniteRecurring,
          ),
        ],
      );
  return GooglePlayProductDetails.fromProductDetails(
    ProductDetailsWrapper(
      description: id,
      name: id,
      productId: id,
      productType: ProductType.subs,
      title: id,
      subscriptionOfferDetails: [
        if (offerPrice != null) offer('intro', offerPrice),
        offer(null, price),
      ],
    ),
  );
}

/// An unacknowledged Play purchase. [status] defaults to what the plugin
/// reports for purchases it reads back, whatever their payment [state].
GooglePlayPurchaseDetails playPurchase({
  String productId = 'premium_monthly',
  String token = 'play-token',
  PurchaseStatus status = PurchaseStatus.restored,
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
}) {
  return GooglePlayPurchaseDetails.fromPurchase(
    PurchaseWrapper(
      orderId: 'GPA.1',
      packageName: 'com.shukebeta.newwords',
      purchaseTime: 1704067200000,
      purchaseToken: token,
      signature: '',
      products: [productId],
      isAutoRenewing: true,
      originalJson: '{}',
      isAcknowledged: false,
      purchaseState: state,
    ),
  ).single..status = status;
}
