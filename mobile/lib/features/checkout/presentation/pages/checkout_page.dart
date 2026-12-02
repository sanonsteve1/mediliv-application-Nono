import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/services/location_service.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/widgets/custom_text_field.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:mediliv/features/checkout/presentation/widgets/checkout_stepper.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/order/presentation/providers/order_provider.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  late final TextEditingController _district;
  late final TextEditingController _geoAddress;
  bool _locating = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    final state = ref.read(checkoutProvider);
    // La référence provisoire est déjà générée dans CheckoutNotifier.
    _district = TextEditingController(text: state.district);
    _geoAddress = TextEditingController(text: state.street);
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  @override
  void dispose() {
    _district.dispose();
    _geoAddress.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _locationError = null;
    });
    final result = await locationService.getCurrentPosition();
    if (!mounted) return;
    final position = result.position;
    if (position == null) {
      setState(() {
        _locating = false;
        _locationError = result.errorMessage ??
            'Impossible de récupérer votre position.';
      });
      return;
    }
    final described = await locationService.describePosition(
      position.latitude,
      position.longitude,
    );
    if (!mounted) return;
    final coords =
        '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
    final label = described == null ? coords : '${described.label} · $coords';
    _geoAddress.text = label;
    ref.read(checkoutProvider.notifier).setGeographicAddress(
          label: label,
          latitude: position.latitude,
          longitude: position.longitude,
          city: described?.city,
        );
    setState(() => _locating = false);
  }

  void _syncDelivery() {
    ref.read(checkoutProvider.notifier).updateDelivery(
          district: _district.text,
        );
  }

  void _continueToPayment() {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre panier est vide.'),
          backgroundColor: AppColors.alert,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    for (final item in cart.items) {
      if (!item.product.isAvailable || item.quantity > item.product.stock) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Stock insuffisant pour « ${item.product.name} ».',
            ),
            backgroundColor: AppColors.alert,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    _syncDelivery();

    final error = ref.read(checkoutProvider.notifier).validate(
          pickupPoints: ref.read(pickupPointsProvider).valueOrNull ?? const [],
        );
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.alert,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ref.read(orderProvider.notifier).prepareDraftOrder();
    context.push(AppRoutes.payment);
  }

  @override
  Widget build(BuildContext context) {
    final checkout = ref.watch(checkoutProvider);
    final totals = ref.watch(checkoutTotalsProvider);
    final cart = ref.watch(cartProvider);
    final pickupAsync = ref.watch(pickupPointsProvider);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Finaliser ma commande')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Votre panier est vide',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Retour à la boutique',
                  onPressed: () => context.go(AppRoutes.catalog),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Finaliser ma commande',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: CheckoutStepper(currentStep: 1),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Mode de réception'),
                  const SizedBox(height: 10),
                  _ReceptionCard(
                    selected:
                        checkout.receptionMode == ReceptionMode.homeDelivery,
                    title: 'Livraison à domicile',
                    subtitle: 'Recevez votre commande à l’adresse indiquée.',
                    icon: Icons.home_outlined,
                    onTap: () => ref
                        .read(checkoutProvider.notifier)
                        .setReceptionMode(ReceptionMode.homeDelivery),
                  ),
                  const SizedBox(height: 10),
                  _ReceptionCard(
                    selected:
                        checkout.receptionMode == ReceptionMode.pickupPoint,
                    title: 'Retrait en point de vente',
                    subtitle: 'Récupérez votre commande dans un point Mediliv.',
                    icon: Icons.storefront_outlined,
                    onTap: () => ref
                        .read(checkoutProvider.notifier)
                        .setReceptionMode(ReceptionMode.pickupPoint),
                  ),
                  const SizedBox(height: 16),
                  if (checkout.receptionMode == ReceptionMode.homeDelivery) ...[
                    CustomTextField(
                      label: 'Adresse géographique',
                      hint: _locating
                          ? 'Récupération de votre position…'
                          : 'Adresse détectée automatiquement',
                      controller: _geoAddress,
                      prefixIcon: Icons.my_location_outlined,
                      enabled: false,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _locating ? null : _locate,
                        icon: _locating
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh, size: 18),
                        label: Text(_locating ? 'Localisation…' : 'Actualiser'),
                      ),
                    ),
                    if (_locationError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _locationError!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.alert,
                          ),
                        ),
                      ),
                    CustomTextField(
                      label: 'Secteur ou quartier (facultatif)',
                      controller: _district,
                      onChanged: (_) => _syncDelivery(),
                    ),
                  ] else ...[
                    ...pickupAsync.when<List<Widget>>(
                      loading: () => const [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ],
                      error: (error, _) => [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Impossible de charger les points de retrait.',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.alert,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    ref.invalidate(pickupPointsProvider),
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      data: (points) => points.isEmpty
                          ? [
                              Text(
                                'Aucun point de retrait disponible pour le moment.',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ]
                          : points.map<Widget>((point) {
                      final selected = checkout.pickupPointId == point.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: point.isAvailable
                                ? () => ref
                                    .read(checkoutProvider.notifier)
                                    .selectPickupPoint(point.id)
                                : null,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: selected ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: point.isAvailable
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          point.name,
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          point.district.isEmpty
                                              ? point.address
                                              : '${point.address} · ${point.district}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          point.hours,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          point.isAvailable
                                              ? 'Disponible'
                                              : 'Indisponible',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: point.isAvailable
                                                ? AppColors.primary
                                                : AppColors.alert,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                          }).toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const _SectionTitle('Récapitulatif de commande'),
                  const SizedBox(height: 10),
                  Container(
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
                          '${totals.itemCount} produit(s)',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...cart.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.product.name} × ${item.quantity}',
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                ),
                                Text(
                                  formatFcfa(item.totalPrice),
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 18),
                        _line('Sous-total', formatFcfa(totals.subtotal)),
                        _line(
                          'Frais de livraison',
                          formatFcfa(totals.deliveryFee),
                        ),
                        if (totals.discount > 0)
                          _line(
                            'Réductions',
                            '- ${formatFcfa(totals.discount)}',
                          ),
                        if (totals.loyaltyDiscount > 0)
                          _line(
                            'Avantage fidélité',
                            '- ${formatFcfa(totals.loyaltyDiscount)}',
                          ),
                        const SizedBox(height: 6),
                        _line(
                          'Montant total',
                          formatFcfa(totals.total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  if (loyaltyRewardsEnabled) ...[
                    const SizedBox(height: 12),
                    _LoyaltyCheckoutSection(),
                  ],
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: checkout.confirmedAccuracy,
                    activeColor: AppColors.primary,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      'Je confirme l’exactitude des informations de ma commande.',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    onChanged: (value) => ref
                        .read(checkoutProvider.notifier)
                        .setConfirmedAccuracy(value ?? false),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: PrimaryButton(
              label: 'Continuer vers le paiement',
              onPressed: _continueToPayment,
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: bold ? 14 : 13,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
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

class _LoyaltyCheckoutSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(loyaltyAccountProvider);
    final redemptions = ref.watch(availableCheckoutRedemptionsProvider);
    final selected = ref.watch(selectedCheckoutRedemptionProvider);
    final totals = ref.watch(checkoutTotalsProvider);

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
            'Programme de fidélité Mediliv',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Solde : ${account.availablePoints} points',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          Text(
            'Réduction fidélité appliquée : ${formatFcfa(totals.loyaltyDiscount)}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (redemptions.isEmpty)
            Text(
              'Aucune récompense disponible. Échangez des points pour en obtenir.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            )
          else
            ...redemptions.map((r) {
              final isSelected = selected?.id == r.id;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  r.rewardName ?? 'Récompense',
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                subtitle: Text(
                  'Code ${r.redemptionCode}',
                  style: GoogleFonts.poppins(fontSize: 11),
                ),
                onTap: () {
                  ref.read(selectedCheckoutRedemptionProvider.notifier).state =
                      isSelected ? null : r;
                },
              );
            }),
          if (selected != null)
            TextButton(
              onPressed: () =>
                  ref.read(selectedCheckoutRedemptionProvider.notifier).state =
                      null,
              child: const Text('Retirer l’avantage fidélité'),
            ),
        ],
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

class _ReceptionCard extends StatelessWidget {
  const _ReceptionCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary),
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
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
