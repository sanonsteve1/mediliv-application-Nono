enum NotificationCategory {
  commandes,
  rendezVous,
  paiements,
  informationsGenerales,
}

extension NotificationCategoryX on NotificationCategory {
  String get labelFr {
    switch (this) {
      case NotificationCategory.commandes:
        return 'Commandes';
      case NotificationCategory.rendezVous:
        return 'Rendez-vous';
      case NotificationCategory.paiements:
        return 'Paiements';
      case NotificationCategory.informationsGenerales:
        return 'Informations générales';
    }
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.category,
    required this.isRead,
    required this.createdAt,
    this.targetType,
    this.targetId,
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationCategory category;
  final bool isRead;
  final DateTime createdAt;
  final String? targetType;
  final String? targetId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      title: title,
      message: message,
      category: category,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      targetType: targetType,
      targetId: targetId,
    );
  }
}
