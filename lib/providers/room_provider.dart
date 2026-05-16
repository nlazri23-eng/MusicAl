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
    BusinessType type = BusinessType.cafe,
    String address = '',
    String? website,
    Map<String, String> socialLinks = const {},
    SpotifyQueueMode spotifyQueueMode = SpotifyQueueMode.open,
    String? spotifyPlaylistId,
    String? spotifyPlaylistName,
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
        spotifyQueueMode: spotifyQueueMode,
        spotifyPlaylistId: spotifyPlaylistId,
        spotifyPlaylistName: spotifyPlaylistName,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createVenueRoomAuto({
    required String name,
    required String ownerId,
    required VenueMode mode,
    BusinessType type = BusinessType.cafe,
    String address = '',
    String? website,
    Map<String, String> socialLinks = const {},
    SpotifyQueueMode spotifyQueueMode = SpotifyQueueMode.open,
    String? spotifyPlaylistId,
    String? spotifyPlaylistName,
  }) async {
    await createVenueRoom(
      roomId: _newId('room'),
      name: name,
      ownerId: ownerId,
      roomCode: _newCode(),
      mode: mode,
      type: type,
      address: address,
      website: website,
      socialLinks: socialLinks,
      spotifyQueueMode: spotifyQueueMode,
      spotifyPlaylistId: spotifyPlaylistId,
      spotifyPlaylistName: spotifyPlaylistName,
    );
  }

  Future<void> createEventRoomAuto({
    required String name,
    required String ownerId,
    required String eventTitle,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    double? ticketPrice,
    int? maxCapacity,
  }) async {
    _setLoading(true);
    try {
      _currentRoom = await _roomService.createEventRoom(
        roomId: _newId('event'),
        name: name,
        ownerId: ownerId,
        roomCode: _newCode(),
        eventTitle: eventTitle,
        description: description,
        startTime: startTime,
        endTime: endTime,
        ticketPrice: ticketPrice,
        maxCapacity: maxCapacity,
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

  String _newId(String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return '${prefix}_$stamp';
  }

  String _newCode() {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return stamp.substring(stamp.length - 6).toUpperCase();
  }
}
