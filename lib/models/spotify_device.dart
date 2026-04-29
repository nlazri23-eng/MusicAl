class SpotifyDevice {
  final String id;
  final String name;

  /// e.g. "Computer", "Smartphone", "Speaker"
  final String type;

  final bool isActive;

  /// Restricted devices cannot be controlled via the API.
  final bool isRestricted;

  final int volumePercent;

  const SpotifyDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    this.isRestricted = false,
    required this.volumePercent,
  });

  factory SpotifyDevice.fromJson(Map<String, dynamic> json) => SpotifyDevice(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        isActive: json['is_active'] as bool? ?? false,
        isRestricted: json['is_restricted'] as bool? ?? false,
        volumePercent: json['volume_percent'] as int? ?? 50,
      );
}
