import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';
import '../models/spotify_token.dart';

enum SpotifyUserRole { host, guest }

class SpotifyAuthService {
  SpotifyAuthService();

  static const _storage = FlutterSecureStorage();
  static const _hostKey = 'spotify_token_host';
  static const _guestKey = 'spotify_token_guest';

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Opens the Spotify login page and stores the resulting token.
  /// Call with [SpotifyUserRole.host] on the host's device,
  /// [SpotifyUserRole.guest] on each guest's device.
  Future<SpotifyToken> authenticate(SpotifyUserRole role) async {
    final verifier = _generateVerifier();
    final challenge = _generateChallenge(verifier);
    final scopes = role == SpotifyUserRole.host
        ? SpotifyConfig.hostScopes
        : SpotifyConfig.guestScopes;

    final authUri = Uri.https('accounts.spotify.com', '/authorize', {
      'client_id': SpotifyConfig.clientId,
      'response_type': 'code',
      'redirect_uri': SpotifyConfig.redirectUri,
      'scope': scopes.join(' '),
      'code_challenge_method': 'S256',
      'code_challenge': challenge,
    });

    final result = await FlutterWebAuth2.authenticate(
      url: authUri.toString(),
      callbackUrlScheme: SpotifyConfig.redirectScheme,
    );

    final code = Uri.parse(result).queryParameters['code'];
    if (code == null) throw Exception('Spotify auth failed: no code in redirect');

    final token = await _exchangeCode(code, verifier);
    await _save(token, role);
    return token;
  }

  /// Returns a valid token, refreshing it first if close to expiry.
  /// Returns null if the user has never authenticated for this role.
  Future<SpotifyToken?> getToken(SpotifyUserRole role) async {
    final raw = await _storage.read(key: _keyFor(role));
    if (raw == null) return null;

    final token = SpotifyToken.fromStorageString(raw);
    if (token.needsRefresh) return _refresh(token, role);
    return token;
  }

  Future<bool> isAuthenticated(SpotifyUserRole role) async =>
      await getToken(role) != null;

  Future<void> logout(SpotifyUserRole role) async =>
      _storage.delete(key: _keyFor(role));

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  String _keyFor(SpotifyUserRole role) =>
      role == SpotifyUserRole.host ? _hostKey : _guestKey;

  /// Generates a random 64-byte base64url string with no padding.
  String _generateVerifier() {
    final random = Random.secure();
    final bytes = List<int>.generate(64, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// SHA-256 of the verifier, base64url-encoded with no padding.
  String _generateChallenge(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier));
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  Future<SpotifyToken> _exchangeCode(String code, String verifier) async {
    final response = await http.post(
      Uri.parse(SpotifyConfig.tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': SpotifyConfig.clientId,
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': SpotifyConfig.redirectUri,
        'code_verifier': verifier,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Token exchange failed (${response.statusCode}): ${response.body}');
    }

    return SpotifyToken.fromApiResponse(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<SpotifyToken> _refresh(SpotifyToken token, SpotifyUserRole role) async {
    if (token.refreshToken == null) {
      throw Exception('No refresh token — user must re-authenticate');
    }

    final response = await http.post(
      Uri.parse(SpotifyConfig.tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': SpotifyConfig.clientId,
        'grant_type': 'refresh_token',
        'refresh_token': token.refreshToken!,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Token refresh failed (${response.statusCode}): ${response.body}');
    }

    final refreshed = SpotifyToken.fromApiResponse(
      jsonDecode(response.body) as Map<String, dynamic>,
      existingRefreshToken: token.refreshToken,
    );
    await _save(refreshed, role);
    return refreshed;
  }

  Future<void> _save(SpotifyToken token, SpotifyUserRole role) async {
    await _storage.write(key: _keyFor(role), value: token.toStorageString());
  }
}
