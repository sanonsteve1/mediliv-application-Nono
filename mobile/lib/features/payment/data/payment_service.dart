import 'package:mediliv/features/order/domain/models/payment.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';

/// Contrat de paiement (implémenté par `ApiPaymentService`).
abstract class PaymentService {
  Future<Payment> processMobileMoney({
    required String orderId,
    required PaymentMethodType method,
    required double amount,
    required String phoneNumber,
  });

  Future<Payment> confirmCashOnDelivery({
    required String orderId,
    required double amount,
  });
}
