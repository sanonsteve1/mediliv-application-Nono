import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/widgets/user_avatar.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mediliv/features/authentication/presentation/widgets/phone_countries.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:mediliv/features/profile/presentation/providers/profile_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userSessionProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final auth = ref.watch(sessionProvider).valueOrNull;
    final courierShell = auth?.usesCourierShell ?? false;
    final adminShell = auth?.usesAdminShell ?? false;
    final showClientMenu = !courierShell && !adminShell;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Mon compte',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                UserAvatar(
                  initials: user.initials,
                  photo: user.photo,
                  radius: 32,
                  fontSize: 18,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        formatStoredPhone(user.phone),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (user.email.isNotEmpty)
                        Text(
                          user.email,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      if (courierShell)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Livreur Mediliv',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => context.push(AppRoutes.personalInfo),
            child: const Text('Modifier mon profil'),
          ),
          const SizedBox(height: 8),
          _ProfileTile(
            icon: Icons.badge_outlined,
            title: 'Mes informations personnelles',
            onTap: () => context.push(AppRoutes.personalInfo),
          ),
          if (showClientMenu) ...[
            _ProfileTile(
              icon: Icons.receipt_long_outlined,
              title: 'Mes commandes',
              onTap: () => context.go(AppRoutes.orders),
            ),
            _ProfileTile(
              icon: Icons.calendar_month_outlined,
              title: 'Mes rendez-vous',
              onTap: () => context.go(AppRoutes.appointments),
            ),
            if (loyaltyPointsEnabled)
              _ProfileTile(
                icon: Icons.loyalty_rounded,
                title: 'Mon programme de fidélité',
                subtitle: loyaltyRewardsEnabled
                    ? 'Carte, points et récompenses'
                    : 'Carte et points',
                onTap: () => context.push(AppRoutes.loyaltyCard),
              ),
            _ProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Mes adresses',
              onTap: () => context.push(AppRoutes.addresses),
            ),
            _ProfileTile(
              icon: Icons.favorite_border_rounded,
              title: 'Mes favoris',
              onTap: () => context.push(AppRoutes.favorites),
            ),
            _ProfileTile(
              icon: Icons.credit_card_outlined,
              title: 'Moyens de paiement enregistrés',
              subtitle: 'Fonctionnalité bientôt disponible',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'L’enregistrement des moyens de paiement n’est pas encore disponible.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
          if (!courierShell && (auth?.showCourierTools ?? false))
            _ProfileTile(
              icon: Icons.delivery_dining_outlined,
              title: 'Tournées livreur',
              subtitle: 'Courses, itinéraire et remise',
              onTap: () => context.push(AppRoutes.courierTours),
            ),
          _ProfileTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: unread > 0 ? '$unread non lue(s)' : null,
            onTap: () => context.push(AppRoutes.notifications),
          ),
          _ProfileTile(
            icon: Icons.tune_rounded,
            title: 'Paramètres',
            onTap: () => _openSettings(context, ref),
          ),
          _ProfileTile(
            icon: Icons.help_outline_rounded,
            title: 'Aide et assistance',
            onTap: () => _infoSheet(
              context,
              'Aide et assistance',
              'Contactez le support Mediliv au +226 74 65 99 99 ou par e-mail à directive.p@yahoo.com.',
            ),
          ),
          _ProfileTile(
            icon: Icons.description_outlined,
            title: 'Conditions générales d’utilisation',
            onTap: () => _infoSheet(
              context,
              'Conditions générales d’utilisation',
              'Les conditions générales d’utilisation de Mediliv seront publiées ici. '
                  'Mediliv ne pose pas de diagnostic et ne remplace pas une consultation médicale.',
            ),
          ),
          _ProfileTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Politique de confidentialité',
            onTap: () => _infoSheet(
              context,
              'Politique de confidentialité',
              'Mediliv collecte uniquement les données nécessaires au service. '
                  'Les données sensibles ne sont pas stockées en clair. '
                  'Une politique complète sera publiée avant la mise en production.',
            ),
          ),
          _ProfileTile(
            icon: Icons.info_outline_rounded,
            title: 'À propos de Mediliv',
            onTap: () => _infoSheet(
              context,
              'À propos de Mediliv',
              'Mediliv - parapharmacie digitale et services de santé de proximité, '
                  'destinés initialement au Burkina Faso.\nVersion 1.0.0',
            ),
          ),
          const SizedBox(height: 8),
          _ProfileTile(
            icon: Icons.logout_rounded,
            title: 'Déconnexion',
            danger: true,
            onTap: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Déconnexion',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Voulez-vous vraiment vous déconnecter ?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.auth);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.alert),
            child: const Text('Me déconnecter'),
          ),
        ],
      ),
    );
  }

  void _openSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(notificationSettingsProvider);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paramètres',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Notifications commandes'),
                    value: settings.orders,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => ref
                        .read(notificationSettingsProvider.notifier)
                        .state = settings.copyWith(orders: v),
                  ),
                  SwitchListTile(
                    title: const Text('Notifications rendez-vous'),
                    value: settings.appointments,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => ref
                        .read(notificationSettingsProvider.notifier)
                        .state = settings.copyWith(appointments: v),
                  ),
                  SwitchListTile(
                    title: const Text('Notifications paiements'),
                    value: settings.payments,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => ref
                        .read(notificationSettingsProvider.notifier)
                        .state = settings.copyWith(payments: v),
                  ),
                  SwitchListTile(
                    title: const Text('Autorisation de géolocalisation'),
                    subtitle: const Text(
                      'Utilisée uniquement pour les recherches à proximité',
                    ),
                    value: settings.geolocationAllowed,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => ref
                        .read(notificationSettingsProvider.notifier)
                        .state = settings.copyWith(geolocationAllowed: v),
                  ),
                  ListTile(
                    title: const Text('Modifier le mot de passe'),
                    subtitle: const Text(
                      'Nécessite une vérification (à brancher côté serveur)',
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'La modification du mot de passe nécessite une vérification sécurisée côté serveur.',
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: const Text('Confidentialité'),
                    onTap: () => _infoSheet(
                      context,
                      'Confidentialité',
                      'Vous pouvez gérer vos préférences de notifications et de localisation. '
                          'Les données médicales détaillées ne sont pas demandées pour la réservation.',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _infoSheet(BuildContext context, String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 10),
            Text(body, style: GoogleFonts.poppins(height: 1.45)),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.alert : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: danger ? AppColors.alert : AppColors.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
