import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/widgets/main_scaffold.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/pages/admin_home_page.dart';
import 'package:mediliv/features/admin/presentation/pages/admin_list_page.dart';
import 'package:mediliv/features/appointments/presentation/pages/appointments_page.dart';
import 'package:mediliv/features/catalog/presentation/pages/catalog_page.dart';
import 'package:mediliv/features/courier/presentation/pages/courier_tours_page.dart';
import 'package:mediliv/features/home/presentation/pages/home_page.dart';
import 'package:mediliv/features/order/presentation/pages/orders_page.dart';

/// Accueil client ou tournées livreur selon le rôle.
class ShellHomeGate extends ConsumerWidget {
  const ShellHomeGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(usesAdminShellProvider)) return const AdminHomePage();
    final courier = ref.watch(usesCourierShellProvider);
    return courier ? const CourierToursPage() : const HomePage();
  }
}

class ShellCommandesGate extends ConsumerWidget {
  const ShellCommandesGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(usesAdminShellProvider)) {
      return const AdminListPage(
        resource: AdminResource.commandes,
        embedded: true,
      );
    }
    return const ClientShellGate(
      title: 'Boutique',
      child: CatalogPage(),
    );
  }
}

class ShellPaiementsGate extends ConsumerWidget {
  const ShellPaiementsGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(usesAdminShellProvider)) {
      return const AdminListPage(
        resource: AdminResource.paiements,
        embedded: true,
      );
    }
    return const ClientShellGate(
      title: 'Rendez-vous',
      child: AppointmentsPage(),
    );
  }
}

class ShellPharmaciesGate extends ConsumerWidget {
  const ShellPharmaciesGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(usesAdminShellProvider)) {
      return const AdminListPage(
        resource: AdminResource.pharmacies,
        embedded: true,
      );
    }
    return const ClientShellGate(
      title: 'Mes commandes',
      child: OrdersPage(),
    );
  }
}

/// Bloque boutique / RDV / commandes pour le personnel livreur.
class ClientShellGate extends ConsumerWidget {
  const ClientShellGate({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(usesCourierShellProvider)) {
      return PlaceholderModulePage(
        title: title,
        message:
            'Cette section est réservée aux clients Mediliv. '
            'Retournez aux tournées pour gérer vos livraisons.',
        icon: Icons.lock_outline_rounded,
        showBack: false,
        actionLabel: 'Voir les tournées',
        onAction: () => context.go(AppRoutes.home),
      );
    }
    return child;
  }
}