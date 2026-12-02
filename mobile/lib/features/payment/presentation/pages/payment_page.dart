import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/constants/checkout_config.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:mediliv/features/checkout/presentation/widgets/checkout_stepper.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/authentication/presentation/widgets/phone_countries.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/payment/presentation/providers/payment_provider.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final phone = ref.read(checkoutProvider).phone.isNotEmpty
        ? ref.read(checkoutProvider).phone
        : ref.read(userSessionProvider).phone;
    _phoneController = TextEditingController(text: phone);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentProvider.notifier).setPhone(phone);
      ref.read(paymentProvider.notifier).resetPhase();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final cart = ref.read(cartProvider);
    if (cart.isEmpty &&
        ref.read(paymentProvider).phase != PaymentUiPhase.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre panier est vide.'),
          backgroundColor: AppColors.alert,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final order = await ref.read(paymentProvider.notifier).submit();
    if (!mounted) return;

    final ui = ref.read(paymentProvider);
    if (ui.phase == PaymentUiPhase.checkout) {
      final paid = await context.push<bool>(AppRoutes.yengaPayCheckout);
      if (!mounted) return;
      if (paid == true) {
        final confirmed = ref.read(paymentProvider.notifier).lastConfirmed;
        if (confirmed != null) {
          context.go(AppRoutes.orderConfirmation(confirmed.id));
        }
      } else if (ref.read(paymentProvider).message != null) {
        final phase = ref.read(paymentProvider).phase;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(ref.read(paymentProvider).message!),
              backgroundColor: phase == PaymentUiPhase.failure
                  ? AppColors.alert
                  : AppColors.secondary,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    if (ui.message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ui.message!),
            backgroundColor: ui.phase == PaymentUiPhase.success
                ? AppColors.primary
                : ui.phase == PaymentUiPhase.pending
                    ? AppColors.secondary
                    : AppColors.alert,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }

    if (order != null && ui.phase == PaymentUiPhase.success) {
      context.go(AppRoutes.orderConfirmation(order.id));
    }
  }

  IconData _methodIcon(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.orangeMoney:
        return Icons.phone_android_rounded;
      case PaymentMethodType.moovMoney:
        return Icons.smartphone_rounded;
      case PaymentMethodType.cashOnDelivery:
        return Icons.payments_outlined;
    }
  }

  Color _methodColor(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.orangeMoney:
        return const Color(0xFFFF7900);
      case PaymentMethodType.moovMoney:
        return const Color(0xFF0066B3);
      case PaymentMethodType.cashOnDelivery:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkout = ref.watch(checkoutProvider);
    final session = ref.watch(userSessionProvider);
    final totals = ref.watch(checkoutTotalsProvider);
    final payment = ref.watch(paymentProvider);
    final methods = CheckoutConfig.enabledPaymentMethods;
    final fullName = '${checkout.firstName} ${checkout.lastName}'.trim();
    final displayName = fullName.isEmpty ? session.fullName : fullName;
    final phone = checkout.phone.trim().isNotEmpty
        ? checkout.phone.trim()
        : session.phone.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Choisir mon moyen de paiement',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: CheckoutStepper(currentStep: 2),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sélectionnez le moyen de paiement qui vous convient.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                          displayName,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatStoredPhone(phone),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Référence provisoire : ${checkout.provisionalReference ?? '-'}',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Montant total : ${formatFcfa(totals.total)}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${totals.itemCount} produit(s) · ${checkout.receptionMode.labelFr}',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Moyens de paiement',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...methods.map((method) {
                    final selected = payment.selectedMethod == method;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => ref
                              .read(paymentProvider.notifier)
                              .selectMethod(method),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _methodColor(method)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _methodIcon(method),
                                    color: _methodColor(method),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        method.labelFr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        method.descriptionFr,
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
                      ),
                    );
                  }),
                  if (payment.selectedMethod?.isMobileMoney == true) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Montant à payer : ${formatFcfa(totals.total)}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Le règlement Mobile Money est effectué sur la page sécurisée YengaPay (Orange Money ou Moov Money).',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (payment.selectedMethod ==
                      PaymentMethodType.cashOnDelivery) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Vous réglerez le montant de votre commande à sa réception.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'Vos informations sont traitées de manière sécurisée.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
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
              label: payment.selectedMethod == PaymentMethodType.cashOnDelivery
                  ? 'Confirmer ma commande'
                  : 'Payer',
              isLoading: payment.isLoading,
              isEnabled: payment.selectedMethod != null,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}