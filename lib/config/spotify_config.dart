import 'package:flutter_dotenv/flutter_dotenv.dart';

class SpotifyConfig {
  SpotifyConfig._();

  /// Loaded from .env at startup. Set SPOTIFY_CLIENT_ID in your .env file.
  /// No Client Secret is needed — we use PKCE (safe for mobile).
  static String get clientId => dotenv.env['SPOTIFY_CLIENT_ID'] ?? '';
  static bool get isConfigured => clientId.isNotEmpty;

  /// Must match exactly what you register in the Spotify Developer Dashboard.
  static const redirectUri = 'crowdj://spotify-callback';

  /// Scheme portion only — used by flutter_web_auth_2 to intercept the redirect.
  static const redirectScheme = 'crowdj';

  static const _base = 'https://api.spotify.com/v1';
  static const authUrl = 'https://accounts.spotify.com/authorize';
  static const tokenUrl = 'https://accounts.spotify.com/api/token';

  // --- Endpoint helpers ---
  static String get search => '$_base/search';
  static String track(String id) => '$_base/tracks/$id';
  static String get myPlaylists => '$_base/me/playlists';
  static String playlistTracks(String id) => '$_base/playlists/$id/tracks';
  static String get player => '$_base/me/player';
  static String get playerPlay => '$_base/me/player/play';
  static String get playerPause => '$_base/me/player/pause';
  static String get playerNext => '$_base/me/player/next';
  static String get playerPrevious => '$_base/me/player/previous';
  static String get playerQueue => '$_base/me/player/queue';
  static String get playerSeek => '$_base/me/player/seek';
  static String get playerVolume => '$_base/me/player/volume';
  static String get playerDevices => '$_base/me/player/devices';
  static String get currentlyPlaying => '$_base/me/player/currently-playing';

  // --- OAuth scopes ---

  /// Scopes requested when the venue host connects their Spotify account.
  static const hostScopes = [
    'user-read-playback-state',
    'user-modify-playback-state',
    'user-read-currently-playing',
    'playlist-read-private',
    'playlist-read-collaborative',
  ];

  /// Scopes requested when a guest logs in — search only, no playback.
  static const guestScopes = [
    'user-read-private',
    'user-read-email',
  ];
}
