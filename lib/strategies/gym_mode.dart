import 'venue_mode_strategy.dart';

class MembershipPlan {
  final String name;
  final double pricePerMonth;
  final List<String> perks;

  const MembershipPlan({
    required this.name,
    required this.pricePerMonth,
    required this.perks,
  });
}

class Trainer {
  final String name;
  final List<String> specialties;
  final String? photoUrl;

  const Trainer({
    required this.name,
    required this.specialties,
    this.photoUrl,
  });
}

class GymMusicConfig extends MusicConfig {
  const GymMusicConfig()
      : super(
          defaultVibe: 'energetic',
          allowExplicit: false,
          maxSuggestionsPerUser: 2,
          autoApprove: false,
        );
}

class GymMode implements VenueModeStrategy {
  final List<MembershipPlan> membershipPlans;
  final List<Trainer> trainers;

  const GymMode({
    this.membershipPlans = const [],
    this.trainers = const [],
  });

  @override
  Map<String, dynamic> getDisplayContent() => {
        'membershipPlans': membershipPlans,
        'trainers': trainers,
      };

  @override
  List<String> getPromotionTypes() => [
        'membership_discount',
        'personal_training_offer',
        'referral_bonus',
        'seasonal_membership',
      ];

  @override
  MusicConfig getMusicDefaults() => const GymMusicConfig();

  @override
  List<String> getModeSpecificAnalytics() => [
        'peak_workout_hours',
        'class_attendance',
        'trainer_bookings',
        'membership_retention',
      ];
}
