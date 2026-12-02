import 'package:mediliv/features/order/domain/models/payment_method.dart';

/// Configuration checkout (frais, moyens de paiement).
///
/// Les points de retrait proviennent désormais de l'API
/// (`pickupPointsProvider` → `/point-vente/lister`).
abstract final class CheckoutConfig {
  static const double homeDeliveryFee = 1500;
  static const double pickupFee = 0;
  static const double demoDiscount = 0;

  static const Map<PaymentMethodType, bool> paymentMethodsEnabled = {
    PaymentMethodType.orangeMoney: true,
    PaymentMethodType.moovMoney: true,
    PaymentMethodType.cashOnDelivery: true,
  };

  static List<PaymentMethodType> get enabledPaymentMethods =>
      PaymentMethodType.values
          .where((method) => paymentMethodsEnabled[method] ?? false)
          .toList();
}
