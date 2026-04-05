import 'venue_mode_strategy.dart';

class ScheduleItem {
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final String? location;

  const ScheduleItem({
    required this.title,
    required this.startTime,
    required this.endTime,
    this.location,
  });
}

class EventMusicConfig extends MusicConfig {
  const EventMusicConfig()
      : super(
          defaultVibe: 'party',
          allowExplicit: false,
          maxSuggestionsPerUser: 1,
          autoApprove: false,
        );
}

class EventMode implements VenueModeStrategy {
  final List<ScheduleItem> schedule;
  final List<String> announcements;

  const EventMode({
    this.schedule = const [],
    this.announcements = const [],
  });

  @override
  Map<String, dynamic> getDisplayContent() => {
        'schedule': schedule,
        'announcements': announcements,
      };

  @override
  List<String> getPromotionTypes() => [
        'early_bird',
        'vip_upgrade',
        'group_ticket',
        'merchandise',
      ];

  @override
  MusicConfig getMusicDefaults() => const EventMusicConfig();

  @override
  List<String> getModeSpecificAnalytics() => [
        'attendance',
        'peak_checkin_time',
        'poll_participation',
        'song_requests_per_hour',
        'revenue_per_ticket',
      ];
}
