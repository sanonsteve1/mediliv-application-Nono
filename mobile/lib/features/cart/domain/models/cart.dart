import 'package:mediliv/features/cart/domain/models/cart_item.dart';
import 'package:mediliv/features/catalog/domain/models/product.dart';

class Cart {
  const Cart({this.items = const []});

  final List<CartItem> items;

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => items.isEmpty;

  CartItem? findByProductId(String productId) {
    for (final item in items) {
      if (item.product.id == productId) return item;
    }
    return null;
  }

  Cart addProduct(Product product, {int quantity = 1}) {
    final existing = findByProductId(product.id);
    if (existing == null) {
      return Cart(
        items: [
          ...items,
          CartItem(product: product, quantity: quantity),
        ],
      );
    }

    final nextQty = (existing.quantity + quantity).clamp(1, product.stock);
    return updateQuantity(product.id, nextQty);
  }

  Cart updateQuantity(String productId, int quantity) {
    if (quantity <= 0) return removeProduct(productId);

    return Cart(
      items: items.map((item) {
        if (item.product.id != productId) return item;
        final maxStock = item.product.stock;
        return item.copyWith(quantity: quantity.clamp(1, maxStock));
      }).toList(),
    );
  }

  Cart removeProduct(String productId) {
    return Cart(
      items: items.where((item) => item.product.id != productId).toList(),
    );
  }

  Cart clear() => const Cart();
}
