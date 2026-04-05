import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/loyalty_program.dart';

class LoyaltyRepository {
  final FirebaseFirestore _db;

  LoyaltyRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _programs => _db.collection('loyaltyPrograms');
  CollectionReference get _memberships => _db.collection('loyaltyMemberships');

  Future<LoyaltyProgram?> getProgram(String programId) async {
    final doc = await _programs.doc(programId).get();
    if (!doc.exists) return null;
    return LoyaltyProgram.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<void> createProgram(LoyaltyProgram program) async {
    await _programs.doc(program.programId).set(program.toJson());
  }

  Future<void> updateProgram(LoyaltyProgram program) async {
    await _programs.doc(program.programId).update(program.toJson());
  }

  Future<LoyaltyMembership?> getMembership(String memberId) async {
    final doc = await _memberships.doc(memberId).get();
    if (!doc.exists) return null;
    return LoyaltyMembership.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<LoyaltyMembership?> getMembershipByUser(
      String userId, String programId) async {
    final snapshot = await _memberships
        .where('userId', isEqualTo: userId)
        .where('programId', isEqualTo: programId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return LoyaltyMembership.fromJson(
        snapshot.docs.first.data() as Map<String, dynamic>);
  }

  Future<void> createMembership(LoyaltyMembership membership) async {
    await _memberships.doc(membership.memberId).set(membership.toJson());
  }

  Future<void> updateMembership(LoyaltyMembership membership) async {
    await _memberships.doc(membership.memberId).update(membership.toJson());
  }

  Stream<LoyaltyMembership?> watchMembership(String memberId) {
    return _memberships.doc(memberId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return LoyaltyMembership.fromJson(doc.data() as Map<String, dynamic>);
    });
  }
}
