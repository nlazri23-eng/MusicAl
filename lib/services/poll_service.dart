import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/poll.dart';

class PollService {
  final FirebaseFirestore _db;

  PollService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference _pollsFor(String roomId) =>
      _db.collection('rooms').doc(roomId).collection('polls');

  Future<void> createPoll(String roomId, Poll poll) async {
    await _pollsFor(roomId).doc(poll.pollId).set(poll.toJson());
  }

  Future<Poll?> getPoll(String roomId, String pollId) async {
    final doc = await _pollsFor(roomId).doc(pollId).get();
    if (!doc.exists) return null;
    return Poll.fromJson(doc.data() as Map<String, dynamic>);
  }

  Future<void> vote({
    required String roomId,
    required String pollId,
    required String optionId,
  }) async {
    await _pollsFor(roomId).doc(pollId).update({
      'results.$optionId': FieldValue.increment(1),
    });
  }

  Future<void> closePoll(String roomId, String pollId) async {
    await _pollsFor(roomId).doc(pollId).update({'isOpen': false});
  }

  Stream<Poll?> watchPoll(String roomId, String pollId) {
    return _pollsFor(roomId).doc(pollId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Poll.fromJson(doc.data() as Map<String, dynamic>);
    });
  }

  Future<List<Poll>> getPollsForRoom(String roomId) async {
    final snapshot = await _pollsFor(roomId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => Poll.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }
}
