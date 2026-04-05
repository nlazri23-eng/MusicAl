import 'package:flutter/material.dart';
import '../../config/routes.dart';

class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomId = args?['roomId'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('Room $roomId'),
        actions: [
          IconButton(
            icon: const Icon(Icons.queue_music),
            tooltip: 'Music Queue',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.musicQueue,
              arguments: {'roomId': roomId},
            ),
          ),
        ],
      ),
      body: const _RoomBody(),
    );
  }
}

class _RoomBody extends StatelessWidget {
  const _RoomBody();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Queue'),
              Tab(text: 'Promotions'),
              Tab(text: 'Polls'),
              Tab(text: 'Reviews'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                const Center(child: Text('Music Queue')),
                const Center(child: Text('Promotions')),
                const Center(child: Text('Polls')),
                const Center(child: Text('Reviews')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
