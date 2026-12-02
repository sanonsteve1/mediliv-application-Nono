import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/features/courier/domain/courier_tour.dart';
import 'package:mediliv/features/courier/presentation/providers/courier_provider.dart';

class CourierToursPage extends ConsumerWidget {
  const CourierToursPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tours = ref.watch(courierToursProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          toolbarHeight: 72,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mes tournées',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Courses et livraisons du jour',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        body: tours.when(
          loading: () => const _LoadingView(),
          error: (error, _) => _Message(
            text: 'Impossible de charger les courses.',
            icon: Icons.cloud_off_outlined,
            action: 'Réessayer',
            onPressed: () => ref.read(courierToursProvider.notifier).refresh(),
          ),
          data: (items) {
            final available = items.where((tour) => !tour.mine).toList();
            final active = items
                .where((tour) => tour.mine && !tour.history)
                .toList();
            final history = items.where((tour) => tour.history).toList();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D17231E),
                          blurRadius: 18,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TabBar(
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      labelColor: AppColors.white,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        _CountTab(label: 'À prendre', count: available.length),
                        _CountTab(label: 'En cours', count: active.length),
                        _CountTab(label: 'Historique', count: history.length),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(courierToursProvider.notifier).refresh(),
                    child: TabBarView(
                      children: [
                        _TourList(
                          tours: available,
                          empty: 'Aucune course à prendre',
                          emptyHint: 'Les nouvelles courses apparaîtront ici.',
                          emptyIcon: Icons.inventory_2_outlined,
                        ),
                        _TourList(
                          tours: active,
                          empty: 'Aucune course en cours',
                          emptyHint: 'Prenez une course pour démarrer.',
                          emptyIcon: Icons.delivery_dining_outlined,
                        ),
                        _TourList(
                          tours: history,
                          empty: 'Aucune livraison passée',
                          emptyHint: 'Vos courses terminées seront archivées ici.',
                          emptyIcon: Icons.history_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CountTab extends StatelessWidget {
  const _CountTab({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 42,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 5),
          Text('$count'),
        ],
      ),
    );
  }
}

class _TourList extends StatelessWidget {
  const _TourList({
    required this.tours,
    required this.empty,
    required this.emptyHint,
    required this.emptyIcon,
  });

  final List<CourierTour> tours;
  final String empty;
  final String emptyHint;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    if (tours.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * .18),
          _Message(text: empty, hint: emptyHint, icon: emptyIcon),
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: tours.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tour = tours[index];
        return _TourCard(tour: tour);
      },
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({required this.tour});

  final CourierTour tour;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(tour);
    final paymentColor = tour.paid
        ? AppColors.primary
        : tour.cashOnDelivery
            ? const Color(0xFFB66B10)
            : AppColors.alert;
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push(AppRoutes.courierTour(tour.id)),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D17231E),
                blurRadius: 20,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      tour.history
                          ? Icons.check_rounded
                          : Icons.local_shipping_outlined,
                      color: statusColor,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tour.clientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (tour.reference.isNotEmpty)
                          Text(
                            tour.reference,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(label: tour.statusLabel, color: statusColor),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tour.district.isEmpty
                          ? tour.address
                          : '${tour.address}\n${tour.district}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(height: 1, color: AppColors.divider),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: tour.paid
                        ? Text(
                            'Paiement réglé',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Montant à récupérer',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                formatFcfa(tour.amount),
                                style: GoogleFonts.poppins(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                  ),
                  Icon(
                    tour.paid
                        ? Icons.verified_outlined
                        : Icons.payments_outlined,
                    size: 17,
                    color: paymentColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tour.paymentLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: paymentColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

Color _statusColor(CourierTour tour) {
  switch (tour.status) {
    case 'EN_ROUTE':
      return const Color(0xFF287BC1);
    case 'ARRIVE':
      return const Color(0xFF7658B7);
    case 'LIVREE':
      return AppColors.primary;
    case 'ECHEC_ABSENT':
    case 'ECHEC_ADRESSE':
      return AppColors.alert;
    case 'PRISE_EN_CHARGE':
      return const Color(0xFFB66B10);
    default:
      return AppColors.secondary;
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 2.5,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    this.hint,
    this.icon = Icons.inbox_outlined,
    this.action,
    this.onPressed,
  });

  final String text;
  final String? hint;
  final IconData icon;
  final String? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: AppColors.primary, size: 29),
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 5),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (action != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextButton(onPressed: onPressed, child: Text(action!)),
              ),
          ],
        ),
      ),
    );
  }
}
