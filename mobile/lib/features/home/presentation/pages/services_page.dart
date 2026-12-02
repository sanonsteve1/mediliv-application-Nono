import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/widgets/service_card.dart';

/// Vue complète des services Mediliv.
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Nos services',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        crossAxisCount: 2,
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
            onTap: () => context.go(AppRoutes.catalog),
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
          if (loyaltyPointsEnabled)
            ServiceCard(
              title: 'Fidélité',
              subtitle: 'Ma carte Mediliv',
              description: loyaltyRewardsEnabled
                  ? 'Consultez vos points, votre QR code et vos récompenses.'
                  : 'Consultez vos points et votre carte de fidélité.',
              icon: Icons.loyalty_rounded,
              accent: AppColors.primary,
              surfaceColor: AppColors.primaryLight,
              onTap: () => context.push(AppRoutes.loyaltyCard),
            ),
          ServiceCard(
            title: 'Notifications',
            subtitle: 'Restez informé',
            description:
                'Retrouvez les alertes liées à vos commandes et rendez-vous.',
            icon: Icons.notifications_rounded,
            accent: const Color(0xFFE85D5D),
            surfaceColor: const Color(0xFFFDECEC),
            onTap: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
    );
  }
}
