import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subscription.dart';

class PaymentRepository {
  final FirebaseFirestore _db;

  PaymentRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _subscriptions => _db.collection('subscriptions');
  CollectionReference get _invoices => _db.collection('invoices');

  Future<Subscription?> getSubscription(String subscriptionId) async {
    final doc = await _subscriptions.doc(subscriptionId).get();
    if (!doc.exists) return null;
    return Subscription.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<Subscription?> getActiveSubscription(String businessId) async {
    final snapshot = await _subscriptions
        .where('businessId', isEqualTo: businessId)
        .where('status', isEqualTo: 'completed')
        .orderBy('endDate', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Subscription.fromJson(
        snapshot.docs.first.data() as Map<String, dynamic>);
  }

  Future<void> createSubscription(Subscription subscription) async {
    await _subscriptions
        .doc(subscription.subscriptionId)
        .set(subscription.toJson());
  }

  Future<void> updateSubscription(Subscription subscription) async {
    await _subscriptions
        .doc(subscription.subscriptionId)
        .update(subscription.toJson());
  }

  Future<List<Map<String, dynamic>>> getInvoices(String businessId) async {
    final snapshot = await _invoices
        .where('businessId', isEqualTo: businessId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => d.data() as Map<String, dynamic>)
        .toList();
  }
}
