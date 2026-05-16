import 'song.dart';

enum QueueEntryStatus { pending, approved, rejected, played }

class QueueEntry {
  final String entryId;
  final Song song;
  int voteCount;
  final List<String> voterIds;
  final String suggestedBy;
  final DateTime addedAt;
  QueueEntryStatus status;

  QueueEntry({
    required this.entryId,
    required this.song,
    this.voteCount = 0,
    this.voterIds = const [],
    required this.suggestedBy,
    required this.addedAt,
    this.status = QueueEntryStatus.pending,
  });

  void approve() => status = QueueEntryStatus.approved;
  void reject() => status = QueueEntryStatus.rejected;

  Map<String, dynamic> toJson() => {
        'entryId': entryId,
        'song': song.toJson(),
        'voteCount': voteCount,
        'voterIds': voterIds,
        'suggestedBy': suggestedBy,
        'addedAt': addedAt.toIso8601String(),
        'status': status.name,
      };

  factory QueueEntry.fromJson(Map<String, dynamic> json) => QueueEntry(
        entryId: json['entryId'] as String,
        song: Song.fromJson(json['song'] as Map<String, dynamic>),
        voteCount: json['voteCount'] as int? ?? 0,
        voterIds: List<String>.from(json['voterIds'] ?? []),
        suggestedBy: json['suggestedBy'] as String,
        addedAt: DateTime.parse(json['addedAt'] as String),
        status: QueueEntryStatus.values.byName(
          json['status'] as String? ?? 'pending',
        ),
      );
}

class MusicQueue {
  final String queueId;
  final String roomId;
  Song? currentSong;
  List<QueueEntry> upcoming;

  MusicQueue({
    required this.queueId,
    required this.roomId,
    this.currentSong,
    this.upcoming = const [],
  });

  Map<String, dynamic> toJson() => {
        'queueId': queueId,
        'roomId': roomId,
        'currentSong': currentSong?.toJson(),
        'upcoming': upcoming.map((e) => e.toJson()).toList(),
      };

  factory MusicQueue.fromJson(Map<String, dynamic> json) => MusicQueue(
        queueId: json['queueId'] as String,
        roomId: json['roomId'] as String,
        currentSong: json['currentSong'] != null
            ? Song.fromJson(json['currentSong'] as Map<String, dynamic>)
            : null,
        upcoming: (json['upcoming'] as List<dynamic>? ?? [])
            .map((e) => QueueEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
