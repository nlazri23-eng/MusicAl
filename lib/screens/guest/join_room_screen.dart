import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/room_provider.dart';
import '../../widgets/main_navigation_drawer.dart';
import '../../widgets/gradient_button.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinByCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    final rooms = context.read<RoomProvider>();
    await rooms.joinByCode(code.toUpperCase());

    if (!mounted) return;

    final room = rooms.currentRoom;
    if (rooms.error != null || room == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(rooms.error ?? 'Room not found.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (room.status == RoomStatus.closed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This room is closed.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.guestRoom,
      arguments: {
        'roomId': room.roomId,
        'roomCode': room.roomCode,
        'roomName': room.name,
      },
    );
  }

  void _scanQrCode() {
    // TODO: open QR scanner widget
  }

  void _goHome() {
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<RoomProvider>().loading;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFFF2F2F7),
        drawer: const MainNavigationDrawer(),
        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: _goHome,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 18,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: const Icon(
                        Icons.menu,
                        size: 20,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              // Title
              const Text(
                'Scan QR Code',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find QR Code at venue',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9E9E9E),
                ),
              ),
              const SizedBox(height: 32),
              // QR scanner placeholder
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E8E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.qr_code_2_rounded,
                      size: 100,
                      color: Color(0xFFBDBDBD),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Scan button
              GradientButton(
                label: 'Scan QR Code',
                onPressed: _scanQrCode,
              ),
              const SizedBox(height: 28),
              // Divider text
              const Center(
                child: Text(
                  'Or enter venue code manually',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1A1A1A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Code input
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  letterSpacing: 2,
                  color: Color(0xFF9E9E9E),
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'ENTER CODE HERE',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    letterSpacing: 2,
                    color: Color(0xFFBDBDBD),
                    fontWeight: FontWeight.w600,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFEEEEEE),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              // Join button (muted when empty)
              GradientButton(
                label: loading ? 'Joining...' : 'Join room',
                enabled: _codeController.text.trim().isNotEmpty && !loading,
                onPressed: _joinByCode,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
