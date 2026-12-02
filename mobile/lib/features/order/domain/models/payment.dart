import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';

class Payment {
  const Payment({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amount,
    required this.status,
    this.transactionReference,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final PaymentMethodType method;
  final double amount;
  final PaymentStatus status;
  final String? transactionReference;
  final DateTime createdAt;

  Payment copyWith({
    PaymentStatus? status,
    String? transactionReference,
  }) {
    return Payment(
      id: id,
      orderId: orderId,
      method: method,
      amount: amount,
      status: status ?? this.status,
      transactionReference: transactionReference ?? this.transactionReference,
      createdAt: createdAt,
    );
  }
}
