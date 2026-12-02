import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:mediliv/features/specialists/presentation/providers/specialists_provider.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productFavIds = ref.watch(favoritesProvider);
    final specialistFavIds = ref.watch(favoriteSpecialistIdsProvider);
    final productsAsync = ref.watch(productsProvider);
    final specialistsAsync = ref.watch(specialistsAsyncProvider);

    Widget body;
    if (productsAsync.isLoading || specialistsAsync.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    } else if (productsAsync.hasError || specialistsAsync.hasError) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Impossible de charger vos favoris. Veuillez réessayer.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
        ),
      );
    } else {
      final products = (productsAsync.value ?? [])
          .where((p) => productFavIds.contains(p.id))
          .toList();
      final specialists = (specialistsAsync.value ?? [])
          .where((s) => specialistFavIds.contains(s.id))
          .toList();

      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Produits',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          if (products.isEmpty)
            Text(
              'Aucun produit favori.',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            )
          else
            ...products.map(
              (p) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.name),
                subtitle: Text(p.brand ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite_rounded, color: AppColors.alert),
                  onPressed: () =>
                      ref.read(favoritesProvider.notifier).toggle(p.id),
                ),
                onTap: () => context.push(AppRoutes.productDetail(p.id)),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            'Spécialistes',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          if (specialists.isEmpty)
            Text(
              'Aucun spécialiste favori.',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            )
          else
            ...specialists.map(
              (s) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.fullName),
                subtitle: Text(s.specialty),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite_rounded, color: AppColors.alert),
                  onPressed: () => ref
                      .read(favoriteSpecialistIdsProvider.notifier)
                      .toggle(s.id),
                ),
                onTap: () => context.push(AppRoutes.specialistDetail(s.id)),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Mes favoris',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: body,
    );
  }
}