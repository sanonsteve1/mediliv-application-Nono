import 'package:mediliv/features/order/domain/models/delivery_address.dart';
import 'package:mediliv/features/order/domain/models/order_item.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';

class Order {
  const Order({
    required this.id,
    required this.reference,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.totalAmount,
    required this.receptionMode,
    this.deliveryAddress,
    this.pickupPointId,
    this.pickupPointName,
    this.paymentMethod,
    required this.orderStatus,
    required this.paymentStatus,
    required this.createdAt,
    DateTime? updatedAt,
    this.deliveryInstructions,
    this.customerFirstName,
    this.customerLastName,
    this.customerPhone,
    this.customerEmail,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String reference;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double totalAmount;
  final ReceptionMode receptionMode;
  final DeliveryAddress? deliveryAddress;
  final String? pickupPointId;
  final String? pickupPointName;
  final PaymentMethodType? paymentMethod;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? deliveryInstructions;
  final String? customerFirstName;
  final String? customerLastName;
  final String? customerPhone;
  final String? customerEmail;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({
    PaymentMethodType? paymentMethod,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id,
      reference: reference,
      userId: userId,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      totalAmount: totalAmount,
      receptionMode: receptionMode,
      deliveryAddress: deliveryAddress,
      pickupPointId: pickupPointId,
      pickupPointName: pickupPointName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deliveryInstructions: deliveryInstructions,
      customerFirstName: customerFirstName,
      customerLastName: customerLastName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
    );
  }
}
