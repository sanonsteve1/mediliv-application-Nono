class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final String category;
  final double unitPrice;
  final int quantity;

  double get totalPrice => unitPrice * quantity;
}
