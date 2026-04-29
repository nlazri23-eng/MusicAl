import 'dart:convert';

class SpotifyToken {
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;

  const SpotifyToken({
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// True when the token is within 5 minutes of expiry — refresh proactively.
  bool get needsRefresh =>
      DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 5)));

  /// Build from Spotify's token endpoint JSON response.
  factory SpotifyToken.fromApiResponse(
    Map<String, dynamic> json, {
    String? existingRefreshToken,
  }) {
    return SpotifyToken(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String? ?? existingRefreshToken,
      expiresAt: DateTime.now().add(
        Duration(seconds: json['expires_in'] as int),
      ),
    );
  }

  /// Serialise for flutter_secure_storage (single JSON string).
  String toStorageString() => jsonEncode({
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toIso8601String(),
      });

  factory SpotifyToken.fromStorageString(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return SpotifyToken(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String?,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }
}
