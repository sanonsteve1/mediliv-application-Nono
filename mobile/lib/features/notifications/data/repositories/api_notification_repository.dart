import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/notifications/domain/models/app_notification.dart';

class ApiNotificationRepository {
  ApiNotificationRepository(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> listForUser(String userId) async {
    final links = await _api.get('/notification-utilisateur/lister');
    final notifs = await _api.get('/notification/lister');
    if (links is! List || notifs is! List) return const [];

    final byId = <String, Map<String, dynamic>>{};
    for (final n in notifs.whereType<Map<String, dynamic>>()) {
      final id = n['idNotification']?.toString().toLowerCase();
      if (id != null) byId[id] = n;
    }

    final result = <AppNotification>[];
    for (final link in links.whereType<Map<String, dynamic>>()) {
      if (link['idUtilisateur']?.toString().toLowerCase() !=
          userId.toLowerCase()) {
        continue;
      }
      final notifId = link['idNotification']?.toString();
      final notif = notifId == null ? null : byId[notifId.toLowerCase()];
      if (notif == null) continue;
      result.add(
        AppNotification(
          id: link['idNotificationUtilisateur']?.toString() ?? notifId!,
          userId: userId,
          title: (notif['titre'] ?? '').toString(),
          message: (notif['contenu'] ?? '').toString(),
          category: _category(notif['typeNotification']?.toString()),
          isRead: link['estLue'] == true,
          createdAt:
              DateTime.tryParse(notif['dateCreation']?.toString() ?? '') ??
                  DateTime.now(),
          targetType: notif['referenceType']?.toString(),
          targetId: notif['referenceId']?.toString(),
        ),
      );
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  Future<void> markRead(String id) async {
    await _api.put(
      '/notification-utilisateur/modifier',
      body: {
        'idNotificationUtilisateur': id,
        'estLue': true,
        'dateLecture': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }

  Future<void> remove(String id) async {
    await _api.delete('/notification-utilisateur/supprimer/$id');
  }

  NotificationCategory _category(String? type) {
    switch ((type ?? '').toUpperCase()) {
      case 'COMMANDE':
      case 'COMMANDES':
        return NotificationCategory.commandes;
      case 'RENDEZ_VOUS':
      case 'RENDEZVOUS':
        return NotificationCategory.rendezVous;
      case 'PAIEMENT':
      case 'PAIEMENTS':
        return NotificationCategory.paiements;
      default:
        return NotificationCategory.informationsGenerales;
    }
  }
}
