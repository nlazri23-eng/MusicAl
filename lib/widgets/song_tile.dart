import 'package:flutter/material.dart';
import '../models/music_queue.dart';

class SongTile extends StatelessWidget {
  final QueueEntry entry;
  final bool canVote;
  final bool canModerate;
  final VoidCallback? onVote;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const SongTile({
    super.key,
    required this.entry,
    this.canVote = true,
    this.canModerate = false,
    this.onVote,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final song = entry.song;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: song.coverUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  song.coverUrl!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              )
            : const Icon(Icons.music_note, size: 48),
        title: Text(song.title),
        subtitle: Text(song.artist),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (song.isExplicit)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Chip(label: Text('E'), padding: EdgeInsets.zero),
              ),
            if (canVote)
              IconButton(
                icon: const Icon(Icons.thumb_up_outlined),
                onPressed: onVote,
                tooltip: 'Vote',
              ),
            Text('${entry.voteCount}'),
            if (canModerate) ...[
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: onApprove,
                tooltip: 'Approve',
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: onReject,
                tooltip: 'Reject',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
