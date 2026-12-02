import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/widgets/app_search_bar.dart';
import 'package:mediliv/core/widgets/cart_pay_button.dart';
import 'package:mediliv/core/widgets/category_card.dart';
import 'package:mediliv/core/widgets/product_card.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/core/widgets/service_card.dart';
import 'package:mediliv/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:mediliv/features/home/presentation/widgets/home_banner.dart';
import 'package:mediliv/features/home/presentation/widgets/home_header.dart';
import 'package:mediliv/features/home/presentation/widgets/home_loyalty_promo_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCatalog({String? categoryId, String? query}) {
    final notifier = ref.read(catalogFilterProvider.notifier);
    notifier.reset();
    if (categoryId != null) notifier.setCategory(categoryId);
    if (query != null && query.isNotEmpty) notifier.setQuery(query);
    context.go(AppRoutes.catalog);
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categories = ref.watch(catalogCategoriesProvider).skip(1).toList();
    final popular = ref.watch(popularProductsProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: cartCount > 0 ? const CartPayButton() : null,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HomeHeader(),
                    const SizedBox(height: 18),
                    Text(
                      'Bonjour, bienvenue sur Mediliv !',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Prenez soin de vous, tout simplement.',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (loyaltyPointsEnabled) ...[
                      const HomeLoyaltyPromoCard(),
                      const SizedBox(height: 16),
                    ],
                    AppSearchBar(
                      controller: _searchController,
                      hintText: 'Que recherchez-vous ?',
                      readOnly: true,
                      showFilter: true,
                      onTap: () => _openCatalog(),
                      onFilterTap: () => _openCatalog(),
                    ),
                    const SizedBox(height: 18),
                    const HomeBannerCarousel(),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Nos services',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Material(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: () => context.push(AppRoutes.services),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Voir tout',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.98,
                      children: [
                        ServiceCard(
                          title: 'Boutique',
                          subtitle: 'Produits de parapharmacie',
                          description:
                              'Commandez vos essentiels santé et bien-être en toute confiance.',
                          icon: Icons.shopping_bag_rounded,
                          accent: AppColors.primary,
                          surfaceColor: AppColors.primaryLight,
                          onTap: () => _openCatalog(),
                        ),
                        ServiceCard(
                          title: 'Rendez-vous',
                          subtitle: 'Trouver un spécialiste',
                          description:
                              'Réservez une consultation rapidement avec un professionnel.',
                          icon: Icons.calendar_month_rounded,
                          accent: const Color(0xFF3B82F6),
                          surfaceColor: const Color(0xFFEAF2FF),
                          onTap: () => context.push(AppRoutes.specialists),
                        ),
                        ServiceCard(
                          title: 'Pharmacies de garde',
                          subtitle: 'Ouvertes près de vous',
                          description:
                              'Repérez une pharmacie disponible quand vous en avez besoin.',
                          icon: Icons.verified_user_rounded,
                          accent: const Color(0xFFF59E0B),
                          surfaceColor: const Color(0xFFFFF4E0),
                          onTap: () => context.push(AppRoutes.pharmaciesOnDuty),
                        ),
                        ServiceCard(
                          title: 'Centres de santé',
                          subtitle: 'Cliniques et hôpitaux',
                          description:
                              'Localisez un établissement de santé et préparez votre itinéraire.',
                          icon: Icons.location_on_rounded,
                          accent: const Color(0xFF8B5CF6),
                          surfaceColor: const Color(0xFFF3EDFF),
                          onTap: () => context.push(AppRoutes.healthCenters),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Explorez nos catégories',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openCatalog(),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                          child: const Text('Voir tout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 128,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      onTap: () => _openCatalog(categoryId: category.id),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Nos produits populaires',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openCatalog(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text('Voir tout'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 236,
                child: productsAsync.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : productsAsync.hasError
                        ? Center(
                            child: Text(
                              'Impossible de charger les produits.',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        : popular.isEmpty
                            ? Center(
                                child: Text(
                                  'Aucun produit en base.',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: popular.length.clamp(0, 8),
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = popular[index];
                          return ProductCard(
                            product: product,
                            width: 168,
                            compact: true,
                            onTap: () => context.push(
                              AppRoutes.productDetail(product.id),
                            ),
                          );
                        },
                      ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, cartCount > 0 ? 96 : 28),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Votre santé est notre priorité - Mediliv, toujours à vos côtés.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
