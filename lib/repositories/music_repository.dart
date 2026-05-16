import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/music_queue.dart';
import '../models/song.dart';

class MusicRepository {
  final FirebaseFirestore _db;

  MusicRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference _queueFor(String roomId) =>
      _db.collection('rooms').doc(roomId).collection('queue');

  Future<MusicQueue?> getQueue(String roomId) async {
    final snapshot = await _queueFor(roomId).orderBy('addedAt').get();
    final entries = snapshot.docs
        .map((d) => QueueEntry.fromJson(d.data() as Map<String, dynamic>))
        .toList();
    return MusicQueue(
      queueId: roomId,
      roomId: roomId,
      upcoming: entries,
    );
  }

  Future<void> addToQueue(String roomId, QueueEntry entry) async {
    await _queueFor(roomId).doc(entry.entryId).set(entry.toJson());
  }

  Future<void> removeFromQueue(String roomId, String entryId) async {
    await _queueFor(roomId).doc(entryId).delete();
  }

  Future<void> updateEntry(String roomId, QueueEntry entry) async {
    await _queueFor(roomId).doc(entry.entryId).update(entry.toJson());
  }

  Future<bool> incrementVote(String roomId, String entryId, String voterId) async {
    final entryRef = _queueFor(roomId).doc(entryId);

    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(entryRef);
      if (!snapshot.exists) return false;

      final data = snapshot.data() as Map<String, dynamic>;
      final voterIds = List<String>.from(data['voterIds'] ?? []);
      if (voterIds.contains(voterId)) return false;

      transaction.update(entryRef, {
        'voteCount': FieldValue.increment(1),
        'voterIds': FieldValue.arrayUnion([voterId]),
      });
      return true;
    });
  }

  Stream<List<QueueEntry>> watchQueue(String roomId) {
    return _queueFor(roomId)
        .orderBy('voteCount', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => QueueEntry.fromJson(d.data() as Map<String, dynamic>))
            .toList());
  }

  Future<Song?> getSong(String songId) async {
    final doc = await _db.collection('songs').doc(songId).get();
    if (!doc.exists) return null;
    return Song.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<List<Song>> searchSongs(String query) async {
    // Basic prefix search — replace with Algolia/Typesense in production
    final snapshot = await _db
        .collection('songs')
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThan: '${query}z')
        .limit(20)
        .get();
    return snapshot.docs
        .map((d) => Song.fromJson(d.data()))
        .toList();
  }
}
