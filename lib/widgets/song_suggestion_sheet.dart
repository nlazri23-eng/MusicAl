import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/spotify_config.dart';
import '../models/song.dart';
import '../models/spotify_track.dart';
import '../services/spotify_auth_service.dart';
import '../services/spotify_search_service.dart';

Future<Song?> showSongSuggestionSheet(
  BuildContext context, {
  required SpotifyUserRole spotifyRole,
}) {
  return showModalBottomSheet<Song>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _SongSuggestionSheet(spotifyRole: spotifyRole),
  );
}

class _SongSuggestionSheet extends StatefulWidget {
  const _SongSuggestionSheet({required this.spotifyRole});

  final SpotifyUserRole spotifyRole;

  @override
  State<_SongSuggestionSheet> createState() => _SongSuggestionSheetState();
}

class _SongSuggestionSheetState extends State<_SongSuggestionSheet> {
  final _searchController = TextEditingController();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();

  List<SpotifyTrack> _tracks = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    _artistController.dispose();
    super.dispose();
  }

  Future<void> _connectSpotify() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<SpotifyAuthService>().authenticate(widget.spotifyRole);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      _tracks = await context.read<SpotifySearchService>().searchTracks(
            query,
            role: widget.spotifyRole,
          );
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addManualSong() {
    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();
    if (title.isEmpty || artist.isEmpty) return;

    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    Navigator.pop(
      context,
      Song(
        songId: 'manual_$stamp',
        title: title,
        artist: artist,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Suggest a Song',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const TabBar(
              tabs: [
                Tab(text: 'Spotify'),
                Tab(text: 'Manual'),
              ],
            ),
            SizedBox(
              height: 360,
              child: TabBarView(
                children: [
                  _buildSpotifyTab(),
                  _buildManualTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpotifyTab() {
    if (!SpotifyConfig.isConfigured) {
      return const Center(
        child: Text(
          'Add your Spotify Client ID in spotify_config.dart to enable search.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(labelText: 'Search Spotify'),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _loading ? null : _search,
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _loading ? null : _connectSpotify,
          icon: const Icon(Icons.login),
          label: const Text('Connect Spotify'),
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _tracks.length,
            itemBuilder: (context, index) {
              final track = _tracks[index];
              return ListTile(
                leading: track.album.thumbnailUrl == null
                    ? const Icon(Icons.music_note)
                    : Image.network(
                        track.album.thumbnailUrl!,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                title: Text(track.name),
                subtitle: Text(track.artistNames),
                onTap: () => Navigator.pop(context, track.toSong()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildManualTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Song Title'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _artistController,
            decoration: const InputDecoration(labelText: 'Artist'),
            textCapitalization: TextCapitalization.words,
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _addManualSong,
            child: const Text('Add to Queue'),
          ),
        ],
      ),
    );
  }
}
