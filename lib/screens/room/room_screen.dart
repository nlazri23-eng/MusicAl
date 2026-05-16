import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/room.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../widgets/main_navigation_drawer.dart';

class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  String? _loadedOwnerId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().currentUser;
    if (user == null || _loadedOwnerId == user.userId) return;
    _loadedOwnerId = user.userId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RoomProvider>().loadMyRooms(user.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomId = args?['roomId'] as String?;
    final roomName = args?['roomName'] as String?;

    if (roomId != null && roomId.isNotEmpty) {
      return _RoomDetail(roomId: roomId, roomName: roomName);
    }

    final rooms = context.watch<RoomProvider>().myRooms;
    final loading = context.watch<RoomProvider>().loading;
    final error = context.watch<RoomProvider>().error;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Rooms')),
      drawer: const MainNavigationDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.createRoom),
        icon: const Icon(Icons.add),
        label: const Text('New Room'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final user = context.read<AuthProvider>().currentUser;
          if (user != null) {
            await context.read<RoomProvider>().loadMyRooms(user.userId);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (loading) const LinearProgressIndicator(),
            if (error != null) ...[
              Text(error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
            ],
            if (!loading && rooms.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: Text('No rooms yet. Create your first room.')),
              ),
            for (final room in rooms) _RoomTile(room: room),
            const SizedBox(height: 96),
          ],
        ),
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.meeting_room),
        title: Text(room.name),
        subtitle: Text('Code: ${room.roomCode}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.room,
          arguments: {
            'roomId': room.roomId,
            'roomName': room.name,
          },
        ),
      ),
    );
  }
}

class _RoomDetail extends StatelessWidget {
  const _RoomDetail({required this.roomId, this.roomName});

  final String roomId;
  final String? roomName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(roomName ?? 'Room'),
        actions: [
          IconButton(
            icon: const Icon(Icons.queue_music),
            tooltip: 'Music Queue',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.musicQueue,
              arguments: {
                'roomId': roomId,
                'roomName': roomName,
              },
            ),
          ),
        ],
      ),
      drawer: const MainNavigationDrawer(),
      body: const _RoomBody(),
    );
  }
}

class _RoomBody extends StatelessWidget {
  const _RoomBody();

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
              Tab(text: 'Promotions'),
              Tab(text: 'Polls'),
              Tab(text: 'Reviews'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Center(child: Text('Music Queue')),
                Center(child: Text('Promotions')),
                Center(child: Text('Polls')),
                Center(child: Text('Reviews')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
