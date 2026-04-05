import 'package:flutter/material.dart';

class GuestRoomScreen extends StatelessWidget {
  const GuestRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomCode = args?['roomCode'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Room: $roomCode')),
      body: const _GuestRoomBody(),
    );
  }
}

class _GuestRoomBody extends StatelessWidget {
  const _GuestRoomBody();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Queue'),
              Tab(text: 'Promotions'),
              Tab(text: 'Reviews'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // TODO: wire MusicQueueScreen content
                const Center(child: Text('Music Queue')),
                const Center(child: Text('Promotions')),
                const Center(child: Text('Reviews')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
