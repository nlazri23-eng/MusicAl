import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';
import '../models/spotify_playlist.dart';
import '../models/spotify_track.dart';
import 'spotify_auth_service.dart';

/// Fetches the host's Spotify playlists and their tracks.
class SpotifyPlaylistService {
  SpotifyPlaylistService({required this.authService});

  final SpotifyAuthService authService;

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns all playlists owned by or followed by the authenticated host.
  /// Handles Spotify's pagination automatically (max [limit] per page).
  Future<List<SpotifyPlaylist>> getMyPlaylists({int limit = 50}) async {
    final playlists = <SpotifyPlaylist>[];
    String? nextUrl = Uri.parse(SpotifyConfig.myPlaylists)
        .replace(queryParameters: {'limit': '$limit'})
        .toString();

    while (nextUrl != null) {
      final response = await http.get(
        Uri.parse(nextUrl),
        headers: await _headers,
      );
      _assertOk(response, 'getMyPlaylists');

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final items = body['items'] as List<dynamic>;
      playlists.addAll(
        items.map((p) => SpotifyPlaylist.fromJson(p as Map<String, dynamic>)),
      );

      nextUrl = body['next'] as String?;
    }

    return playlists;
  }

  /// Returns all tracks in a playlist.
  /// Uses the `fields` param to request only what the app needs — keeps
  /// payload small on large playlists.
  Future<List<SpotifyTrack>> getPlaylistTracks(
    String playlistId, {
    int limit = 50,
  }) async {
    final tracks = <SpotifyTrack>[];
    String? nextUrl = Uri.parse(SpotifyConfig.playlistTracks(playlistId))
        .replace(queryParameters: {
          'limit': '$limit',
          'fields':
              'next,items(track(id,name,uri,artists,album,duration_ms,explicit,is_playable))',
        })
        .toString();

    while (nextUrl != null) {
      final response = await http.get(
        Uri.parse(nextUrl),
        headers: await _headers,
      );
      _assertOk(response, 'getPlaylistTracks');

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final items = body['items'] as List<dynamic>;

      for (final item in items) {
        final trackJson =
            (item as Map<String, dynamic>)['track'] as Map<String, dynamic>?;
        if (trackJson == null) continue;
        final track = SpotifyTrack.fromJson(trackJson);
        if (track.isPlayable) tracks.add(track);
      }

      nextUrl = body['next'] as String?;
    }

    return tracks;
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<Map<String, String>> get _headers async {
    final token = await authService.getToken(SpotifyUserRole.host);
    if (token == null) throw Exception('Host not authenticated with Spotify');
    return {'Authorization': 'Bearer ${token.accessToken}'};
  }

  void _assertOk(http.Response response, String operation) {
    if (response.statusCode != 200) {
      throw Exception(
        'Spotify $operation failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}
