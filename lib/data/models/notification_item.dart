import 'package:equatable/equatable.dart';

enum NotificationType {
  appointmentReminder,
  parentMessage,
  staffAnnouncement,
  paymentReminder,
  systemAlert,
}

extension NotificationTypeX on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.appointmentReminder:
        return 'Appointment Reminder';
      case NotificationType.parentMessage:
        return 'Parent Message';
      case NotificationType.staffAnnouncement:
        return 'Staff Announcement';
      case NotificationType.paymentReminder:
        return 'Payment Reminder';
      case NotificationType.systemAlert:
        return 'System Alert';
    }
  }
}

class NotificationItem extends Equatable {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? branchId;
  final String? targetRole;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.branchId,
    this.targetRole,
  });

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      branchId: branchId,
      targetRole: targetRole,
    );
  }

  @override
  List<Object?> get props => [id, title, type, isRead, createdAt];
}

class ActivityLogItem extends Equatable {
  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String module;
  final String branchName;
  final DateTime timestamp;

  const ActivityLogItem({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.module,
    required this.branchName,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, actorName, action, timestamp];
}
