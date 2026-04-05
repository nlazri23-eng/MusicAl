import 'enums.dart';

class Room {
  final String roomId;
  final String name;
  final String ownerId;
  final String roomCode;
  final String? qrCodeUrl;
  RoomStatus status;

  Room({
    required this.roomId,
    required this.name,
    required this.ownerId,
    required this.roomCode,
    this.qrCodeUrl,
    this.status = RoomStatus.open,
  });

  Map<String, dynamic> toJson() => {
        'roomId': roomId,
        'name': name,
        'ownerId': ownerId,
        'roomCode': roomCode,
        'qrCodeUrl': qrCodeUrl,
        'status': status.name,
      };

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        roomId: json['roomId'] as String,
        name: json['name'] as String,
        ownerId: json['ownerId'] as String,
        roomCode: json['roomCode'] as String,
        qrCodeUrl: json['qrCodeUrl'] as String?,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
      );
}

class VenueRoom extends Room {
  final VenueMode mode;
  final String vibe;
  final bool allowExplicit;
  final int maxSuggestionsPerUser;

  VenueRoom({
    required super.roomId,
    required super.name,
    required super.ownerId,
    required super.roomCode,
    super.qrCodeUrl,
    super.status,
    required this.mode,
    this.vibe = 'chill',
    this.allowExplicit = false,
    this.maxSuggestionsPerUser = 3,
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'mode': mode.name,
        'vibe': vibe,
        'allowExplicit': allowExplicit,
        'maxSuggestionsPerUser': maxSuggestionsPerUser,
      };

  factory VenueRoom.fromJson(Map<String, dynamic> json) => VenueRoom(
        roomId: json['roomId'] as String,
        name: json['name'] as String,
        ownerId: json['ownerId'] as String,
        roomCode: json['roomCode'] as String,
        qrCodeUrl: json['qrCodeUrl'] as String?,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
        mode: VenueMode.values.byName(json['mode'] as String),
        vibe: json['vibe'] as String? ?? 'chill',
        allowExplicit: json['allowExplicit'] as bool? ?? false,
        maxSuggestionsPerUser: json['maxSuggestionsPerUser'] as int? ?? 3,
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
    super.qrCodeUrl,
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
        qrCodeUrl: json['qrCodeUrl'] as String?,
        status: RoomStatus.values.byName(json['status'] as String? ?? 'open'),
        eventTitle: json['eventTitle'] as String,
        description: json['description'] as String?,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        ticketPrice: (json['ticketPrice'] as num?)?.toDouble(),
        maxCapacity: json['maxCapacity'] as int?,
      );
}
