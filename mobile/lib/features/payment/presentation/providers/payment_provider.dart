import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/network/api_exception.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/payment.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/data/order_api_codes.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/presentation/providers/order_provider.dart';
import 'package:mediliv/features/payment/data/api_payment_service.dart';
import 'package:mediliv/features/payment/data/payment_service.dart';
import 'package:mediliv/features/payment/data/yengapay_service.dart';

enum PaymentUiPhase { idle, loading, success, failure, pending, checkout }

class PaymentUiState {
  const PaymentUiState({
    this.selectedMethod,
    this.phone = '',
    this.phase = PaymentUiPhase.idle,
    this.message,
    this.lastPayment,
    this.checkoutUrl,
    this.paiementId,
    this.checkoutAmount,
  });

  final PaymentMethodType? selectedMethod;
  final String phone;
  final PaymentUiPhase phase;
  final String? message;
  final Payment? lastPayment;
  final String? checkoutUrl;
  final String? paiementId;
  final double? checkoutAmount;

  bool get isLoading => phase == PaymentUiPhase.loading;

  PaymentUiState copyWith({
    PaymentMethodType? selectedMethod,
    String? phone,
    PaymentUiPhase? phase,
    String? message,
    Payment? lastPayment,
    String? checkoutUrl,
    String? paiementId,
    double? checkoutAmount,
    bool clearMessage = false,
    bool clearCheckout = false,
  }) {
    return PaymentUiState(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      phone: phone ?? this.phone,
      phase: phase ?? this.phase,
      message: clearMessage ? null : (message ?? this.message),
      lastPayment: lastPayment ?? this.lastPayment,
      checkoutUrl: clearCheckout ? null : (checkoutUrl ?? this.checkoutUrl),
      paiementId: clearCheckout ? null : (paiementId ?? this.paiementId),
      checkoutAmount:
          clearCheckout ? null : (checkoutAmount ?? this.checkoutAmount),
    );
  }
}

final yengaPayServiceProvider = Provider<YengaPayService>((ref) {
  return YengaPayService(ref.watch(apiClientProvider));
});

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return ApiPaymentService(ref.watch(apiClientProvider));
});

final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentUiState>((ref) {
  return PaymentNotifier(ref);
});

class PaymentNotifier extends StateNotifier<PaymentUiState> {
  PaymentNotifier(this._ref) : super(const PaymentUiState());

  final Ref _ref;
  bool _processing = false;

  /// Commande déjà enregistrée côté API pour la tentative de paiement en cours
  /// (évite de recréer la commande à chaque nouvel essai).
  Order? _pendingOrder;

  /// Paiement déjà enregistré mais dont la confirmation de commande a échoué.
  Payment? _pendingPayment;

  /// Commande confirmée après un retour YengaPay réussi.
  Order? lastConfirmed;

  void selectMethod(PaymentMethodType method) {
    state = state.copyWith(selectedMethod: method, clearMessage: true);
  }

  void setPhone(String phone) {
    state = state.copyWith(phone: phone);
  }

  void resetPhase() {
    state = state.copyWith(phase: PaymentUiPhase.idle, clearMessage: true);
  }

  bool _sameOrder(Order a, Order b) {
    return a.reference == b.reference &&
        a.totalAmount == b.totalAmount &&
        a.itemCount == b.itemCount &&
        a.receptionMode == b.receptionMode &&
        a.pickupPointId == b.pickupPointId;
  }

  void _fail(String message) {
    state = state.copyWith(phase: PaymentUiPhase.failure, message: message);
  }

  Future<Order?> submit() async {
    if (_processing) return null;
    final method = state.selectedMethod;
    if (method == null) {
      _fail('Veuillez sélectionner un moyen de paiement.');
      return null;
    }

    final digits = state.phone.replaceAll(RegExp(r'\D'), '');
    if (method.isMobileMoney && (digits.length < 8 || digits.length > 15)) {
      _fail('Le numéro de paiement est invalide.');
      return null;
    }

    final orders = _ref.read(orderProvider.notifier);
    var draft = orders.prepareDraftOrder(paymentMethod: method);
    if (draft == null) {
      _fail(
        'Impossible de préparer la commande. Vérifiez votre connexion, '
        'votre panier et les stocks.',
      );
      return null;
    }

    _processing = true;
    state = state.copyWith(
      phase: PaymentUiPhase.loading,
      message: 'Traitement en cours…',
    );

    var paymentRecorded = false;
    try {
      // 1. Enregistrer la commande (UUID réel) AVANT le paiement.
      Order persisted;
      final pending = _pendingOrder;
      if (pending != null && _sameOrder(pending, draft)) {
        persisted = pending;
      } else {
        if (pending != null) {
          // Panier / mode modifié : l'ancienne commande en attente est annulée.
          await orders.cancelOrder(pending.id);
          _pendingPayment = null;
          _ref.read(checkoutProvider.notifier).refreshReference();
          draft = orders.prepareDraftOrder(paymentMethod: method) ?? draft;
        }
        persisted = await orders.persistDraft(draft);
        _pendingOrder = persisted;
      }

      // 2. Mobile Money : intention YengaPay, puis page de checkout.
      if (method.isMobileMoney) {
        final previous = _pendingPayment;
        if (previous != null && previous.status == PaymentStatus.paye) {
          paymentRecorded = true;
          return _confirmPaid(
            persisted: persisted,
            payment: previous,
            method: method,
          );
        }
        final checkout = await _ref.read(yengaPayServiceProvider).create(
              orderId: persisted.id,
              modePaiement: method.apiCode,
            );
        state = state.copyWith(
          phase: PaymentUiPhase.checkout,
          checkoutUrl: checkout.checkoutUrl,
          paiementId: checkout.paiementId,
          checkoutAmount: persisted.totalAmount,
          lastPayment: Payment(
            id: checkout.paiementId,
            orderId: persisted.id,
            method: method,
            amount: persisted.totalAmount,
            status: checkout.status,
            transactionReference: checkout.transactionId ?? checkout.reference,
            createdAt: DateTime.now(),
          ),
          message: 'Finalisez le paiement sur la page sécurisée YengaPay.',
        );
        return null;
      }

      // 2b. Espèces, ou paiement déjà accepté dont la confirmation a échoué.
      final service = _ref.read(paymentServiceProvider);
      Payment payment;
      final previous = _pendingPayment;
      if (previous != null) {
        payment = previous;
      } else {
        payment = await service.confirmCashOnDelivery(
          orderId: persisted.id,
          amount: persisted.totalAmount,
        );
      }
      paymentRecorded = true;
      state = state.copyWith(lastPayment: payment, clearCheckout: true);

      if (payment.status == PaymentStatus.echec) {
        // La commande reste EN_ATTENTE pour permettre un nouvel essai.
        orders.markPayment(
          persisted.id,
          method: method,
          status: PaymentStatus.echec,
        );
        _fail(
          'Le paiement a échoué. Vous pouvez réessayer avec un autre moyen.',
        );
        return null;
      }

      if (payment.status == PaymentStatus.enCours) {
        orders.markPayment(
          persisted.id,
          method: method,
          status: PaymentStatus.enCours,
        );
        state = state.copyWith(
          phase: PaymentUiPhase.pending,
          message:
              'Paiement en cours. La confirmation définitive arrivera sous peu.',
        );
        return null;
      }

      paymentRecorded = true;
      return _confirmPaid(
        persisted: persisted,
        payment: payment,
        method: method,
      );
    } on ApiException catch (e) {
      _fail(_errorMessage(e.message, paymentRecorded));
      return null;
    } catch (e) {
      _fail(_errorMessage(e.toString(), paymentRecorded));
      return null;
    } finally {
      _processing = false;
    }
  }

  /// Après un statut YengaPay `PAYE` : confirme la commande et vide le panier.
  Future<Order?> finalizeGatewayPayment() async {
    final paiementId = state.paiementId;
    final method = state.selectedMethod;
    final pending = _pendingOrder;
    if (paiementId == null || method == null || pending == null) {
      _fail('Session de paiement introuvable. Recommencez le paiement.');
      return null;
    }
    if (_processing) return lastConfirmed;
    _processing = true;
    try {
      final status =
          await _ref.read(yengaPayServiceProvider).checkStatus(paiementId);
      if (status == PaymentStatus.echec) {
        markGatewayFailed();
        return null;
      }
      if (status != PaymentStatus.paye) {
        state = state.copyWith(
          phase: PaymentUiPhase.pending,
          message: 'Le paiement n’est pas encore confirmé.',
        );
        return null;
      }
      final payment = Payment(
        id: paiementId,
        orderId: pending.id,
        method: method,
        amount: pending.totalAmount,
        status: PaymentStatus.paye,
        transactionReference: state.lastPayment?.transactionReference,
        createdAt: state.lastPayment?.createdAt ?? DateTime.now(),
      );
      return _confirmPaid(persisted: pending, payment: payment, method: method);
    } on ApiException catch (e) {
      _fail(e.message);
      return null;
    } catch (e) {
      _fail(e.toString());
      return null;
    } finally {
      _processing = false;
    }
  }

  void markGatewayFailed() {
    final pending = _pendingOrder;
    if (pending != null) {
      _ref.read(orderProvider.notifier).markPayment(
            pending.id,
            method: state.selectedMethod,
            status: PaymentStatus.echec,
          );
    }
    _fail('Le paiement a échoué. Vous pouvez réessayer avec un autre moyen.');
  }

  Future<Order?> _confirmPaid({
    required Order persisted,
    required Payment payment,
    required PaymentMethodType method,
  }) async {
    final orders = _ref.read(orderProvider.notifier);
    _pendingPayment = payment;
    state = state.copyWith(lastPayment: payment);

    final confirmed = await orders.confirmOrder(
      persisted.copyWith(
        paymentMethod: method,
        orderStatus: OrderStatus.confirmee,
        paymentStatus: payment.status,
      ),
    );
    _pendingOrder = null;
    _pendingPayment = null;
    lastConfirmed = confirmed;

    var earned = 0;
    if (loyaltyPointsEnabled && payment.status == PaymentStatus.paye) {
      earned = _ref.read(loyaltyProvider.notifier).creditOrder(
            orderId: confirmed.id,
            amount: confirmed.totalAmount,
          );
      final redemption = _ref.read(selectedCheckoutRedemptionProvider);
      if (redemption != null) {
        _ref.read(loyaltyProvider.notifier).markRedemptionUsed(redemption.id);
        _ref.read(selectedCheckoutRedemptionProvider.notifier).state = null;
      }
    }
    _ref.read(lastEarnedLoyaltyPointsProvider.notifier).state = earned;

    state = state.copyWith(
      phase: PaymentUiPhase.success,
      message: method == PaymentMethodType.cashOnDelivery
          ? 'Votre commande a été confirmée. Paiement à la livraison.'
          : 'Paiement accepté. Votre commande est confirmée.',
      clearCheckout: true,
    );
    return confirmed;
  }

  String _errorMessage(String detail, bool paymentRecorded) {
    final clean = userFacingMessage(
      detail,
      fallback: 'Le paiement n’a pas pu être confirmé.',
    );
    if (paymentRecorded) {
      return 'Le paiement est enregistré, mais la commande n’a pas pu être '
          'confirmée. $clean';
    }
    return clean;
  }
}
