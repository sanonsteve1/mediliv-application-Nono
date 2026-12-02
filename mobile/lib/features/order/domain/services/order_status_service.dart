import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';

/// Libellés et règles métier des statuts (affichage français).
abstract final class OrderStatusService {
  static String headlineFor(Order order) {
    switch (order.paymentStatus) {
      case PaymentStatus.enCours:
        return 'Votre demande de paiement est en cours de traitement.';
      case PaymentStatus.echec:
        return 'Le paiement n’a pas abouti. Vous pouvez réessayer.';
      case PaymentStatus.enAttente:
        if (order.orderStatus == OrderStatus.enAttente) {
          return 'Votre commande est en attente de confirmation.';
        }
        break;
      default:
        break;
    }

    switch (order.orderStatus) {
      case OrderStatus.enAttente:
        return 'Votre commande est en attente.';
      case OrderStatus.confirmee:
        return 'Votre commande est confirmée.';
      case OrderStatus.enPreparation:
        return 'Votre commande est en préparation.';
      case OrderStatus.preteAEtreRecuperee:
        return 'Votre commande est prête à être récupérée.';
      case OrderStatus.enCoursDeLivraison:
        return 'Votre commande est en cours de livraison.';
      case OrderStatus.livree:
        return order.receptionMode == ReceptionMode.pickupPoint
            ? 'Votre commande a été récupérée.'
            : 'Votre commande a été livrée.';
      case OrderStatus.annulee:
        return 'Votre commande a été annulée.';
    }
  }

  static String confirmationTitle(Order order) {
    if (order.paymentStatus == PaymentStatus.enCours) {
      return 'Paiement en cours';
    }
    if (order.paymentStatus == PaymentStatus.echec) {
      return 'Paiement non abouti';
    }
    return 'Merci pour votre commande !';
  }

  static String confirmationSubtitle(Order order) {
    if (order.paymentStatus == PaymentStatus.enCours) {
      return 'Votre demande de paiement est en cours de traitement.';
    }
    if (order.paymentStatus == PaymentStatus.echec) {
      return 'Le paiement n’a pas abouti. Vous pouvez réessayer.';
    }
    return 'Votre commande a bien été enregistrée sur Mediliv.';
  }

  static bool canCancel(Order order) {
    return order.orderStatus == OrderStatus.enAttente ||
        order.orderStatus == OrderStatus.confirmee;
  }

  static bool canRetryPayment(Order order) {
    return order.paymentStatus == PaymentStatus.echec;
  }

  static bool canReorder(Order order) {
    return order.orderStatus == OrderStatus.livree;
  }

  static bool isTerminal(OrderStatus status) {
    return status == OrderStatus.livree || status == OrderStatus.annulee;
  }

  static bool canTransition(OrderStatus from, OrderStatus to) {
    switch (from) {
      case OrderStatus.enAttente:
        return to == OrderStatus.confirmee || to == OrderStatus.annulee;
      case OrderStatus.confirmee:
        return to == OrderStatus.enPreparation || to == OrderStatus.annulee;
      case OrderStatus.enPreparation:
        return to == OrderStatus.preteAEtreRecuperee ||
            to == OrderStatus.enCoursDeLivraison;
      case OrderStatus.preteAEtreRecuperee:
        return to == OrderStatus.livree;
      case OrderStatus.enCoursDeLivraison:
        return to == OrderStatus.livree;
      case OrderStatus.livree:
      case OrderStatus.annulee:
        return false;
    }
  }

  static List<OrderStatus> timelineBlueprint(ReceptionMode mode) {
    return [
      OrderStatus.enAttente,
      OrderStatus.confirmee,
      OrderStatus.enPreparation,
      if (mode == ReceptionMode.pickupPoint)
        OrderStatus.preteAEtreRecuperee
      else
        OrderStatus.enCoursDeLivraison,
      OrderStatus.livree,
    ];
  }

  static String timelineTitle(OrderStatus status, ReceptionMode mode) {
    switch (status) {
      case OrderStatus.enAttente:
        return 'Commande enregistrée';
      case OrderStatus.confirmee:
        return 'Commande confirmée';
      case OrderStatus.enPreparation:
        return 'Préparation de la commande';
      case OrderStatus.preteAEtreRecuperee:
        return 'Commande prête';
      case OrderStatus.enCoursDeLivraison:
        return 'Livraison en cours';
      case OrderStatus.livree:
        return mode == ReceptionMode.pickupPoint
            ? 'Commande récupérée'
            : 'Commande livrée';
      case OrderStatus.annulee:
        return 'Commande annulée';
    }
  }

  static String timelineDescription(OrderStatus status, ReceptionMode mode) {
    switch (status) {
      case OrderStatus.enAttente:
        return 'Votre commande a été enregistrée.';
      case OrderStatus.confirmee:
        return 'Votre commande a été confirmée.';
      case OrderStatus.enPreparation:
        return 'Les produits de votre commande sont en cours de préparation.';
      case OrderStatus.preteAEtreRecuperee:
        return 'Votre commande est prête à être récupérée.';
      case OrderStatus.enCoursDeLivraison:
        return 'Votre commande est prise en charge pour la livraison.';
      case OrderStatus.livree:
        return mode == ReceptionMode.pickupPoint
            ? 'Votre commande a été récupérée au point de retrait.'
            : 'Votre commande a été remise au destinataire.';
      case OrderStatus.annulee:
        return 'Cette commande a été annulée.';
    }
  }
}
