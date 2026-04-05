import 'package:flutter/material.dart';

class EventRoomScreen extends StatelessWidget {
  const EventRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final eventTitle = args?['eventTitle'] as String? ?? 'Event';

    return Scaffold(
      appBar: AppBar(title: Text(eventTitle)),
      body: const _EventRoomBody(),
    );
  }
}

class _EventRoomBody extends StatelessWidget {
  const _EventRoomBody();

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
              Tab(text: 'Schedule'),
              Tab(text: 'Polls'),
              Tab(text: 'Announcements'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                const Center(child: Text('Music Queue')),
                const Center(child: Text('Event Schedule')),
                const Center(child: Text('Live Polls')),
                const Center(child: Text('Announcements')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
