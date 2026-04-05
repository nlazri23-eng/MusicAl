import '../models/music_queue.dart';
import '../models/song.dart';
import '../repositories/music_repository.dart';

class MusicService {
  final MusicRepository _musicRepository;

  MusicService({required MusicRepository musicRepository})
      : _musicRepository = musicRepository;

  Future<MusicQueue?> getQueue(String roomId) =>
      _musicRepository.getQueue(roomId);

  Stream<List<QueueEntry>> watchQueue(String roomId) =>
      _musicRepository.watchQueue(roomId);

  Future<void> suggestSong({
    required String roomId,
    required Song song,
    required String suggestedBy,
    bool allowExplicit = false,
  }) async {
    if (song.isExplicit && !allowExplicit) {
      throw Exception('Explicit content is not allowed in this room.');
    }
    final entry = QueueEntry(
      entryId: '${roomId}_${song.songId}_${DateTime.now().millisecondsSinceEpoch}',
      song: song,
      suggestedBy: suggestedBy,
      addedAt: DateTime.now(),
    );
    await _musicRepository.addToQueue(roomId, entry);
  }

  Future<void> vote({
    required String roomId,
    required String entryId,
    required String voterId,
  }) async {
    final queue = await _musicRepository.getQueue(roomId);
    if (queue == null) return;
    final entry = queue.upcoming.firstWhere((e) => e.entryId == entryId);
    entry.voteCount++;
    await _musicRepository.updateEntry(roomId, entry);
  }

  Future<void> approveEntry(String roomId, String entryId) async {
    final queue = await _musicRepository.getQueue(roomId);
    if (queue == null) return;
    final entry = queue.upcoming.firstWhere((e) => e.entryId == entryId);
    entry.approve();
    await _musicRepository.updateEntry(roomId, entry);
  }

  Future<void> rejectEntry(String roomId, String entryId) async {
    final queue = await _musicRepository.getQueue(roomId);
    if (queue == null) return;
    final entry = queue.upcoming.firstWhere((e) => e.entryId == entryId);
    entry.reject();
    await _musicRepository.updateEntry(roomId, entry);
  }

  Future<void> removeFromQueue(String roomId, String entryId) =>
      _musicRepository.removeFromQueue(roomId, entryId);

  Future<List<Song>> searchSongs(String query) =>
      _musicRepository.searchSongs(query);

  Future<void> setVibe(String roomId, String vibe) async {
    // Vibe is stored on the VenueRoom document — delegate to RoomService in practice
  }
}
