import 'enums.dart';

class NotificationModel {
  final String notifId;
  final String userId;
  final NotifType type;
  final String message;
  bool isRead;
  final DateTime sentAt;

  NotificationModel({
    required this.notifId,
    required this.userId,
    required this.type,
    required this.message,
    this.isRead = false,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'notifId': notifId,
        'userId': userId,
        'type': type.name,
        'message': message,
        'isRead': isRead,
        'sentAt': sentAt.toIso8601String(),
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        notifId: json['notifId'] as String,
        userId: json['userId'] as String,
        type: NotifType.values.byName(json['type'] as String),
        message: json['message'] as String,
        isRead: json['isRead'] as bool? ?? false,
        sentAt: DateTime.parse(json['sentAt'] as String),
      );
}
