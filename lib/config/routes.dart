import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/auth/auth_gate.dart';
import '../screens/auth/role_guard.dart';
import '../screens/guest/join_room_screen.dart';
import '../screens/guest/guest_room_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/room/room_screen.dart';
import '../screens/room/create_room_screen.dart';
import '../screens/room/music_queue_screen.dart';
import '../screens/business/analytics_screen.dart';
import '../screens/business/promotions_screen.dart';
import '../screens/business/loyalty_manage_screen.dart';
import '../screens/loyalty/loyalty_screen.dart';
import '../screens/event/event_room_screen.dart';
import '../screens/event/event_create_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../models/enums.dart';

class AppRoutes {
  AppRoutes._();

  static const String authGate = '/';
  static const String home = '/home';
  static const String joinRoom = '/join';
  static const String guestRoom = '/guest-room';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String room = '/room';
  static const String createRoom = '/create-room';
  static const String musicQueue = '/music-queue';
  static const String businessDashboard = '/business';
  static const String analytics = '/analytics';
  static const String promotions = '/promotions';
  static const String loyaltyManage = '/loyalty-manage';
  static const String loyalty = '/loyalty';
  static const String eventRoom = '/event-room';
  static const String eventCreate = '/event-create';
  static const String adminPanel = '/admin';

  static Map<String, WidgetBuilder> get routes => {
        authGate: (_) => const AuthGate(),
        home: (_) => const HomeScreen(),
        joinRoom: (_) => const JoinRoomScreen(),
        guestRoom: (_) => const GuestRoomScreen(),
        login: (_) => const LoginScreen(),
        signup: (_) => const SignupScreen(),
        room: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: RoomScreen(),
            ),
        createRoom: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: CreateRoomScreen(),
            ),
        musicQueue: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: MusicQueueScreen(),
            ),
        businessDashboard: (_) => const HomeScreen(),
        analytics: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: AnalyticsScreen(),
            ),
        promotions: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: PromotionsScreen(),
            ),
        loyaltyManage: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: LoyaltyManageScreen(),
            ),
        loyalty: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.registeredUser,
                UserRole.eventOrganizer,
                UserRole.businessOwner,
                UserRole.platformAdmin,
              },
              child: LoyaltyScreen(),
            ),
        eventRoom: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.eventOrganizer,
                UserRole.platformAdmin,
              },
              child: EventRoomScreen(),
            ),
        eventCreate: (_) => const RoleGuard(
              allowedRoles: {
                UserRole.eventOrganizer,
                UserRole.platformAdmin,
              },
              child: EventCreateScreen(),
            ),
        adminPanel: (_) => const RoleGuard(
              allowedRoles: {UserRole.platformAdmin},
              child: AdminPanelScreen(),
            ),
      };
}
