import '../models/room.dart';
import '../models/enums.dart';
import '../repositories/room_repository.dart';

class RoomService {
  final RoomRepository _roomRepository;

  RoomService({required RoomRepository roomRepository})
      : _roomRepository = roomRepository;

  Future<Room> createVenueRoom({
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
    final room = VenueRoom(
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
    await _roomRepository.createRoom(room);
    return room;
  }

  Future<Room> createEventRoom({
    required String roomId,
    required String name,
    required String ownerId,
    required String roomCode,
    required String eventTitle,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    double? ticketPrice,
    int? maxCapacity,
  }) async {
    final room = EventRoom(
      roomId: roomId,
      name: name,
      ownerId: ownerId,
      roomCode: roomCode,
      eventTitle: eventTitle,
      description: description,
      startTime: startTime,
      endTime: endTime,
      ticketPrice: ticketPrice,
      maxCapacity: maxCapacity,
    );
    await _roomRepository.createRoom(room);
    return room;
  }

  Future<Room?> joinByCode(String roomCode) =>
      _roomRepository.getRoomByCode(roomCode);

  Future<Room?> joinByQr(String roomId) =>
      _roomRepository.getRoom(roomId);

  Future<void> closeRoom(String roomId) async {
    final room = await _roomRepository.getRoom(roomId);
    if (room == null) return;
    room.status = RoomStatus.closed;
    await _roomRepository.updateRoom(room);
  }

  Future<void> openRoom(String roomId) async {
    final room = await _roomRepository.getRoom(roomId);
    if (room == null) return;
    room.status = RoomStatus.open;
    await _roomRepository.updateRoom(room);
  }

  Future<List<Room>> getRoomsForOwner(String ownerId) =>
      _roomRepository.getRoomsByOwner(ownerId);

  Stream<Room?> watchRoom(String roomId) =>
      _roomRepository.watchRoom(roomId);
}
