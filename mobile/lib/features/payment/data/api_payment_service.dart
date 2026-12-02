import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/order/data/order_api_codes.dart';
import 'package:mediliv/features/order/domain/models/payment.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/payment/data/payment_service.dart';

/// Enregistre un paiement à la livraison via POST `/paiement/enregistrer`.
///
/// Le Mobile Money passe par YengaPay (`YengaPayService`), pas par cette classe.
class ApiPaymentService implements PaymentService {
  ApiPaymentService(this._api);

  final ApiClient _api;

  @override
  Future<Payment> processMobileMoney({
    required String orderId,
    required PaymentMethodType method,
    required double amount,
    required String phoneNumber,
  }) {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final prefix = method == PaymentMethodType.moovMoney ? 'MOOV' : 'OM';
    return _register(
      orderId: orderId,
      method: method,
      amount: amount,
      status: PaymentStatus.paye,
      reference: 'PAY-$stamp',
      externalReference: '$prefix-$stamp',
    );
  }

  @override
  Future<Payment> confirmCashOnDelivery({
    required String orderId,
    required double amount,
  }) {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return _register(
      orderId: orderId,
      method: PaymentMethodType.cashOnDelivery,
      amount: amount,
      status: PaymentStatus.paiementALaLivraison,
      reference: 'PAY-$stamp',
      externalReference: 'COD-$stamp',
    );
  }

  Future<Payment> _register({
    required String orderId,
    required PaymentMethodType method,
    required double amount,
    required PaymentStatus status,
    required String reference,
    required String externalReference,
  }) async {
    final data = await _api.post(
      '/paiement/enregistrer',
      body: {
        'idCommande': orderId,
        'referencePaiement': reference,
        'modePaiement': method.apiCode,
        'montant': toApiAmount(amount),
        'statut': status.apiCode,
        'referenceExterne': externalReference,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse paiement invalide.');
    }

    return Payment(
      id: data['idPaiement']?.toString() ?? reference,
      orderId: orderId,
      method: method,
      amount: data['montant'] != null ? fromApiAmount(data['montant']) : amount,
      status: data['statut'] != null
          ? PaymentStatusApi.fromApi(data['statut'].toString())
          : status,
      transactionReference: (data['referenceExterne'] ??
              data['referencePaiement'] ??
              externalReference)
          .toString(),
      createdAt: DateTime.tryParse(
            (data['dateCreation'] ?? '')
                .toString()
                .replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m.group(1)!),
          )?.toLocal() ??
          DateTime.now(),
    );
  }
}
