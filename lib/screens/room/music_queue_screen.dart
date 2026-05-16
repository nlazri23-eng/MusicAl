import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/music_queue.dart';
import '../../models/spotify_device.dart';
import '../../providers/auth_provider.dart';
import '../../services/music_service.dart';
import '../../services/spotify_auth_service.dart';
import '../../services/spotify_playback_service.dart';
import '../../widgets/main_navigation_drawer.dart';
import '../../widgets/song_suggestion_sheet.dart';

class MusicQueueScreen extends StatelessWidget {
  const MusicQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomId = args?['roomId'] as String? ?? '';
    final roomName = args?['roomName'] as String?;

    if (roomId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Room not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(roomName ?? 'Music Queue')),
      drawer: const MainNavigationDrawer(),
      body: Column(
        children: [
          _SpotifyHostPanel(roomId: roomId),
          Expanded(child: _MusicQueueBody(roomId: roomId)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSuggestSongSheet(context, roomId),
        icon: const Icon(Icons.add),
        label: const Text('Add Song'),
      ),
    );
  }

  Future<void> _showSuggestSongSheet(BuildContext context, String roomId) async {
    final song = await showSongSuggestionSheet(
      context,
      spotifyRole: SpotifyUserRole.host,
    );

    if (!context.mounted || song == null) return;

    final user = context.read<AuthProvider>().currentUser;

    try {
      await context.read<MusicService>().suggestSong(
            roomId: roomId,
            song: song,
            suggestedBy: user?.userId ?? 'host',
            allowExplicit: true,
          );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Spotify host connect + device panel
// ---------------------------------------------------------------------------

class _SpotifyHostPanel extends StatefulWidget {
  const _SpotifyHostPanel({required this.roomId});

  final String roomId;

  @override
  State<_SpotifyHostPanel> createState() => _SpotifyHostPanelState();
}

class _SpotifyHostPanelState extends State<_SpotifyHostPanel> {
  bool _loading = false;
  bool _authenticated = false;
  List<SpotifyDevice> _devices = [];
  String? _selectedDeviceId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<SpotifyAuthService>();
    final authed = await auth.isAuthenticated(SpotifyUserRole.host);
    if (!mounted) return;
    setState(() => _authenticated = authed);
    if (authed) _loadDevices();
  }

  Future<void> _connect() async {
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<SpotifyAuthService>().authenticate(SpotifyUserRole.host);
      if (!mounted) return;
      setState(() => _authenticated = true);
      await _loadDevices();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadDevices() async {
    setState(() { _loading = true; _error = null; });
    try {
      final devices = await context
          .read<SpotifyPlaybackService>()
          .getDevices();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        if (devices.isNotEmpty) {
          final active = devices.firstWhere(
            (d) => d.isActive,
            orElse: () => devices.first,
          );
          _selectedDeviceId = active.id;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _transferPlayback(String deviceId) async {
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<SpotifyPlaybackService>().transferPlayback(deviceId);
      if (!mounted) return;
      setState(() => _selectedDeviceId = deviceId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _disconnect() async {
    await context.read<SpotifyAuthService>().logout(SpotifyUserRole.host);
    if (!mounted) return;
    setState(() {
      _authenticated = false;
      _devices = [];
      _selectedDeviceId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note, color: Color(0xFF1DB954), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Spotify Playback',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              const Spacer(),
              if (_authenticated)
                TextButton.icon(
                  onPressed: _loading ? null : _disconnect,
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text('Disconnect'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          if (!_authenticated) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _connect,
                icon: const Icon(Icons.login, size: 18),
                label: _loading
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Connect Spotify Account'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1DB954),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
          if (_authenticated && _devices.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.speaker, size: 16, color: Color(0xFF9E9E9E)),
                const SizedBox(width: 6),
                const Text(
                  'Playback device:',
                  style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedDeviceId,
                    isExpanded: true,
                    underline: const SizedBox(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1A1A1A),
                    ),
                    items: _devices
                        .map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(
                                d.isActive ? '${d.name} (active)' : d.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: _loading
                        ? null
                        : (id) {
                            if (id != null && id != _selectedDeviceId) {
                              _transferPlayback(id);
                            }
                          },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 18),
                  tooltip: 'Refresh devices',
                  onPressed: _loading ? null : _loadDevices,
                ),
              ],
            ),
          ],
          if (_authenticated && _devices.isEmpty && !_loading) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'No Spotify devices found. Open Spotify on a device first.',
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ),
                TextButton(
                  onPressed: _loadDevices,
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Queue body
// ---------------------------------------------------------------------------

class _MusicQueueBody extends StatelessWidget {
  const _MusicQueueBody({required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    final musicService = context.read<MusicService>();

    return StreamBuilder<List<QueueEntry>>(
      stream: musicService.watchQueue(roomId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final entries = snapshot.data ?? [];
        if (entries.isEmpty) {
          return const Center(child: Text('No queue entries yet.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            return _HostQueueTile(
              entry: entries[index],
              onApprove: () =>
                  musicService.approveEntry(roomId, entries[index].entryId),
              onReject: () =>
                  musicService.rejectEntry(roomId, entries[index].entryId),
              onRemove: () =>
                  musicService.removeFromQueue(roomId, entries[index].entryId),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Host queue tile
// ---------------------------------------------------------------------------

class _HostQueueTile extends StatelessWidget {
  const _HostQueueTile({
    required this.entry,
    required this.onApprove,
    required this.onReject,
    required this.onRemove,
  });

  final QueueEntry entry;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onRemove;

  Future<void> _playOnSpotify(BuildContext context) async {
    final uri = entry.song.spotifyUri;
    if (uri == null || uri.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No Spotify URI for this song.')),
      );
      return;
    }
    try {
      await context.read<SpotifyPlaybackService>().playTrack(uri);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Playing "${entry.song.title}" on Spotify')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _addToSpotifyQueue(BuildContext context) async {
    final uri = entry.song.spotifyUri;
    if (uri == null || uri.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No Spotify URI for this song.')),
      );
      return;
    }
    try {
      await context.read<SpotifyPlaybackService>().addToQueue(uri);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added "${entry.song.title}" to Spotify queue')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = entry.song;
    final hasSpotifyUri = song.spotifyUri != null && song.spotifyUri!.isNotEmpty;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.music_note, size: 40),
        title: Text(song.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(song.artist),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatusChip(status: entry.status),
                Text('${entry.voteCount} votes'),
                if (hasSpotifyUri)
                  const Icon(Icons.music_note,
                      size: 14, color: Color(0xFF1DB954)),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'approve':
                onApprove();
                break;
              case 'reject':
                onReject();
                break;
              case 'remove':
                onRemove();
                break;
              case 'play':
                _playOnSpotify(context);
                break;
              case 'queue':
                _addToSpotifyQueue(context);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'approve', child: Text('Approve')),
            const PopupMenuItem(value: 'reject', child: Text('Reject')),
            const PopupMenuDivider(),
            if (hasSpotifyUri) ...[
              const PopupMenuItem(
                value: 'play',
                child: Row(
                  children: [
                    Icon(Icons.play_circle_outline,
                        size: 18, color: Color(0xFF1DB954)),
                    SizedBox(width: 8),
                    Text('Play on Spotify'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'queue',
                child: Row(
                  children: [
                    Icon(Icons.queue_music,
                        size: 18, color: Color(0xFF1DB954)),
                    SizedBox(width: 8),
                    Text('Add to Spotify queue'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
            ],
            const PopupMenuItem(value: 'remove', child: Text('Remove')),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final QueueEntryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      QueueEntryStatus.pending => Colors.orange,
      QueueEntryStatus.approved => Colors.green,
      QueueEntryStatus.rejected => Colors.red,
      QueueEntryStatus.played => Colors.grey,
    };

    return Chip(
      label: Text(status.name),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: color),
      labelStyle: TextStyle(color: color),
    );
  }
}
