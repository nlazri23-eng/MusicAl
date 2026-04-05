import 'package:flutter/material.dart';

class MusicQueueScreen extends StatelessWidget {
  const MusicQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomId = args?['roomId'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Music Queue')),
      body: _MusicQueueBody(roomId: roomId),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: open song search/suggestion dialog
        },
        icon: const Icon(Icons.add),
        label: const Text('Suggest'),
      ),
    );
  }
}

class _MusicQueueBody extends StatelessWidget {
  final String roomId;

  const _MusicQueueBody({required this.roomId});

  @override
  Widget build(BuildContext context) {
    // TODO: replace with StreamBuilder connected to MusicService.watchQueue
    return const Center(
      child: Text('Queue entries will appear here in real-time.'),
    );
  }
}
