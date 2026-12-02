import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/core/widgets/status_badge.dart';
import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/order/domain/services/order_status_service.dart';
import 'package:mediliv/features/order/presentation/providers/order_provider.dart';

class OrderConfirmationPage extends ConsumerStatefulWidget {
  const OrderConfirmationPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderConfirmationPage> createState() =>
      _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends ConsumerState<OrderConfirmationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(orderByIdProvider(widget.orderId));

    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Commande introuvable',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Aucune commande confirmée n’a été trouvée pour cette référence.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Retour à l’accueil',
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isPendingPayment = order.paymentStatus == PaymentStatus.enCours;
    final isFailed = order.paymentStatus == PaymentStatus.echec;
    final icon = isFailed
        ? Icons.error_outline_rounded
        : isPendingPayment
            ? Icons.hourglass_top_rounded
            : Icons.check_circle_rounded;
    final iconColor = isFailed
        ? AppColors.alert
        : isPendingPayment
            ? const Color(0xFFE8A317)
            : AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: _scale,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(icon, color: iconColor, size: 52),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      OrderStatusService.confirmationTitle(order),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      OrderStatusService.confirmationSubtitle(order),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    if (!isPendingPayment && !isFailed) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Nous vous tiendrons informé de son évolution.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _OrderInfoCard(order: order),
                    const SizedBox(height: 12),
                    _ReceptionCard(order: order),
                    if (loyaltyPointsEnabled &&
                        !isPendingPayment &&
                        !isFailed &&
                        ref.watch(lastEarnedLoyaltyPointsProvider) > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Text(
                          'Félicitations ! Vous avez gagné ${ref.watch(lastEarnedLoyaltyPointsProvider)} points grâce à votre commande.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                12 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                children: [
                  if (!isFailed)
                    PrimaryButton(
                      label: 'Suivre ma commande',
                      onPressed: () => context.push(
                        AppRoutes.orderTracking(order.id),
                      ),
                    ),
                  if (isFailed)
                    PrimaryButton(
                      label: 'Réessayer le paiement',
                      onPressed: () => context.push(AppRoutes.payment),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.orders),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Voir mes commandes',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.home),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text('Retour à l’accueil'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderInfoCard extends StatelessWidget {
  const _OrderInfoCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('Référence', order.reference),
          _row('Date', formatDateTimeFr(order.createdAt)),
          _row('Articles', '${order.itemCount}'),
          _row('Montant total', formatFcfa(order.totalAmount), highlight: true),
          _row('Mode de réception', order.receptionMode.labelFr),
          _row(
            'Moyen de paiement',
            order.paymentMethod?.labelFr ?? 'Non renseigné',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(
                label: order.paymentStatus.labelFr,
                color: order.paymentStatus.color,
              ),
              StatusBadge(
                label: order.orderStatus.labelFr,
                color: order.orderStatus.color,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
                color: highlight ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceptionCard extends StatelessWidget {
  const _ReceptionCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final isDelivery = order.receptionMode == ReceptionMode.homeDelivery;
    final address = order.deliveryAddress;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDelivery ? 'Adresse de livraison' : 'Point de retrait',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          if (isDelivery && address != null) ...[
            Text(
              '${order.customerFirstName ?? ''} ${order.customerLastName ?? ''}'
                  .trim(),
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            Text(
              address.summary,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            if (address.landmark.isNotEmpty)
              Text(
                'Repère : ${address.landmark}',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            Text(
              'Contact : +226 ${address.phoneNumber}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ] else ...[
            Text(
              order.pickupPointName ?? 'Point de retrait Mediliv',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            Text(
              'Présentez votre référence ${order.reference} lors du retrait.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
