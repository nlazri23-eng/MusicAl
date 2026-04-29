import 'spotify_device.dart';
import 'spotify_track.dart';

class SpotifyPlaybackState {
  final SpotifyTrack? currentTrack;
  final bool isPlaying;
  final int progressMs;
  final SpotifyDevice? device;

  /// URI of the context being played (playlist, album, artist).
  /// Null when playing a single track outside a context.
  final String? contextUri;

  /// "off" | "track" | "context"
  final String repeatState;
  final bool shuffleState;

  const SpotifyPlaybackState({
    this.currentTrack,
    required this.isPlaying,
    required this.progressMs,
    this.device,
    this.contextUri,
    this.repeatState = 'off',
    this.shuffleState = false,
  });

  factory SpotifyPlaybackState.fromJson(Map<String, dynamic> json) {
    final item = json['item'] as Map<String, dynamic>?;
    final device = json['device'] as Map<String, dynamic>?;
    final context = json['context'] as Map<String, dynamic>?;

    return SpotifyPlaybackState(
      currentTrack: item != null ? SpotifyTrack.fromJson(item) : null,
      isPlaying: json['is_playing'] as bool? ?? false,
      progressMs: json['progress_ms'] as int? ?? 0,
      device: device != null ? SpotifyDevice.fromJson(device) : null,
      contextUri: context?['uri'] as String?,
      repeatState: json['repeat_state'] as String? ?? 'off',
      shuffleState: json['shuffle_state'] as bool? ?? false,
    );
  }
}
