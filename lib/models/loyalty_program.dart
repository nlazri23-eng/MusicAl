import 'reward.dart';

class PointRule {
  final String action;
  final int points;

  const PointRule({required this.action, required this.points});

  Map<String, dynamic> toJson() => {'action': action, 'points': points};

  factory PointRule.fromJson(Map<String, dynamic> json) => PointRule(
        action: json['action'] as String,
        points: json['points'] as int,
      );
}

class RewardLevel {
  final String levelName;
  final int minPoints;
  final List<String> perks;

  const RewardLevel({
    required this.levelName,
    required this.minPoints,
    this.perks = const [],
  });

  Map<String, dynamic> toJson() => {
        'levelName': levelName,
        'minPoints': minPoints,
        'perks': perks,
      };

  factory RewardLevel.fromJson(Map<String, dynamic> json) => RewardLevel(
        levelName: json['levelName'] as String,
        minPoints: json['minPoints'] as int,
        perks: List<String>.from(json['perks'] ?? []),
      );
}

class LoyaltyProgram {
  final String programId;
  final String businessId;
  final String name;
  final List<PointRule> pointRules;
  final List<RewardLevel> rewardLevels;
  final List<Reward> rewards;

  const LoyaltyProgram({
    required this.programId,
    required this.businessId,
    required this.name,
    this.pointRules = const [],
    this.rewardLevels = const [],
    this.rewards = const [],
  });

  Map<String, dynamic> toJson() => {
        'programId': programId,
        'businessId': businessId,
        'name': name,
        'pointRules': pointRules.map((r) => r.toJson()).toList(),
        'rewardLevels': rewardLevels.map((l) => l.toJson()).toList(),
        'rewards': rewards.map((r) => r.toJson()).toList(),
      };

  factory LoyaltyProgram.fromJson(Map<String, dynamic> json) => LoyaltyProgram(
        programId: json['programId'] as String,
        businessId: json['businessId'] as String,
        name: json['name'] as String,
        pointRules: (json['pointRules'] as List<dynamic>? ?? [])
            .map((e) => PointRule.fromJson(e as Map<String, dynamic>))
            .toList(),
        rewardLevels: (json['rewardLevels'] as List<dynamic>? ?? [])
            .map((e) => RewardLevel.fromJson(e as Map<String, dynamic>))
            .toList(),
        rewards: (json['rewards'] as List<dynamic>? ?? [])
            .map((e) => Reward.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PointHistoryEntry {
  final String action;
  final int points;
  final DateTime timestamp;

  const PointHistoryEntry({
    required this.action,
    required this.points,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'action': action,
        'points': points,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PointHistoryEntry.fromJson(Map<String, dynamic> json) =>
      PointHistoryEntry(
        action: json['action'] as String,
        points: json['points'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class LoyaltyMembership {
  final String memberId;
  final String userId;
  final String programId;
  int totalPoints;
  final List<PointHistoryEntry> history;

  LoyaltyMembership({
    required this.memberId,
    required this.userId,
    required this.programId,
    this.totalPoints = 0,
    this.history = const [],
  });

  Map<String, dynamic> toJson() => {
        'memberId': memberId,
        'userId': userId,
        'programId': programId,
        'totalPoints': totalPoints,
        'history': history.map((h) => h.toJson()).toList(),
      };

  factory LoyaltyMembership.fromJson(Map<String, dynamic> json) =>
      LoyaltyMembership(
        memberId: json['memberId'] as String,
        userId: json['userId'] as String,
        programId: json['programId'] as String,
        totalPoints: json['totalPoints'] as int? ?? 0,
        history: (json['history'] as List<dynamic>? ?? [])
            .map((e) => PointHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
