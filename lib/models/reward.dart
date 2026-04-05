class Reward {
  final String rewardId;
  final String programId;
  final String name;
  final String description;
  final int pointsRequired;
  final bool isActive;

  const Reward({
    required this.rewardId,
    required this.programId,
    required this.name,
    required this.description,
    required this.pointsRequired,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'rewardId': rewardId,
        'programId': programId,
        'name': name,
        'description': description,
        'pointsRequired': pointsRequired,
        'isActive': isActive,
      };

  factory Reward.fromJson(Map<String, dynamic> json) => Reward(
        rewardId: json['rewardId'] as String,
        programId: json['programId'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        pointsRequired: json['pointsRequired'] as int,
        isActive: json['isActive'] as bool? ?? true,
      );
}
