class AppConstants {
  AppConstants._();

  static const String appName = 'CrowDJ';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String roomsCollection = 'rooms';
  static const String businessesCollection = 'businesses';
  static const String songsCollection = 'songs';
  static const String loyaltyProgramsCollection = 'loyaltyPrograms';
  static const String loyaltyMembershipsCollection = 'loyaltyMemberships';
  static const String promotionsCollection = 'promotions';
  static const String subscriptionsCollection = 'subscriptions';
  static const String reviewsCollection = 'reviews';
  static const String notificationsCollection = 'notifications';
  static const String analyticsCollection = 'analytics';

  // Room constraints
  static const int roomCodeLength = 6;
  static const int defaultMaxSuggestionsPerUser = 3;

  // Loyalty
  static const int pointsPerVisit = 10;
  static const int pointsPerSongSuggestion = 5;
  static const int pointsPerReview = 15;
}
