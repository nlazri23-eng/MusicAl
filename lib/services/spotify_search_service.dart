import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';
import '../models/spotify_track.dart';
import 'spotify_auth_service.dart';

class SpotifySearchService {
  SpotifySearchService({required this.authService});

  final SpotifyAuthService authService;

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Search Spotify for tracks matching [query].
  /// Uses the caller's own token — pass [role] to pick host or guest token.
  Future<List<SpotifyTrack>> searchTracks(
    String query, {
    SpotifyUserRole role = SpotifyUserRole.guest,
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return [];

    final headers = await _authHeaders(role);
    final uri = Uri.parse(SpotifyConfig.search).replace(queryParameters: {
      'q': query,
      'type': 'track',
      'limit': '$limit',
      'market': 'from_token',
    });

    final response = await http.get(uri, headers: headers);
    _assertOk(response, 'search');

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (body['tracks']?['items'] as List<dynamic>?) ?? [];

    return items
        .map((t) => SpotifyTrack.fromJson(t as Map<String, dynamic>))
        .where((t) => t.isPlayable)
        .toList();
  }

  /// Fetch a single track by its Spotify ID.
  Future<SpotifyTrack?> getTrack(
    String trackId, {
    SpotifyUserRole role = SpotifyUserRole.guest,
  }) async {
    final headers = await _authHeaders(role);
    final response = await http.get(
      Uri.parse(SpotifyConfig.track(trackId)),
      headers: headers,
    );

    if (response.statusCode == 404) return null;
    _assertOk(response, 'getTrack');

    return SpotifyTrack.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<Map<String, String>> _authHeaders(SpotifyUserRole role) async {
    final token = await authService.getToken(role);
    if (token == null) throw Exception('Not authenticated with Spotify');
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
