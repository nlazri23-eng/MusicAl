import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room.dart';

class RoomRepository {
  final FirebaseFirestore _db;

  RoomRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _rooms => _db.collection('rooms');

  Future<Room?> getRoom(String roomId) async {
    final doc = await _rooms.doc(roomId).get();
    if (!doc.exists) return null;
    return _roomFromJson(doc.data() as Map<String, dynamic>);
  }

  Future<Room?> getRoomByCode(String roomCode) async {
    final snapshot = await _rooms
        .where('roomCode', isEqualTo: roomCode)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return _roomFromJson(snapshot.docs.first.data() as Map<String, dynamic>);
  }

  Future<String> createRoom(Room room) async {
    final ref = _rooms.doc(room.roomId);
    await ref.set(room.toJson());
    return ref.id;
  }

  Future<void> updateRoom(Room room) async {
    await _rooms.doc(room.roomId).update(room.toJson());
  }

  Future<void> deleteRoom(String roomId) async {
    await _rooms.doc(roomId).delete();
  }

  Future<List<Room>> getRoomsByOwner(String ownerId) async {
    final snapshot =
        await _rooms.where('ownerId', isEqualTo: ownerId).get();
    return snapshot.docs
        .map((d) => _roomFromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Stream<Room?> watchRoom(String roomId) {
    return _rooms.doc(roomId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return _roomFromJson(doc.data() as Map<String, dynamic>);
    });
  }

  Room _roomFromJson(Map<String, dynamic> json) {
    final roomType = json['roomType'] as String?;
    if (roomType == 'venue' || json.containsKey('mode')) {
      return VenueRoom.fromJson(json);
    }
    if (roomType == 'event' || json.containsKey('eventTitle')) {
      return EventRoom.fromJson(json);
    }
    return Room.fromJson(json);
  }
}
