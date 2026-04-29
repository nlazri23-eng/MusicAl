class SpotifyPlaylist {
  final String id;
  final String name;
  final String? description;

  /// Spotify URI — e.g. spotify:playlist:37i9dQZF1DXcBWIGoYBM5M
  final String uri;

  final int trackCount;
  final String? imageUrl;
  final String ownerName;

  const SpotifyPlaylist({
    required this.id,
    required this.name,
    this.description,
    required this.uri,
    required this.trackCount,
    this.imageUrl,
    required this.ownerName,
  });

  factory SpotifyPlaylist.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    final tracks = json['tracks'] as Map<String, dynamic>?;
    final owner = json['owner'] as Map<String, dynamic>?;

    return SpotifyPlaylist(
      id: json['id'] as String,
      name: json['name'] as String,
      description: (json['description'] as String?)?.isNotEmpty == true
          ? json['description'] as String
          : null,
      uri: json['uri'] as String,
      trackCount: tracks?['total'] as int? ?? 0,
      imageUrl: images != null && images.isNotEmpty
          ? (images.first as Map<String, dynamic>)['url'] as String?
          : null,
      ownerName: owner?['display_name'] as String? ?? '',
    );
  }
}
