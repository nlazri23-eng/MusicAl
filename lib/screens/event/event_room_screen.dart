import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class EventRoomScreen extends StatelessWidget {
  const EventRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final eventTitle = args?['eventTitle'] as String? ?? 'Event';

    return Scaffold(
      appBar: AppBar(title: Text(eventTitle)),
      drawer: const MainNavigationDrawer(),
      body: const _EventRoomBody(),
    );
  }
}

class _EventRoomBody extends StatelessWidget {
  const _EventRoomBody();

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Column(
        children: [
          TabBar(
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
                Center(child: Text('Music Queue')),
                Center(child: Text('Event Schedule')),
                Center(child: Text('Live Polls')),
                Center(child: Text('Announcements')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
