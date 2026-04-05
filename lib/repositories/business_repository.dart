import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/business.dart';

class BusinessRepository {
  final FirebaseFirestore _db;

  BusinessRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _businesses => _db.collection('businesses');

  Future<Business?> getBusiness(String businessId) async {
    final doc = await _businesses.doc(businessId).get();
    if (!doc.exists) return null;
    return Business.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<String> createBusiness(Business business) async {
    final ref = _businesses.doc(business.businessId);
    await ref.set(business.toJson());
    return ref.id;
  }

  Future<void> updateBusiness(Business business) async {
    await _businesses.doc(business.businessId).update(business.toJson());
  }

  Future<void> deleteBusiness(String businessId) async {
    await _businesses.doc(businessId).delete();
  }

  Future<List<Business>> getAllBusinesses() async {
    final snapshot = await _businesses.get();
    return snapshot.docs
        .map((d) => Business.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<List<Business>> getBusinessesByOwner(String ownerId) async {
    final snapshot =
        await _businesses.where('ownerId', isEqualTo: ownerId).get();
    return snapshot.docs
        .map((d) => Business.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }
}
