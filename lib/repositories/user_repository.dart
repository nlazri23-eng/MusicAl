import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/enums.dart';
import '../models/user.dart';

class UserRepository {
  final FirebaseFirestore _db;

  UserRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _users => _db.collection('users');

  Future<RegisteredUser?> getUserById(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return _userFromJson(doc.data() as Map<String, dynamic>);
  }

  Future<void> createUser(RegisteredUser user) async {
    await _users.doc(user.userId).set(user.toJson());
  }

  Future<void> updateUser(RegisteredUser user) async {
    await _users.doc(user.userId).update(user.toJson());
  }

  Future<void> deleteUser(String userId) async {
    await _users.doc(userId).delete();
  }

  Future<List<RegisteredUser>> getAllUsers() async {
    final snapshot = await _users.get();
    return snapshot.docs
        .map((d) => _userFromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Stream<RegisteredUser?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return _userFromJson(doc.data() as Map<String, dynamic>);
    });
  }

  RegisteredUser _userFromJson(Map<String, dynamic> json) {
    final role = UserRole.values.byName(
      json['role'] as String? ?? UserRole.registeredUser.name,
    );

    return switch (role) {
      UserRole.platformAdmin => PlatformAdmin.fromJson(json),
      UserRole.businessOwner => BusinessOwner.fromJson(json),
      UserRole.eventOrganizer => EventOrganizer.fromJson(json),
      UserRole.registeredUser || UserRole.guest => RegisteredUser.fromJson(json),
    };
  }
}
