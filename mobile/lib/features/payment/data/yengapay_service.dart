import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/data/order_api_codes.dart';

class YengaPayCheckout {
  const YengaPayCheckout({
    required this.paiementId,
    required this.orderId,
    required this.checkoutUrl,
    required this.reference,
    this.transactionId,
    required this.status,
  });

  final String paiementId;
  final String orderId;
  final String checkoutUrl;
  final String reference;
  final String? transactionId;
  final PaymentStatus status;
}

/// Client de l'agrégateur YengaPay, via le backend Spring Boot.
class YengaPayService {
  YengaPayService(this._api);

  final ApiClient _api;

  static const _createTimeout = Duration(seconds: 45);

  Future<YengaPayCheckout> create({
    required String orderId,
    required String modePaiement,
  }) async {
    final data = await _api.post(
      '/paiement/yengapay/creer',
      body: {
        'idCommande': orderId,
        'modePaiement': modePaiement,
      },
      timeout: _createTimeout,
    );
    if (data is! Map) {
      throw StateError('Réponse YengaPay invalide.');
    }
    final map = Map<String, dynamic>.from(data);
    final url = map['checkoutUrl']?.toString() ?? '';
    final paiementId = map['paiementId']?.toString() ?? '';
    if (url.isEmpty || paiementId.isEmpty) {
      throw StateError('Page de paiement YengaPay indisponible.');
    }
    return YengaPayCheckout(
      paiementId: paiementId,
      orderId: map['idCommande']?.toString() ?? orderId,
      checkoutUrl: url,
      reference: map['reference']?.toString() ?? '',
      transactionId: map['transactionId']?.toString(),
      status: PaymentStatusApi.fromApi(map['statut']?.toString()),
    );
  }

  Future<PaymentStatus> checkStatus(String paiementId) async {
    final data = await _api.get('/paiement/yengapay/statut/$paiementId');
    if (data is! Map) {
      throw StateError('Statut de paiement invalide.');
    }
    return PaymentStatusApi.fromApi(data['statut']?.toString());
  }

  /// Interroge le backend jusqu'à un statut final, ou `null` si le délai est dépassé.
  Future<PaymentStatus?> pollStatus(
    String paiementId, {
    int maxAttempts = 45,
    Duration interval = const Duration(seconds: 2),
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final status = await checkStatus(paiementId);
        if (status == PaymentStatus.paye || status == PaymentStatus.echec) {
          return status;
        }
      } catch (_) {
        // Un échec réseau ponctuel ne coupe pas la vérification.
      }
      await Future<void>.delayed(interval);
    }
    return null;
  }
}
