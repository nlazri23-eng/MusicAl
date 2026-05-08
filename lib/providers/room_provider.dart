import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../models/enums.dart';
import '../services/room_service.dart';

class RoomProvider extends ChangeNotifier {
  final RoomService _roomService;

  Room? _currentRoom;
  List<Room> _myRooms = [];
  bool _loading = false;
  String? _error;

  RoomProvider({required RoomService roomService})
      : _roomService = roomService;

  Room? get currentRoom => _currentRoom;
  List<Room> get myRooms => _myRooms;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> joinByCode(String code) async {
    _setLoading(true);
    try {
      _currentRoom = await _roomService.joinByCode(code);
      _error = _currentRoom == null ? 'Room not found.' : null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMyRooms(String ownerId) async {
    _setLoading(true);
    try {
      _myRooms = await _roomService.getRoomsForOwner(ownerId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createVenueRoom({
    required String roomId,
    required String name,
    required String ownerId,
    required String roomCode,
    required VenueMode mode,
    required BusinessType type,
    required String address,
    String? website,
    Map<String, String> socialLinks = const {},
  }) async {
    _setLoading(true);
    try {
      _currentRoom = await _roomService.createVenueRoom(
        roomId: roomId,
        name: name,
        ownerId: ownerId,
        roomCode: roomCode,
        mode: mode,
        type: type,
        address: address,
        website: website,
        socialLinks: socialLinks,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> closeRoom(String roomId) async {
    await _roomService.closeRoom(roomId);
    notifyListeners();
  }

  void watchRoom(String roomId) {
    _roomService.watchRoom(roomId).listen((room) {
      _currentRoom = room;
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
