import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/notification_model.dart';
import '../models/enums.dart';

class NotificationService {
  final FirebaseFirestore _db;
  final FirebaseMessaging _messaging;

  NotificationService({
    FirebaseFirestore? db,
    FirebaseMessaging? messaging,
  })  : _db = db ?? FirebaseFirestore.instance,
        _messaging = messaging ?? FirebaseMessaging.instance;

  CollectionReference get _notifs => _db.collection('notifications');

  Future<void> initialize() async {
    await _messaging.requestPermission();
  }

  Future<String?> getFcmToken() => _messaging.getToken();

  Future<void> sendNotification(NotificationModel notification) async {
    await _notifs.doc(notification.notifId).set(notification.toJson());
    // Actual push delivery is handled by a Cloud Function triggered on this write
  }

  Future<void> sendAnnouncement({
    required String roomId,
    required String message,
  }) async {
    final notif = NotificationModel(
      notifId: '${roomId}_${DateTime.now().millisecondsSinceEpoch}',
      userId: roomId,
      type: NotifType.announcement,
      message: message,
      sentAt: DateTime.now(),
    );
    await sendNotification(notif);
  }

  Future<List<NotificationModel>> getNotificationsForUser(
      String userId) async {
    final snapshot = await _notifs
        .where('userId', isEqualTo: userId)
        .orderBy('sentAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => NotificationModel.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> markAsRead(String notifId) async {
    await _notifs.doc(notifId).update({'isRead': true});
  }

  Stream<List<NotificationModel>> watchNotifications(String userId) {
    return _notifs
        .where('userId', isEqualTo: userId)
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) =>
                NotificationModel.fromJson(d.data() as Map<String, dynamic>))
            .toList());
  }
}
