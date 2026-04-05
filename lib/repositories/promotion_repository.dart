import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/promotion.dart';

class PromotionRepository {
  final FirebaseFirestore _db;

  PromotionRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _promotions => _db.collection('promotions');

  Future<Promotion?> getPromotion(String promoId) async {
    final doc = await _promotions.doc(promoId).get();
    if (!doc.exists) return null;
    return Promotion.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<void> createPromotion(Promotion promotion) async {
    await _promotions.doc(promotion.promoId).set(promotion.toJson());
  }

  Future<void> updatePromotion(Promotion promotion) async {
    await _promotions.doc(promotion.promoId).update(promotion.toJson());
  }

  Future<void> deletePromotion(String promoId) async {
    await _promotions.doc(promoId).delete();
  }

  Future<List<Promotion>> getPromotionsByBusiness(String businessId) async {
    final snapshot = await _promotions
        .where('businessId', isEqualTo: businessId)
        .orderBy('startDate', descending: true)
        .get();
    return snapshot.docs
        .map((d) => Promotion.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> incrementClickCount(String promoId) async {
    await _promotions
        .doc(promoId)
        .update({'clickCount': FieldValue.increment(1)});
  }
}
