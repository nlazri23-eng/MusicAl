import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/music_queue.dart';
import '../../providers/auth_provider.dart';
import '../../services/music_service.dart';
import '../../services/spotify_auth_service.dart';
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
      body: _MusicQueueBody(roomId: roomId),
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

  @override
  Widget build(BuildContext context) {
    final song = entry.song;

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
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'approve', child: Text('Approve')),
            PopupMenuItem(value: 'reject', child: Text('Reject')),
            PopupMenuDivider(),
            PopupMenuItem(value: 'remove', child: Text('Remove')),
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
