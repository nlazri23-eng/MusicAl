import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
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

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final rooms = context.read<RoomProvider>();
    await rooms.createVenueRoomAuto(
      name: _nameController.text.trim(),
      ownerId: user.userId,
      mode: _selectedMode,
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
                  DropdownMenuItem(
                    value: VenueMode.cafe,
                    child: Text('Cafe'),
                  ),
                  DropdownMenuItem(
                    value: VenueMode.gym,
                    child: Text('Gym'),
                  ),
                  DropdownMenuItem(
                    value: VenueMode.travel,
                    child: Text('Travel'),
                  ),
                  DropdownMenuItem(
                    value: VenueMode.event,
                    child: Text('Event Venue'),
                  ),
                ],
                onChanged: loading
                    ? null
                    : (mode) {
                        if (mode == null) return;
                        setState(() => _selectedMode = mode);
                      },
              ),
              const SizedBox(height: 24),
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
