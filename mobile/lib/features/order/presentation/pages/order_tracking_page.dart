import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/core/widgets/product_image_placeholder.dart';
import 'package:mediliv/core/widgets/status_badge.dart';
import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/order_tracking_event.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/order/domain/services/order_status_service.dart';
import 'package:mediliv/features/order/domain/services/order_tracking_service.dart';
import 'package:mediliv/features/order/presentation/providers/order_provider.dart';

class OrderTrackingPage extends ConsumerWidget {
  const OrderTrackingPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    final recorded = ref.watch(orderTrackingProvider(orderId));

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Suivi de ma commande')),
        body: const Center(child: Text('Commande introuvable.')),
      );
    }

    final timeline = ref
        .watch(orderTrackingServiceProvider)
        .buildTimeline(order);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Suivi de ma commande',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Référence ${order.reference}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _CurrentStatusCard(order: order),
          const SizedBox(height: 18),
          Text(
            'Chronologie',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _Timeline(
            order: order,
            timeline: timeline,
            recorded: recorded,
          ),
          const SizedBox(height: 18),
          _DeliverySection(order: order),
          const SizedBox(height: 18),
          _ProductsSection(order: order),
          const SizedBox(height: 18),
          _FinancialSection(order: order),
          const SizedBox(height: 18),
          _ActionsSection(order: order),
        ],
      ),
    );
  }
}

class _CurrentStatusCard extends StatelessWidget {
  const _CurrentStatusCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            OrderStatusService.headlineFor(order),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Dernière mise à jour : ${formatDateTimeFr(order.updatedAt)}',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: AppColors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _WhiteChip(label: order.orderStatus.labelFr),
              _WhiteChip(label: order.paymentStatus.labelFr),
            ],
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.order,
    required this.timeline,
    required this.recorded,
  });

  final Order order;
  final List<OrderTrackingEvent> timeline;
  final List<OrderTrackingEvent> recorded;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(timeline.length, (index) {
        final event = timeline[index];
        final state = InMemoryOrderTrackingService.stepState(
          order: order,
          step: event.status,
          recorded: recorded,
        );
        final isLast = index == timeline.length - 1;
        final color = switch (state) {
          TrackingStepState.completed => AppColors.primary,
          TrackingStepState.current => AppColors.secondary,
          TrackingStepState.upcoming => AppColors.border,
        };

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: state == TrackingStepState.upcoming
                        ? AppColors.white
                        : color,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(
                    state == TrackingStepState.completed
                        ? Icons.check_rounded
                        : Icons.circle,
                    size: state == TrackingStepState.completed ? 16 : 8,
                    color: state == TrackingStepState.upcoming
                        ? AppColors.border
                        : AppColors.white,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 56,
                    color: state == TrackingStepState.completed
                        ? AppColors.primary
                        : AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: state == TrackingStepState.upcoming
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      event.description,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (state != TrackingStepState.upcoming)
                      Text(
                        '${event.eventDate} · ${event.eventTime}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (state == TrackingStepState.upcoming)
                      Text(
                        'À venir',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _DeliverySection extends ConsumerWidget {
  const _DeliverySection({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDelivery = order.receptionMode == ReceptionMode.homeDelivery;
    final address = order.deliveryAddress;
    final pickupPoints = ref.watch(pickupPointsProvider).valueOrNull ?? const [];
    final pickup = pickupPoints.where((p) => p.id == order.pickupPointId);

    return _SectionCard(
      title: isDelivery ? 'Informations de livraison' : 'Informations de retrait',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDelivery && address != null) ...[
            Text(
              '${order.customerFirstName ?? ''} ${order.customerLastName ?? ''}'
                  .trim(),
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            Text('+226 ${address.phoneNumber}',
                style: GoogleFonts.poppins(fontSize: 13)),
            Text(address.city, style: GoogleFonts.poppins(fontSize: 13)),
            Text(address.district, style: GoogleFonts.poppins(fontSize: 13)),
            if (address.street.isNotEmpty)
              Text(address.street, style: GoogleFonts.poppins(fontSize: 13)),
            if (address.landmark.isNotEmpty)
              Text(
                'Indication : ${address.landmark}',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            const SizedBox(height: 10),
            Text(
              'La localisation du livreur n’est pas encore disponible.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ] else ...[
            Text(
              order.pickupPointName ?? 'Point de retrait',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            if (pickup.isNotEmpty) ...[
              Text(pickup.first.address,
                  style: GoogleFonts.poppins(fontSize: 13)),
              if (pickup.first.district.isNotEmpty)
                Text(pickup.first.district,
                    style: GoogleFonts.poppins(fontSize: 13)),
              Text(
                'Horaires : ${pickup.first.hours}',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Présentez la référence ${order.reference} et une pièce d’identité au retrait.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductsSection extends StatelessWidget {
  const _ProductsSection({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Articles commandés',
      child: Column(
        children: order.items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                ProductImagePlaceholder(
                  category: item.category,
                  size: 52,
                  borderRadius: 12,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Qté ${item.quantity} · ${formatFcfa(item.unitPrice)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatFcfa(item.totalPrice),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FinancialSection extends StatelessWidget {
  const _FinancialSection({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Récapitulatif financier',
      child: Column(
        children: [
          _line('Sous-total', formatFcfa(order.subtotal)),
          _line('Frais de livraison', formatFcfa(order.deliveryFee)),
          if (order.discount > 0)
            _line('Réduction', '- ${formatFcfa(order.discount)}'),
          const Divider(height: 18),
          _line('Montant total', formatFcfa(order.totalAmount), bold: true),
          const SizedBox(height: 8),
          _line(
            'Moyen de paiement',
            order.paymentMethod?.labelFr ?? 'Non renseigné',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge(
              label: order.paymentStatus.labelFr,
              color: order.paymentStatus.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: bold ? 15 : 13,
              fontWeight: FontWeight.w700,
              color: bold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsSection extends ConsumerWidget {
  const _ActionsSection({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCancel = OrderStatusService.canCancel(order);
    final canRetry = OrderStatusService.canRetryPayment(order);
    final canReorder = OrderStatusService.canReorder(order);
    final isReady =
        order.orderStatus == OrderStatus.preteAEtreRecuperee;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canCancel)
          OutlinedButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Annuler la commande'),
                  content: const Text(
                    'Souhaitez-vous vraiment annuler cette commande ?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Non'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Oui, annuler'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                final success = await ref
                    .read(orderProvider.notifier)
                    .cancelOrder(order.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Commande annulée.'
                            : 'Cette commande ne peut plus être annulée.',
                      ),
                      backgroundColor:
                          success ? AppColors.primary : AppColors.alert,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.alert,
              side: const BorderSide(color: AppColors.alert),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Annuler ma commande'),
          ),
        if (canRetry) ...[
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Réessayer le paiement',
            onPressed: () => context.push(AppRoutes.payment),
          ),
        ],
        if (isReady) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Votre commande est prête. Rendez-vous au point de retrait avec la référence ${order.reference}.',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          ),
        ],
        if (canReorder) ...[
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Commander à nouveau',
            onPressed: () => context.go(AppRoutes.catalog),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Le signalement de problème sera disponible prochainement.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Signaler un problème'),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.orders),
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          child: const Text('Retour à mes commandes'),
        ),
      ],
    );
  }
}

class _WhiteChip extends StatelessWidget {
  const _WhiteChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
