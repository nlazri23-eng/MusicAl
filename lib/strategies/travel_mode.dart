import 'venue_mode_strategy.dart';

class Stop {
  final String name;
  final String location;
  final String? description;
  final Duration estimatedDuration;

  const Stop({
    required this.name,
    required this.location,
    this.description,
    required this.estimatedDuration,
  });
}

class TripInfo {
  final String destination;
  final DateTime departureTime;
  final DateTime? arrivalTime;
  final String? vehicleInfo;

  const TripInfo({
    required this.destination,
    required this.departureTime,
    this.arrivalTime,
    this.vehicleInfo,
  });
}

class TravelMusicConfig extends MusicConfig {
  const TravelMusicConfig()
      : super(
          defaultVibe: 'road_trip',
          allowExplicit: false,
          maxSuggestionsPerUser: 5,
          autoApprove: true,
        );
}

class TravelMode implements VenueModeStrategy {
  final List<Stop> stops;
  final TripInfo? tripInfo;

  const TravelMode({
    this.stops = const [],
    this.tripInfo,
  });

  @override
  Map<String, dynamic> getDisplayContent() => {
        'stops': stops,
        'tripInfo': tripInfo,
      };

  @override
  List<String> getPromotionTypes() => [
        'destination_deal',
        'stop_discount',
        'group_offer',
      ];

  @override
  MusicConfig getMusicDefaults() => const TravelMusicConfig();

  @override
  List<String> getModeSpecificAnalytics() => [
        'passenger_engagement',
        'stop_popularity',
        'song_requests_per_leg',
        'trip_rating',
      ];
}
