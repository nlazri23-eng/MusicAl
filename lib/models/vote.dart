class Vote {
  final String voteId;
  final String voterId;
  final String queueEntryId;
  final DateTime timestamp;

  const Vote({
    required this.voteId,
    required this.voterId,
    required this.queueEntryId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'voteId': voteId,
        'voterId': voterId,
        'queueEntryId': queueEntryId,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Vote.fromJson(Map<String, dynamic> json) => Vote(
        voteId: json['voteId'] as String,
        voterId: json['voterId'] as String,
        queueEntryId: json['queueEntryId'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
