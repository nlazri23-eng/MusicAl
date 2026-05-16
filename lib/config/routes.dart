import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/browse_venues_screen.dart';
import '../screens/guest/join_room_screen.dart';
import '../screens/guest/guest_room_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/room/room_screen.dart';
import '../screens/room/music_queue_screen.dart';
import '../screens/business/business_dashboard.dart';
import '../screens/business/room_gateway_screen.dart';
import '../screens/business/room_create_screen.dart';
import '../screens/business/analytics_screen.dart';
import '../screens/business/promotions_screen.dart';
import '../screens/business/loyalty_manage_screen.dart';
import '../screens/loyalty/loyalty_screen.dart';
import '../screens/event/event_room_screen.dart';
import '../screens/event/event_create_screen.dart';
import '../screens/event/manage_playlist_screen.dart';
import '../screens/admin/admin_panel_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/home';
  static const String joinRoom = '/join';
  static const String guestRoom = '/guest-room';
  static const String venuePage = '/venue-page';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String room = '/room';
  static const String musicQueue = '/music-queue';
  static const String businessDashboard = '/business';
  static const String roomGateway = '/room-gateway';
  static const String roomCreate = '/room-create';
  static const String analytics = '/analytics';
  static const String promotions = '/promotions';
  static const String loyaltyManage = '/loyalty-manage';
  static const String loyalty = '/loyalty';
  static const String eventRoom = '/event-room';
  static const String eventCreate = '/event-create';
  static const String adminPanel = '/admin';
  static const String browseVenues = '/browse-venues';
  static const String managePlaylist = '/manage-playlist';

  static Map<String, WidgetBuilder> get routes => {
        home: (_) => const HomeScreen(),
        joinRoom: (_) => const JoinRoomScreen(),
        guestRoom: (_) => const GuestRoomScreen(),
        venuePage: (_) => const GuestRoomScreen(),
        login: (_) => const LoginScreen(),
        signup: (_) => const SignupScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        room: (_) => const RoomScreen(),
        musicQueue: (_) => const MusicQueueScreen(),
        businessDashboard: (_) => const BusinessDashboard(),
        roomGateway: (_) => const RoomGatewayScreen(),
        roomCreate: (_) => const RoomCreateScreen(),
        analytics: (_) => const AnalyticsScreen(),
        promotions: (_) => const PromotionsScreen(),
        loyaltyManage: (_) => const LoyaltyManageScreen(),
        loyalty: (_) => const LoyaltyScreen(),
        eventRoom: (_) => const EventRoomScreen(),
        eventCreate: (_) => const EventCreateScreen(),
        adminPanel: (_) => const AdminPanelScreen(),
        browseVenues: (_) => const BrowseVenuesScreen(),
        managePlaylist: (_) => const ManagePlaylistScreen(),
      };
}
