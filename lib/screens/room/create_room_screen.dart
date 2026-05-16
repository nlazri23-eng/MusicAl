import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../models/spotify_playlist.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../services/spotify_auth_service.dart';
import '../../services/spotify_playlist_service.dart';
import '../../widgets/main_navigation_drawer.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  VenueMode _selectedMode = VenueMode.cafe;
  SpotifyQueueMode _queueMode = SpotifyQueueMode.open;

  // Playlist picker state
  bool _loadingPlaylists = false;
  List<SpotifyPlaylist> _playlists = [];
  SpotifyPlaylist? _selectedPlaylist;
  String? _playlistError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadPlaylists() async {
    final auth = context.read<SpotifyAuthService>();
    final playlistService = context.read<SpotifyPlaylistService>();

    final isAuthed = await auth.isAuthenticated(SpotifyUserRole.host);
    if (!mounted) return;

    if (!isAuthed) {
      setState(() { _loadingPlaylists = true; _playlistError = null; });
      try {
        await auth.authenticate(SpotifyUserRole.host);
      } catch (e) {
        if (mounted) setState(() => _playlistError = e.toString());
        return;
      } finally {
        if (mounted) setState(() => _loadingPlaylists = false);
      }
    }

    if (!mounted) return;
    setState(() { _loadingPlaylists = true; _playlistError = null; });
    try {
      final playlists = await playlistService.getMyPlaylists();
      if (mounted) setState(() => _playlists = playlists);
    } catch (e) {
      if (mounted) setState(() => _playlistError = e.toString());
    } finally {
      if (mounted) setState(() => _loadingPlaylists = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_queueMode == SpotifyQueueMode.playlist && _selectedPlaylist == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Spotify playlist.')),
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final rooms = context.read<RoomProvider>();
    await rooms.createVenueRoomAuto(
      name: _nameController.text.trim(),
      ownerId: user.userId,
      mode: _selectedMode,
      spotifyQueueMode: _queueMode,
      spotifyPlaylistId: _selectedPlaylist?.id,
      spotifyPlaylistName: _selectedPlaylist?.name,
    );

    if (!mounted) return;

    if (rooms.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(rooms.error!), backgroundColor: Colors.red),
      );
      return;
    }

    final room = rooms.currentRoom;
    if (room == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Room created. Code: ${room.roomCode}')),
    );

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.room,
      arguments: {
        'roomId': room.roomId,
        'roomName': room.name,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<RoomProvider>().loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Room')),
      drawer: const MainNavigationDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Room Name',
                  hintText: 'Downtown Cafe',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Room name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<VenueMode>(
                value: _selectedMode,
                decoration: const InputDecoration(labelText: 'Venue Mode'),
                items: const [
                  DropdownMenuItem(value: VenueMode.cafe, child: Text('Cafe')),
                  DropdownMenuItem(value: VenueMode.gym, child: Text('Gym')),
                  DropdownMenuItem(value: VenueMode.travel, child: Text('Travel')),
                  DropdownMenuItem(value: VenueMode.event, child: Text('Event Venue')),
                ],
                onChanged: loading
                    ? null
                    : (mode) {
                        if (mode == null) return;
                        setState(() => _selectedMode = mode);
                      },
              ),
              const SizedBox(height: 24),

              // --- Spotify queue mode ---
              const Text(
                'Music Queue Mode',
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
              const SizedBox(height: 8),
              _QueueModeCard(
                selected: _queueMode == SpotifyQueueMode.open,
                title: 'Open Queue',
                description: 'Guests suggest any song. You approve or reject each one.',
                icon: Icons.queue_music,
                onTap: () => setState(() {
                  _queueMode = SpotifyQueueMode.open;
                  _selectedPlaylist = null;
                }),
              ),
              const SizedBox(height: 8),
              _QueueModeCard(
                selected: _queueMode == SpotifyQueueMode.playlist,
                title: 'Playlist Mode',
                description: 'Pin one of your Spotify playlists. Guests vote on those tracks only.',
                icon: Icons.playlist_play,
                onTap: () {
                  setState(() => _queueMode = SpotifyQueueMode.playlist);
                  if (_playlists.isEmpty) _loadPlaylists();
                },
              ),

              // Playlist picker (only shown in playlist mode)
              if (_queueMode == SpotifyQueueMode.playlist) ...[
                const SizedBox(height: 16),
                if (_loadingPlaylists)
                  const Center(child: CircularProgressIndicator())
                else if (_playlistError != null) ...[
                  Text(
                    _playlistError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _loadPlaylists,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Retry'),
                  ),
                ] else if (_playlists.isEmpty) ...[
                  const Text(
                    'No playlists found. Connect your Spotify account.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _loadPlaylists,
                    icon: const Icon(Icons.login, size: 16),
                    label: const Text('Connect Spotify'),
                  ),
                ] else
                  DropdownButtonFormField<SpotifyPlaylist>(
                    value: _selectedPlaylist,
                    decoration: const InputDecoration(
                      labelText: 'Select Playlist',
                      prefixIcon: Icon(Icons.playlist_play),
                    ),
                    items: _playlists
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(
                                '${p.name} (${p.trackCount} tracks)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (p) => setState(() => _selectedPlaylist = p),
                    validator: (_) => _queueMode == SpotifyQueueMode.playlist &&
                            _selectedPlaylist == null
                        ? 'Select a playlist'
                        : null,
                  ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Room'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Queue mode selection card
// ---------------------------------------------------------------------------

class _QueueModeCard extends StatelessWidget {
  const _QueueModeCard({
    required this.selected,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFCE8EB) : Colors.white,
          border: Border.all(
            color: selected ? const Color(0xFFE26E80) : const Color(0xFFE0E0E0),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E),
              size: 28,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: selected
                          ? const Color(0xFFE26E80)
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle,
                  color: Color(0xFFE26E80), size: 20),
          ],
        ),
      ),
    );
  }
}
