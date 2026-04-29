import 'song.dart';

class SpotifyImage {
  final String url;
  final int? width;
  final int? height;

  const SpotifyImage({required this.url, this.width, this.height});

  factory SpotifyImage.fromJson(Map<String, dynamic> json) => SpotifyImage(
        url: json['url'] as String,
        width: json['width'] as int?,
        height: json['height'] as int?,
      );
}

class SpotifyArtist {
  final String id;
  final String name;

  const SpotifyArtist({required this.id, required this.name});

  factory SpotifyArtist.fromJson(Map<String, dynamic> json) => SpotifyArtist(
        id: json['id'] as String,
        name: json['name'] as String,
      );
}

class SpotifyAlbum {
  final String id;
  final String name;
  final List<SpotifyImage> images;

  const SpotifyAlbum({
    required this.id,
    required this.name,
    required this.images,
  });

  /// Largest image first in Spotify's response — good for full-screen art.
  String? get imageUrl => images.isNotEmpty ? images.first.url : null;

  /// Smallest image (last) — good for list thumbnails.
  String? get thumbnailUrl => images.isNotEmpty ? images.last.url : null;

  factory SpotifyAlbum.fromJson(Map<String, dynamic> json) => SpotifyAlbum(
        id: json['id'] as String,
        name: json['name'] as String,
        images: (json['images'] as List<dynamic>)
            .map((i) => SpotifyImage.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
}

class SpotifyTrack {
  final String id;
  final String name;

  /// Spotify URI — e.g. spotify:track:4iV5W9uYEdYUVa79Axb7Rh
  /// This is what the Playback API uses, not the ID.
  final String uri;

  final List<SpotifyArtist> artists;
  final SpotifyAlbum album;
  final int durationMs;
  final bool explicit;
  final bool isPlayable;

  const SpotifyTrack({
    required this.id,
    required this.name,
    required this.uri,
    required this.artists,
    required this.album,
    required this.durationMs,
    required this.explicit,
    this.isPlayable = true,
  });

  String get artistNames => artists.map((a) => a.name).join(', ');
  int get durationSeconds => durationMs ~/ 1000;

  factory SpotifyTrack.fromJson(Map<String, dynamic> json) => SpotifyTrack(
        id: json['id'] as String,
        name: json['name'] as String,
        uri: json['uri'] as String,
        artists: (json['artists'] as List<dynamic>)
            .map((a) => SpotifyArtist.fromJson(a as Map<String, dynamic>))
            .toList(),
        album: SpotifyAlbum.fromJson(json['album'] as Map<String, dynamic>),
        durationMs: json['duration_ms'] as int,
        explicit: json['explicit'] as bool? ?? false,
        isPlayable: json['is_playable'] as bool? ?? true,
      );

  /// Convert to the app's Song model for storage in Firestore queues.
  Song toSong() => Song(
        songId: id,
        spotifyUri: uri,
        title: name,
        artist: artistNames,
        album: album.name,
        coverUrl: album.thumbnailUrl,
        durationSeconds: durationSeconds,
        isExplicit: explicit,
      );
}
