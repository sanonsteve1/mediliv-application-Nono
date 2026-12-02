import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/providers/admin_providers.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';

const _weekdays = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String _today() {
  final now = DateTime.now();
  final weekday = _weekdays[now.weekday - 1];
  return '${weekday[0].toUpperCase()}${weekday.substring(1)} '
      '${now.day} ${_months[now.month - 1]}';
}

/// Tableau de bord de l'administrateur.
class AdminHomePage extends ConsumerWidget {
  const AdminHomePage({super.key});

  void _open(BuildContext context, AdminResource resource) {
    switch (resource) {
      case AdminResource.commandes:
        context.go(AppRoutes.catalog);
      case AdminResource.paiements:
        context.go(AppRoutes.appointments);
      case AdminResource.pharmacies:
        context.go(AppRoutes.orders);
      default:
        context.push(AppRoutes.adminResource(resource.name));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<List<AdminJson>> rowsOf(AdminResource resource) =>
        ref.watch(adminFetchProvider(adminSpecs[resource]!.listPath));

    final data = {
      for (final resource in AdminResource.values) resource: rowsOf(resource),
    };

    int? count(AdminResource resource) => data[resource]!.valueOrNull?.length;

    /// Nombre de fiches dont le statut est dans [statuses].
    int? countIn(AdminResource resource, Set<String> statuses) {
      final rows = data[resource]!.valueOrNull;
      final status = adminSpecs[resource]!.status;
      if (rows == null || status == null) return null;
      return rows.where((row) => statuses.contains(status.valueOf(row))).length;
    }

    final payments = data[AdminResource.paiements]!.valueOrNull;
    final paid = payments
        ?.where((row) => adminText(row, 'statut').toUpperCase() == 'PAYE')
        .toList();
    final num? collected = paid?.fold<num>(0, (sum, row) {
      final amount = row['montant'];
      return amount is num ? sum + amount : sum;
    });

    final ordersToHandle = countIn(
      AdminResource.commandes,
      const {'EN_ATTENTE', 'CONFIRMEE', 'EN_PREPARATION'},
    );
    final deliveriesRunning = countIn(
      AdminResource.livraisons,
      const {'PRISE_EN_CHARGE', 'EN_ROUTE', 'ARRIVE'},
    );
    final appointmentsWaiting = countIn(
      AdminResource.rendezVous,
      const {'EN_ATTENTE'},
    );
    final paymentsWaiting = countIn(
      AdminResource.paiements,
      const {'EN_ATTENTE', 'EN_COURS'},
    );
    final productsHidden = countIn(AdminResource.produits, const {'INACTIF'});
    final pharmaciesWaiting = countIn(
      AdminResource.pharmacies,
      const {'EN_ATTENTE'},
    );
    final usersInactive = countIn(
      AdminResource.utilisateurs,
      const {'INACTIF'},
    );

    // Clients = comptes portant le rôle CLIENT ; actif = statut du compte.
    final roles = ref.watch(adminFetchProvider(adminRolesPath));
    final roleLinks = ref.watch(adminFetchProvider(adminUserRolesPath));
    final users = data[AdminResource.utilisateurs]!.valueOrNull;
    final roleRows = roles.valueOrNull;
    final linkRows = roleLinks.valueOrNull;
    int? activeClients;
    int? inactiveClients;
    if (users != null && roleRows != null && linkRows != null) {
      final clientRoleIds = {
        for (final role in roleRows)
          if (adminText(role, 'nomRole').toUpperCase() == 'CLIENT')
            adminText(role, 'idRole'),
      };
      final clientIds = {
        for (final link in linkRows)
          if (clientRoleIds.contains(adminText(link, 'idRole')))
            adminText(link, 'idUtilisateur'),
      };
      final clients = users
          .where((user) => clientIds.contains(adminText(user, 'idUtilisateur')))
          .toList();
      activeClients = clients
          .where((user) => adminText(user, 'statut').toUpperCase() == 'ACTIF')
          .length;
      inactiveClients = clients.length - activeClients;
    }

    final all = [...data.values, roles, roleLinks];
    final failed = all.any((value) => value.hasError);
    final refreshing = all.any((value) => value.isLoading);
    final firstName = ref.watch(userSessionProvider).firstName.trim();

    Future<void> refresh() async {
      ref.invalidate(adminFetchProvider);
      try {
        await ref.read(
          adminFetchProvider(adminSpecs[AdminResource.commandes]!.listPath)
              .future,
        );
      } catch (_) {
        // Le bandeau d'erreur prend le relais.
      }
    }

    String hint(int? value, String one, String many, String none) {
      if (value == null) return ' ';
      if (value == 0) return none;
      return value == 1 ? '1 $one' : '$value $many';
    }

    Widget tile(AdminResource resource, String hintText, bool attention) {
      return Expanded(
        child: _ActivityTile(
          spec: adminSpecs[resource]!,
          count: count(resource),
          hint: hintText,
          attention: attention,
          onTap: () => _open(context, resource),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _today(),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Actualiser',
                    onPressed: refreshing ? null : refresh,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(44, 44),
                    ),
                    icon: refreshing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _HeroCard(
                collected: collected,
                paidCount: paid?.length,
                stats: [
                  ('À traiter', ordersToHandle),
                  ('En livraison', deliveriesRunning),
                  ('RDV en attente', appointmentsWaiting),
                ],
              ),
              if (failed) ...[
                const SizedBox(height: 12),
                _ErrorBanner(onRetry: refresh),
              ],
              const SizedBox(height: 12),
              _ClientsCard(
                active: activeClients,
                inactive: inactiveClients,
                onTap: () => _open(context, AdminResource.utilisateurs),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Activité'),
              const SizedBox(height: 10),
              Row(
                children: [
                  tile(
                    AdminResource.commandes,
                    hint(ordersToHandle, 'à traiter', 'à traiter', 'À jour'),
                    (ordersToHandle ?? 0) > 0,
                  ),
                  const SizedBox(width: 12),
                  tile(
                    AdminResource.paiements,
                    hint(paymentsWaiting, 'en attente', 'en attente', 'À jour'),
                    (paymentsWaiting ?? 0) > 0,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  tile(
                    AdminResource.livraisons,
                    hint(deliveriesRunning, 'en cours', 'en cours', 'Aucune en cours'),
                    (deliveriesRunning ?? 0) > 0,
                  ),
                  const SizedBox(width: 12),
                  tile(
                    AdminResource.rendezVous,
                    hint(
                      appointmentsWaiting,
                      'en attente',
                      'en attente',
                      'À jour',
                    ),
                    (appointmentsWaiting ?? 0) > 0,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Référentiel'),
              const SizedBox(height: 10),
              AdminSurface(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    _ReferenceRow(
                      spec: adminSpecs[AdminResource.produits]!,
                      count: count(AdminResource.produits),
                      hint: hint(
                        productsHidden,
                        'masqué',
                        'masqués',
                        'Tous visibles en boutique',
                      ),
                      onTap: () => _open(context, AdminResource.produits),
                    ),
                    const _RowDivider(),
                    _ReferenceRow(
                      spec: adminSpecs[AdminResource.pharmacies]!,
                      count: count(AdminResource.pharmacies),
                      hint: hint(
                        pharmaciesWaiting,
                        'à valider',
                        'à valider',
                        'Annuaire et gardes',
                      ),
                      onTap: () => _open(context, AdminResource.pharmacies),
                    ),
                    const _RowDivider(),
                    _ReferenceRow(
                      spec: adminSpecs[AdminResource.utilisateurs]!,
                      count: count(AdminResource.utilisateurs),
                      hint: hint(
                        usersInactive,
                        'compte inactif',
                        'comptes inactifs',
                        'Comptes et rôles',
                      ),
                      onTap: () => _open(context, AdminResource.utilisateurs),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.collected,
    required this.paidCount,
    required this.stats,
  });

  final num? collected;
  final int? paidCount;
  final List<(String, int?)> stats;

  @override
  Widget build(BuildContext context) {
    final paid = paidCount;
    final caption = paid == null
        ? ' '
        : paid == 0
            ? 'Aucun paiement confirmé pour le moment'
            : paid == 1
                ? '1 paiement confirmé'
                : '$paid paiements confirmés';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF15966A), Color(0xFF1FA98F)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3315966A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Encaissé',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              collected == null ? '—' : formatFcfa(collected!),
              style: adminNumberStyle(
                fontSize: 32,
                color: AppColors.white,
                height: 1.2,
              ),
            ),
          ),
          Text(
            caption,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: AppColors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                for (final stat in stats)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          stat.$2?.toString() ?? '—',
                          style: adminNumberStyle(
                            fontSize: 20,
                            color: AppColors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stat.$1,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: AppColors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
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

/// Clients actifs et inactifs, avec leur répartition.
class _ClientsCard extends StatelessWidget {
  const _ClientsCard({
    required this.active,
    required this.inactive,
    required this.onTap,
  });

  final int? active;
  final int? inactive;
  final VoidCallback onTap;

  static const _accent = Color(0xFF7658B7);

  @override
  Widget build(BuildContext context) {
    final activeCount = active;
    final inactiveCount = inactive;
    final total = activeCount == null || inactiveCount == null
        ? null
        : activeCount + inactiveCount;
    final share = total == null || total == 0 ? 0.0 : activeCount! / total;

    Widget stat(String label, int? value, Color color) {
      return Expanded(
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              value?.toString() ?? '—',
              style: adminNumberStyle(fontSize: 18, height: 1.2),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AdminSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AdminIconBadge(
                icon: Icons.person_outline_rounded,
                color: _accent,
                size: 40,
                radius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Clients',
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      total == null
                          ? ' '
                          : total == 0
                              ? 'Aucun compte client'
                              : total == 1
                                  ? '1 compte client'
                                  : '$total comptes clients',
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
                color: AppColors.border,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: share),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: AppColors.primary,
                backgroundColor: AppColors.divider,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              stat(
                activeCount == 1 ? 'actif' : 'actifs',
                activeCount,
                AppColors.primary,
              ),
              stat(
                inactiveCount == 1 ? 'inactif' : 'inactifs',
                inactiveCount,
                AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.alert.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppColors.alert,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Certaines données n’ont pas pu être chargées.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.alert,
              minimumSize: const Size(0, 40),
            ),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.spec,
    required this.count,
    required this.hint,
    required this.attention,
    required this.onTap,
  });

  final AdminSpec spec;
  final int? count;
  final String hint;
  final bool attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AdminSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AdminIconBadge(
                icon: spec.icon,
                color: spec.accent,
                size: 40,
                radius: 12,
              ),
              const Spacer(),
              Text(
                count?.toString() ?? '—',
                style: adminNumberStyle(fontSize: 24, height: 1.1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            spec.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: attention ? FontWeight.w600 : FontWeight.w400,
              color: attention
                  ? const Color(0xFFB66B10)
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({
    required this.spec,
    required this.count,
    required this.hint,
    required this.onTap,
  });

  final AdminSpec spec;
  final int? count;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            AdminIconBadge(
              icon: spec.icon,
              color: spec.accent,
              size: 40,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              count?.toString() ?? '—',
              style: adminNumberStyle(fontSize: 16),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.border,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 66),
      child: Divider(height: 1, thickness: 1, color: AppColors.divider),
    );
  }
}
