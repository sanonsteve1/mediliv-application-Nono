import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/constants/checkout_config.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/core/widgets/product_image_placeholder.dart';
import 'package:mediliv/features/cart/domain/models/cart_item.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/catalog/domain/models/product_category.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  String _categoryLabel(String id) {
    for (final category in ProductCategory.homeCategories) {
      if (category.id == id) return category.label;
    }
    return id;
  }

  void _showStockMessage(BuildContext context, CartActionResult result) {
    if (result == CartActionResult.success) return;
    final message = switch (result) {
      CartActionResult.outOfStock => 'Rupture de stock pour ce produit.',
      CartActionResult.maxStockReached =>
        'Stock insuffisant. Vous avez atteint la quantité maximale disponible.',
      CartActionResult.notFound => 'Produit introuvable dans le panier.',
      CartActionResult.success => '',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.alert,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final subtotal = cart.totalAmount;
    const deliveryEstimate = CheckoutConfig.homeDeliveryFee;
    const discount = CheckoutConfig.demoDiscount;
    final total = subtotal + deliveryEstimate - discount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Mon panier',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(
                      'Vider le panier',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    content: Text(
                      'Voulez-vous retirer tous les articles de votre panier ?',
                      style: GoogleFonts.poppins(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(cartProvider.notifier).clear();
                          Navigator.pop(context);
                        },
                        child: const Text('Vider'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Vider'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? _EmptyCart(
              onDiscover: () => context.go(AppRoutes.catalog),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${cart.totalQuantity} article(s)',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return _CartItemCard(
                        item: item,
                        categoryLabel: _categoryLabel(item.product.category),
                        onDecrease: () {
                          final result = ref
                              .read(cartProvider.notifier)
                              .decrease(item.product.id);
                          _showStockMessage(context, result);
                        },
                        onIncrease: () {
                          final result = ref
                              .read(cartProvider.notifier)
                              .increase(item.product.id);
                          _showStockMessage(context, result);
                        },
                        onRemove: () => ref
                            .read(cartProvider.notifier)
                            .removeProduct(item.product.id),
                      );
                    },
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Column(
                    children: [
                      if (loyaltyPointsEnabled) ...[
                        _CartLoyaltyBanner(
                          onOpen: () => context.push(AppRoutes.loyaltyCard),
                          onRewards: () =>
                              context.push(AppRoutes.loyaltyRewards),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _SummaryRow(label: 'Sous-total', value: formatFcfa(subtotal)),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Frais de livraison estimés',
                        value: formatFcfa(deliveryEstimate),
                      ),
                      if (discount > 0) ...[
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Réduction',
                          value: '- ${formatFcfa(discount)}',
                          valueColor: AppColors.primary,
                        ),
                      ],
                      const Divider(height: 20),
                      _SummaryRow(
                        label: 'Montant total',
                        value: formatFcfa(total),
                        isTotal: true,
                      ),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: 'Passer à la commande',
                        onPressed: () {
                          ref.read(cartProvider);
                          context.push(AppRoutes.checkout);
                        },
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.catalog),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                        child: const Text('Continuer mes achats'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onDiscover});

  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 46,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Votre panier est encore vide',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Découvrez nos produits de parapharmacie et ajoutez ceux qui vous intéressent.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Découvrir la boutique',
              onPressed: onDiscover,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.categoryLabel,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  final CartItem item;
  final String categoryLabel;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImagePlaceholder(
            category: item.product.category,
            imageUrl: item.product.image,
            size: 72,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  categoryLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Prix unitaire : ${formatFcfa(item.product.price)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyBtn(icon: Icons.remove_rounded, onTap: onDecrease),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.quantity}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    _QtyBtn(icon: Icons.add_rounded, onTap: onIncrease),
                    const Spacer(),
                    IconButton(
                      onPressed: onRemove,
                      tooltip: 'Supprimer',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.alert,
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Total : ${formatFcfa(item.totalPrice)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}

class _CartLoyaltyBanner extends ConsumerWidget {
  const _CartLoyaltyBanner({
    required this.onOpen,
    required this.onRewards,
  });

  final VoidCallback onOpen;
  final VoidCallback onRewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(loyaltyAccountProvider);
    // Récompenses fermées : le client voit son solde, sans proposition
    // d'échange.
    final rewardsOpen = loyaltyRewardsEnabled;
    final redemptions = rewardsOpen
        ? ref.watch(availableCheckoutRedemptionsProvider).length
        : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Programme de fidélité Mediliv',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          Text(
            'Solde : ${account.availablePoints} points',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          if (rewardsOpen)
            Text(
              redemptions == 0
                  ? 'Échangez vos points pour obtenir des avantages.'
                  : '$redemptions avantage(s) disponible(s) pour la commande.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          Row(
            children: [
              TextButton(
                onPressed: onOpen,
                child: const Text('Ma carte'),
              ),
              if (rewardsOpen)
                TextButton(
                  onPressed: onRewards,
                  child: const Text('Utiliser une récompense'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 17 : 13,
            fontWeight: FontWeight.w700,
            color: valueColor ??
                (isTotal ? AppColors.primary : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
