import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';
import '../models/spotify_device.dart';
import '../models/spotify_playback_state.dart';
import 'spotify_auth_service.dart';

/// Controls Spotify playback on the host's active device.
/// All methods require the host to be authenticated AND have Spotify Premium.
class SpotifyPlaybackService {
  SpotifyPlaybackService({required this.authService});

  final SpotifyAuthService authService;

  // ---------------------------------------------------------------------------
  // Playback state
  // ---------------------------------------------------------------------------

  /// Returns current playback state, or null when nothing is playing.
  Future<SpotifyPlaybackState?> getCurrentPlayback() async {
    final response = await http.get(
      Uri.parse(SpotifyConfig.player),
      headers: await _headers,
    );
    if (response.statusCode == 204) return null; // no active playback
    _assertOk(response, 'getCurrentPlayback');
    return SpotifyPlaybackState.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // ---------------------------------------------------------------------------
  // Device management
  // ---------------------------------------------------------------------------

  /// Lists all Spotify Connect devices available to the host's account.
  Future<List<SpotifyDevice>> getDevices() async {
    final response = await http.get(
      Uri.parse(SpotifyConfig.playerDevices),
      headers: await _headers,
    );
    _assertOk(response, 'getDevices');
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['devices'] as List<dynamic>)
        .map((d) => SpotifyDevice.fromJson(d as Map<String, dynamic>))
        .toList();
  }

  /// Transfers playback to [deviceId] and optionally starts playing.
  Future<void> transferPlayback(String deviceId, {bool play = true}) async {
    await http.put(
      Uri.parse(SpotifyConfig.player),
      headers: await _headers,
      body: jsonEncode({'device_ids': [deviceId], 'play': play}),
    );
  }

  // ---------------------------------------------------------------------------
  // Playback control
  // ---------------------------------------------------------------------------

  /// Play a specific track by its Spotify URI (e.g. spotify:track:xxx).
  Future<void> playTrack(String trackUri, {String? deviceId}) async {
    final uri = _withDevice(SpotifyConfig.playerPlay, deviceId);
    await http.put(
      uri,
      headers: await _headers,
      body: jsonEncode({'uris': [trackUri]}),
    );
  }

  /// Play a playlist/album context, optionally starting at [offsetUri].
  Future<void> playContext(
    String contextUri, {
    String? offsetUri,
    String? deviceId,
  }) async {
    final uri = _withDevice(SpotifyConfig.playerPlay, deviceId);
    final body = <String, dynamic>{'context_uri': contextUri};
    if (offsetUri != null) body['offset'] = {'uri': offsetUri};
    await http.put(uri, headers: await _headers, body: jsonEncode(body));
  }

  Future<void> pause() async {
    await http.put(Uri.parse(SpotifyConfig.playerPause), headers: await _headers);
  }

  Future<void> resume({String? deviceId}) async {
    final uri = _withDevice(SpotifyConfig.playerPlay, deviceId);
    await http.put(uri, headers: await _headers);
  }

  Future<void> skipToNext() async {
    await http.post(Uri.parse(SpotifyConfig.playerNext), headers: await _headers);
  }

  Future<void> skipToPrevious() async {
    await http.post(Uri.parse(SpotifyConfig.playerPrevious), headers: await _headers);
  }

  /// Adds a track to the end of Spotify's native play queue.
  Future<void> addToQueue(String trackUri, {String? deviceId}) async {
    final uri = Uri.parse(SpotifyConfig.playerQueue).replace(
      queryParameters: {
        'uri': trackUri,
        if (deviceId != null) 'device_id': deviceId,
      },
    );
    await http.post(uri, headers: await _headers);
  }

  /// Seeks to [positionMs] in the currently playing track.
  Future<void> seek(int positionMs) async {
    final uri = Uri.parse(SpotifyConfig.playerSeek).replace(
      queryParameters: {'position_ms': '$positionMs'},
    );
    await http.put(uri, headers: await _headers);
  }

  /// Sets volume (0–100) on the active device.
  Future<void> setVolume(int percent) async {
    final uri = Uri.parse(SpotifyConfig.playerVolume).replace(
      queryParameters: {'volume_percent': '$percent'},
    );
    await http.put(uri, headers: await _headers);
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<Map<String, String>> get _headers async {
    final token = await authService.getToken(SpotifyUserRole.host);
    if (token == null) throw Exception('Host not authenticated with Spotify');
    return {
      'Authorization': 'Bearer ${token.accessToken}',
      'Content-Type': 'application/json',
    };
  }

  Uri _withDevice(String url, String? deviceId) {
    if (deviceId == null) return Uri.parse(url);
    return Uri.parse(url).replace(queryParameters: {'device_id': deviceId});
  }

  void _assertOk(http.Response response, String operation) {
    if (response.statusCode != 200) {
      throw Exception(
        'Spotify $operation failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}
