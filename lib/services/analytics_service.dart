import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsService {
  final FirebaseFirestore _db;

  AnalyticsService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getRoomAnalytics(String roomId) async {
    final doc = await _db.collection('analytics').doc(roomId).get();
    return doc.data() ?? {};
  }

  Future<int> getVisitorCount(String roomId) async {
    final data = await getRoomAnalytics(roomId);
    return data['visitorCount'] as int? ?? 0;
  }

  Future<Map<String, int>> getPeakHours(String roomId) async {
    final data = await getRoomAnalytics(roomId);
    return Map<String, int>.from(data['peakHours'] ?? {});
  }

  Future<List<Map<String, dynamic>>> getMusicPreferences(String roomId) async {
    final snapshot = await _db
        .collection('analytics')
        .doc(roomId)
        .collection('topSongs')
        .orderBy('voteCount', descending: true)
        .limit(10)
        .get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  Future<Map<String, dynamic>> getEngagementMetrics(String businessId) async {
    final doc =
        await _db.collection('businessAnalytics').doc(businessId).get();
    return doc.data() ?? {};
  }

  Future<Map<String, dynamic>> getModeSpecificAnalytics(
      String businessId, String mode) async {
    final doc = await _db
        .collection('businessAnalytics')
        .doc(businessId)
        .collection('modes')
        .doc(mode)
        .get();
    return doc.data() ?? {};
  }

  Future<void> recordVisit(String roomId) async {
    await _db.collection('analytics').doc(roomId).set(
      {'visitorCount': FieldValue.increment(1)},
      SetOptions(merge: true),
    );
  }
}
