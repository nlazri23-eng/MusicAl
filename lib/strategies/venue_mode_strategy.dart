abstract class MusicConfig {
  final String defaultVibe;
  final bool allowExplicit;
  final int maxSuggestionsPerUser;
  final bool autoApprove;

  const MusicConfig({
    required this.defaultVibe,
    required this.allowExplicit,
    required this.maxSuggestionsPerUser,
    required this.autoApprove,
  });
}

abstract class VenueModeStrategy {
  /// Returns the content shown to guests (menu items, trainers, stops, etc.)
  Map<String, dynamic> getDisplayContent();

  /// Returns the types of promotions available for this mode
  List<String> getPromotionTypes();

  /// Returns default music configuration for this mode
  MusicConfig getMusicDefaults();

  /// Returns mode-specific analytics keys/metrics
  List<String> getModeSpecificAnalytics();
}
