import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/realtime/realtime_sync_provider.dart';
import 'package:mediliv/core/update/app_update_provider.dart';
import 'package:mediliv/features/notifications/presentation/providers/push_registration_provider.dart';

/// Shell avec bottom navigation Mediliv.
class MainScaffold extends ConsumerWidget {
  const MainScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushRegistrationProvider);
    ref.watch(realtimeSyncProvider);
    ref.watch(appUpdateProvider);
    final adminShell = ref.watch(usesAdminShellProvider);
    final courierShell = ref.watch(usesCourierShellProvider);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              children: adminShell
                  ? [
                      _NavItem(
                        label: 'Pilotage',
                        selected: navigationShell.currentIndex == 0,
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home_rounded,
                        onTap: () => _onTap(0),
                      ),
                      _NavItem(
                        label: 'Commandes',
                        selected: navigationShell.currentIndex == 1,
                        icon: Icons.shopping_bag_outlined,
                        selectedIcon: Icons.shopping_bag_rounded,
                        onTap: () => _onTap(1),
                      ),
                      _NavItem(
                        label: 'Paiements',
                        selected: navigationShell.currentIndex == 2,
                        icon: Icons.payments_outlined,
                        selectedIcon: Icons.payments_outlined,
                        onTap: () => _onTap(2),
                      ),
                      _NavItem(
                        label: 'Pharmacies',
                        selected: navigationShell.currentIndex == 3,
                        icon: Icons.local_pharmacy_outlined,
                        selectedIcon: Icons.local_pharmacy_outlined,
                        onTap: () => _onTap(3),
                      ),
                      _NavItem(
                        label: 'Compte',
                        selected: navigationShell.currentIndex == 4,
                        icon: Icons.person_outline_rounded,
                        selectedIcon: Icons.person_rounded,
                        onTap: () => _onTap(4),
                      ),
                    ]
                  : courierShell
                  ? [
                      _NavItem(
                        label: 'Tournées',
                        selected: navigationShell.currentIndex == 0,
                        icon: Icons.delivery_dining_outlined,
                        selectedIcon: Icons.delivery_dining,
                        onTap: () => _onTap(0),
                      ),
                      _NavItem(
                        label: 'Alertes',
                        selected: false,
                        icon: Icons.notifications_none_outlined,
                        selectedIcon: Icons.notifications_rounded,
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                      _NavItem(
                        label: 'Mon compte',
                        selected: navigationShell.currentIndex == 4,
                        icon: Icons.person_outline_rounded,
                        selectedIcon: Icons.person_rounded,
                        onTap: () => _onTap(4),
                      ),
                    ]
                  : [
                      _NavItem(
                        label: 'Accueil',
                        selected: navigationShell.currentIndex == 0,
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home_rounded,
                        onTap: () => _onTap(0),
                      ),
                      _NavItem(
                        label: 'Boutique',
                        selected: navigationShell.currentIndex == 1,
                        icon: Icons.storefront_outlined,
                        selectedIcon: Icons.storefront_rounded,
                        onTap: () => _onTap(1),
                      ),
                      _NavItem(
                        label: 'Rendez-vous',
                        selected: navigationShell.currentIndex == 2,
                        icon: Icons.calendar_month_outlined,
                        selectedIcon: Icons.calendar_month_rounded,
                        onTap: () => _onTap(2),
                      ),
                      _NavItem(
                        label: 'Commandes',
                        selected: navigationShell.currentIndex == 3,
                        icon: Icons.shopping_bag_outlined,
                        selectedIcon: Icons.shopping_bag_rounded,
                        onTap: () => _onTap(3),
                      ),
                      _NavItem(
                        label: 'Mon compte',
                        selected: navigationShell.currentIndex == 4,
                        icon: Icons.person_outline_rounded,
                        selectedIcon: Icons.person_rounded,
                        onTap: () => _onTap(4),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? selectedIcon : icon, color: color, size: 22),
              const SizedBox(height: 2),
              SizedBox(
                height: 26,
                width: double.infinity,
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    height: 1.15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page placeholder pour les modules futurs.
class PlaceholderModulePage extends StatelessWidget {
  const PlaceholderModulePage({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.construction_rounded,
    this.showBack = false,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool showBack;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        automaticallyImplyLeading: showBack,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppColors.primary, size: 34),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
