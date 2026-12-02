import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/features/cart/domain/models/cart.dart';
import 'package:mediliv/features/catalog/domain/models/product.dart';

enum CartActionResult {
  success,
  outOfStock,
  maxStockReached,
  notFound,
}

final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<Cart> {
  CartNotifier() : super(const Cart());

  CartActionResult addProduct(Product product, {int quantity = 1}) {
    if (!product.isAvailable || product.stock <= 0) {
      return CartActionResult.outOfStock;
    }
    final existing = state.findByProductId(product.id);
    if (existing != null && existing.quantity >= product.stock) {
      return CartActionResult.maxStockReached;
    }
    state = state.addProduct(product, quantity: quantity);
    return CartActionResult.success;
  }

  CartActionResult increase(String productId) {
    final item = state.findByProductId(productId);
    if (item == null) return CartActionResult.notFound;
    if (item.quantity >= item.product.stock) {
      return CartActionResult.maxStockReached;
    }
    state = state.updateQuantity(productId, item.quantity + 1);
    return CartActionResult.success;
  }

  CartActionResult decrease(String productId) {
    final item = state.findByProductId(productId);
    if (item == null) return CartActionResult.notFound;
    if (item.quantity <= 1) {
      // Quantité minimale = 1 ; la suppression se fait via le bouton dédié.
      return CartActionResult.success;
    }
    state = state.updateQuantity(productId, item.quantity - 1);
    return CartActionResult.success;
  }

  void updateQuantity(String productId, int quantity) {
    state = state.updateQuantity(productId, quantity);
  }

  void removeProduct(String productId) {
    state = state.removeProduct(productId);
  }

  void clear() => state = state.clear();
}

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).totalQuantity;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).totalAmount;
});
