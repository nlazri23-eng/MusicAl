import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../models/room.dart';
import '../../repositories/room_repository.dart';
import '../../services/room_service.dart';
import '../../widgets/gradient_button.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _codeController = TextEditingController();
  final _roomService = RoomService(roomRepository: RoomRepository());

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinByCode() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    Room? room;
    try {
      room = await _roomService.joinByCode(code);
    } catch (_) {
      // Firestore unavailable — fall through with room == null
    }

    if (!mounted) return;

    if (room is EventRoom) {
      Navigator.pushNamed(
        context,
        AppRoutes.eventRoom,
        arguments: {
          'roomCode': room.roomCode,
          'eventTitle': room.name,
          'isHost': false,
        },
      );
    } else if (room is VenueRoom) {
      Navigator.pushNamed(
        context,
        AppRoutes.guestRoom,
        arguments: {
          'roomCode': room.roomCode,
          'venueName': room.name,
          'mode': room.mode.name,
        },
      );
    } else {
      // Room not in DB yet — use known-code map, then fall back to cafe
      const knownRooms = {
        'BEAN42': {'mode': 'cafe',   'venueName': 'The Cozy Bean'},
        'IRON77': {'mode': 'gym',    'venueName': 'Iron Pulse Gym'},
        'BUS101': {'mode': 'travel', 'venueName': 'City Express Bus'},
        'SAM25':  {'mode': 'event',  'venueName': "Sam's Birthday Bash"},
        'GRIND1': {'mode': 'cafe',   'venueName': 'The Daily Grind'},
        'BREW42': {'mode': 'cafe',   'venueName': 'Brew & Co.'},
        'IRON88': {'mode': 'gym',    'venueName': 'IronHouse Gym'},
        'PULSE7': {'mode': 'gym',    'venueName': 'PulseZone Fitness'},
        'LOFT55': {'mode': 'event',  'venueName': 'The Loft Events'},
        'HNG6DJ': {'mode': 'event',  'venueName': 'Hangar 6'},
        'BAY007': {'mode': 'travel', 'venueName': 'Dublin Bay Cruises'},
      };
      final known = knownRooms[code];
      final mode = known?['mode'] ?? 'cafe';
      final venueName = known?['venueName'] ?? code;

      if (mode == 'event') {
        Navigator.pushNamed(
          context,
          AppRoutes.eventRoom,
          arguments: {'roomCode': code, 'eventTitle': venueName, 'isHost': false},
        );
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.guestRoom,
          arguments: {'roomCode': code, 'venueName': venueName, 'mode': mode},
        );
      }
    }

    if (mounted) setState(() => _loading = false);
  }

  void _scanQrCode() {
    // TODO: open QR scanner
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF1A1A1A)),
                ),
              ),
              const SizedBox(height: 28),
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
                style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
              ),
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E8E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(Icons.qr_code_2_rounded, size: 100, color: Color(0xFFBDBDBD)),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              GradientButton(label: 'Scan QR Code', onPressed: _scanQrCode),
              const SizedBox(height: 28),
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
                onChanged: (_) => setState(() => _error = null),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Color(0xFFE26E80)),
                ),
              ],
              const SizedBox(height: 14),
              _loading
                  ? const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE26E80)),
                        ),
                      ),
                    )
                  : GradientButton(
                      label: 'Join room',
                      enabled: _codeController.text.trim().isNotEmpty,
                      onPressed: _joinByCode,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
