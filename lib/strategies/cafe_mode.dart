import 'venue_mode_strategy.dart';

class MenuItem {
  final String name;
  final String description;
  final double price;

  const MenuItem({
    required this.name,
    required this.description,
    required this.price,
  });
}

class DailyOffer {
  final String name;
  final double discountPercent;

  const DailyOffer({required this.name, required this.discountPercent});
}

class HappyHour {
  final String startTime;
  final String endTime;
  final String description;

  const HappyHour({
    required this.startTime,
    required this.endTime,
    required this.description,
  });
}

class CafeMusicConfig extends MusicConfig {
  const CafeMusicConfig()
      : super(
          defaultVibe: 'chill',
          allowExplicit: false,
          maxSuggestionsPerUser: 3,
          autoApprove: true,
        );
}

class CafeMode implements VenueModeStrategy {
  final List<MenuItem> menuItems;
  final List<DailyOffer> dailyOffers;
  final List<HappyHour> happyHours;

  const CafeMode({
    this.menuItems = const [],
    this.dailyOffers = const [],
    this.happyHours = const [],
  });

  @override
  Map<String, dynamic> getDisplayContent() => {
        'menuItems': menuItems,
        'dailyOffers': dailyOffers,
        'happyHours': happyHours,
      };

  @override
  List<String> getPromotionTypes() => [
        'happy_hour',
        'daily_special',
        'loyalty_stamp',
        'seasonal_offer',
      ];

  @override
  MusicConfig getMusicDefaults() => const CafeMusicConfig();

  @override
  List<String> getModeSpecificAnalytics() => [
        'most_ordered_items',
        'peak_seating_hours',
        'happy_hour_footfall',
        'menu_click_rate',
      ];
}
