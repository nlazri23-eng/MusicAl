enum UserRole { guest, registeredUser, eventOrganizer, businessOwner, platformAdmin }

enum VenueMode { cafe, gym, travel, event }

enum RoomStatus { open, closed, paused }

enum BusinessType { cafe, gym, travel, eventVenue }

enum NotifType { announcement, promotion, pointsEarned, rewardReady, systemAlert }

enum PaymentStatus { pending, completed, failed, refunded }

enum PlanType { free, basic, pro, enterprise }

/// Controls how a VenueRoom's music queue works with Spotify.
/// open     → guests suggest any song; host approves/rejects.
/// playlist → host pins a Spotify playlist; guests vote on those tracks only.
enum SpotifyQueueMode { open, playlist }
