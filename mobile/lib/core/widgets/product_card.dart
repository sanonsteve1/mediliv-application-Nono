import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/widgets/price_widget.dart';
import 'package:mediliv/core/widgets/product_image_placeholder.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/catalog/domain/models/product.dart';
import 'package:mediliv/features/catalog/domain/models/product_category.dart';
import 'package:mediliv/features/catalog/presentation/providers/catalog_provider.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.width,
    this.compact = false,
  });

  final Product product;
  final VoidCallback onTap;
  final double? width;
  final bool compact;

  String get _categoryLabel {
    for (final category in ProductCategory.homeCategories) {
      if (category.id == product.category) return category.label;
    }
    return product.category;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(product.id);

    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: EdgeInsets.all(compact ? 10 : 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Center(
                      child: ProductImagePlaceholder(
                        category: product.category,
                        imageUrl: product.image,
                        size: compact ? 78 : 96,
                      ),
                    ),
                    if (product.isPromotion)
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.alert,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Promo',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: -4,
                      top: -4,
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggle(product.id),
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                          color: isFavorite
                              ? AppColors.alert
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: PriceWidget(
                        price: product.price,
                        oldPrice: product.oldPrice,
                        fontSize: 13,
                        oldPriceFontSize: 10,
                      ),
                    ),
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: product.isAvailable && product.stock > 0
                            ? () {
                                ref
                                    .read(cartProvider.notifier)
                                    .addProduct(product);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${product.name} ajouté au panier',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                              }
                            : null,
                        borderRadius: BorderRadius.circular(10),
                        child: const SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            Icons.add_rounded,
                            color: AppColors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
