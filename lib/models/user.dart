import 'enums.dart';

class User {
  final String userId;
  final UserRole role;

  const User({required this.userId, required this.role});

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'role': role.name,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json['userId'] as String,
        role: UserRole.values.byName(json['role'] as String),
      );
}

class Guest extends User {
  final String? displayName;
  final String roomId;

  const Guest({
    required super.userId,
    required this.roomId,
    this.displayName,
  }) : super(role: UserRole.guest);

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'displayName': displayName,
        'roomId': roomId,
      };

  factory Guest.fromJson(Map<String, dynamic> json) => Guest(
        userId: json['userId'] as String,
        roomId: json['roomId'] as String,
        displayName: json['displayName'] as String?,
      );
}

class RegisteredUser extends User {
  final String fullName;
  final String email;
  final String phone;
  final String username;

  const RegisteredUser({
    required super.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.username,
  }) : super(role: UserRole.registeredUser);

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'username': username,
      };

  factory RegisteredUser.fromJson(Map<String, dynamic> json) => RegisteredUser(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        username: json['username'] as String,
      );
}

class EventOrganizer extends RegisteredUser {
  final String organizationName;
  final List<String> managedEventIds;

  const EventOrganizer({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.username,
    required this.organizationName,
    this.managedEventIds = const [],
  });

  @override
  UserRole get role => UserRole.eventOrganizer;

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'organizationName': organizationName,
        'managedEventIds': managedEventIds,
      };

  factory EventOrganizer.fromJson(Map<String, dynamic> json) => EventOrganizer(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        username: json['username'] as String,
        organizationName: json['organizationName'] as String,
        managedEventIds: List<String>.from(json['managedEventIds'] ?? []),
      );
}

class BusinessOwner extends RegisteredUser {
  final String businessId;
  final List<String> managedRoomIds;

  const BusinessOwner({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.username,
    required this.businessId,
    this.managedRoomIds = const [],
  });

  @override
  UserRole get role => UserRole.businessOwner;

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'businessId': businessId,
        'managedRoomIds': managedRoomIds,
      };

  factory BusinessOwner.fromJson(Map<String, dynamic> json) => BusinessOwner(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        username: json['username'] as String,
        businessId: json['businessId'] as String,
        managedRoomIds: List<String>.from(json['managedRoomIds'] ?? []),
      );
}

class PlatformAdmin extends RegisteredUser {
  const PlatformAdmin({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.username,
  });

  @override
  UserRole get role => UserRole.platformAdmin;

  factory PlatformAdmin.fromJson(Map<String, dynamic> json) => PlatformAdmin(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        username: json['username'] as String,
      );
}
