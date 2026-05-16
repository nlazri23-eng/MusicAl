import 'enums.dart';

class Room {
  final String roomId;
  final String name;
  final String ownerId;
  final String roomCode;
  RoomStatus status;

  Room({
    required this.roomId,
    required this.name,
    required this.ownerId,
    required this.roomCode,
    this.status = RoomStatus.open,
  });

  Map<String, dynamic> toJson() => {
        'roomType': 'room',
        'roomId': roomId,
        'name': name,
        'ownerId': ownerId,
        'roomCode': roomCode,
        'status': status.name,
      };

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        roomId: json['roomId'] as String,
        name: json['name'] as String,
        ownerId: json['ownerId'] as String,
        roomCode: json['roomCode'] as String,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
      );
}

class VenueRoom extends Room {
  final VenueMode mode;
  final BusinessType type;
  final String address;
  final String? website;
  final Map<String, String> socialLinks;
  final String vibe;
  final bool allowExplicit;
  final SpotifyQueueMode spotifyQueueMode;
  final String? spotifyPlaylistId;
  final String? spotifyPlaylistName;
  final String? spotifyDeviceId;

  VenueRoom({
    required super.roomId,
    required super.name,
    required super.ownerId,
    required super.roomCode,
    super.status,
    required this.mode,
    this.type = BusinessType.cafe,
    this.address = '',
    this.website,
    this.socialLinks = const {},
    this.vibe = 'chill',
    this.allowExplicit = false,
    this.spotifyQueueMode = SpotifyQueueMode.open,
    this.spotifyPlaylistId,
    this.spotifyPlaylistName,
    this.spotifyDeviceId,
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'roomType': 'venue',
        'mode': mode.name,
        'type': type.name,
        'address': address,
        'website': website,
        'socialLinks': socialLinks,
        'vibe': vibe,
        'allowExplicit': allowExplicit,
        'spotifyQueueMode': spotifyQueueMode.name,
        'spotifyPlaylistId': spotifyPlaylistId,
        'spotifyPlaylistName': spotifyPlaylistName,
        'spotifyDeviceId': spotifyDeviceId,
      };

  factory VenueRoom.fromJson(Map<String, dynamic> json) => VenueRoom(
        roomId: json['roomId'] as String,
        name: json['name'] as String,
        ownerId: json['ownerId'] as String,
        roomCode: json['roomCode'] as String,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
        mode: VenueMode.values.byName(json['mode'] as String),
        type: BusinessType.values.byName(json['type'] as String? ?? 'cafe'),
        address: json['address'] as String? ?? '',
        website: json['website'] as String?,
        socialLinks: Map<String, String>.from(json['socialLinks'] ?? {}),
        vibe: json['vibe'] as String? ?? 'chill',
        allowExplicit: json['allowExplicit'] as bool? ?? false,
        spotifyQueueMode: SpotifyQueueMode.values.byName(
          json['spotifyQueueMode'] as String? ?? 'open',
        ),
        spotifyPlaylistId: json['spotifyPlaylistId'] as String?,
        spotifyPlaylistName: json['spotifyPlaylistName'] as String?,
        spotifyDeviceId: json['spotifyDeviceId'] as String?,
      );
}

class EventRoom extends Room {
  final String eventTitle;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final double? ticketPrice;
  final int? maxCapacity;

  EventRoom({
    required super.roomId,
    required super.name,
    required super.ownerId,
    required super.roomCode,
    super.status,
    required this.eventTitle,
    this.description,
    required this.startTime,
    required this.endTime,
    this.ticketPrice,
    this.maxCapacity,
  });

  bool get isExpired => DateTime.now().isAfter(endTime);

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'roomType': 'event',
        'eventTitle': eventTitle,
        'description': description,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'ticketPrice': ticketPrice,
        'maxCapacity': maxCapacity,
      };

  factory EventRoom.fromJson(Map<String, dynamic> json) => EventRoom(
        roomId: json['roomId'] as String,
        name: json['name'] as String,
        ownerId: json['ownerId'] as String,
        roomCode: json['roomCode'] as String,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
        eventTitle: json['eventTitle'] as String,
        description: json['description'] as String?,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        ticketPrice: (json['ticketPrice'] as num?)?.toDouble(),
        maxCapacity: json['maxCapacity'] as int?,
      );
}
