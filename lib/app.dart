import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/routes.dart';
import 'config/theme.dart';

import 'repositories/user_repository.dart';
import 'repositories/room_repository.dart';
import 'repositories/business_repository.dart';
import 'repositories/loyalty_repository.dart';
import 'repositories/music_repository.dart';
import 'repositories/promotion_repository.dart';
import 'repositories/payment_repository.dart';

import 'services/auth_service.dart';
import 'services/room_service.dart';
import 'services/loyalty_service.dart';

import 'providers/auth_provider.dart';
import 'providers/room_provider.dart';
import 'providers/business_provider.dart';
import 'providers/loyalty_provider.dart';

import 'screens/auth/login_screen.dart';

class CrowDJApp extends StatelessWidget {
  const CrowDJApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Repositories
    final userRepo = UserRepository();
    final roomRepo = RoomRepository();
    final businessRepo = BusinessRepository();
    final loyaltyRepo = LoyaltyRepository();

    // Services
    final authService = AuthService(userRepository: userRepo);
    final roomService = RoomService(roomRepository: roomRepo);
    final loyaltyService = LoyaltyService(loyaltyRepository: loyaltyRepo);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: authService,
            userRepository: userRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RoomProvider(roomService: roomService),
        ),
        ChangeNotifierProvider(
          create: (_) => BusinessProvider(businessRepository: businessRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => LoyaltyProvider(loyaltyService: loyaltyService),
        ),
        // Expose repositories directly for screens that need them without a provider
        Provider.value(value: MusicRepository()),
        Provider.value(value: PromotionRepository()),
        Provider.value(value: PaymentRepository()),
      ],
      child: MaterialApp(
        title: 'CrowDJ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        initialRoute: AppRoutes.login,
        routes: AppRoutes.routes,
        // Fallback for unknown routes
        onUnknownRoute: (_) => MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      ),
    );
  }
}
