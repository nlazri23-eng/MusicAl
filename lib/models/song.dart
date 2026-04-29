class Song {
  final String songId;

  /// Spotify URI (spotify:track:xxx) — used by the Playback API.
  /// Null only for songs not sourced from Spotify.
  final String? spotifyUri;

  final String title;
  final String artist;
  final String? album;
  final String? coverUrl;
  final int? durationSeconds;
  final bool isExplicit;

  const Song({
    required this.songId,
    this.spotifyUri,
    required this.title,
    required this.artist,
    this.album,
    this.coverUrl,
    this.durationSeconds,
    this.isExplicit = false,
  });

  Map<String, dynamic> toJson() => {
        'songId': songId,
        'spotifyUri': spotifyUri,
        'title': title,
        'artist': artist,
        'album': album,
        'coverUrl': coverUrl,
        'durationSeconds': durationSeconds,
        'isExplicit': isExplicit,
      };

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        songId: json['songId'] as String,
        spotifyUri: json['spotifyUri'] as String?,
        title: json['title'] as String,
        artist: json['artist'] as String,
        album: json['album'] as String?,
        coverUrl: json['coverUrl'] as String?,
        durationSeconds: json['durationSeconds'] as int?,
        isExplicit: json['isExplicit'] as bool? ?? false,
      );
}
