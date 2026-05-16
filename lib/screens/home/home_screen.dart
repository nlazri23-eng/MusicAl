import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/main_navigation_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final role = user?.role;
    final isSignedIn = user != null;
    final canHostEvent =
        role == UserRole.eventOrganizer || role == UserRole.platformAdmin;
    final canCreateRoom =
        role == UserRole.businessOwner || role == UserRole.platformAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      drawer: const MainNavigationDrawer(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                children: [
                  Builder(
                    builder: (context) {
                      return IconButton(
                        icon: const Icon(Icons.menu),
                        tooltip: 'Menu',
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      );
                    },
                  ),
                  const Spacer(),
                  if (isSignedIn)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_circle_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          user.username,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    )
                  else
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.login),
                      child: const Text('Sign in'),
                    ),
                ],
              ),
              const SizedBox(height: 48),
              // Logo placeholder
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              const SizedBox(height: 20),
              // App name
              const Text(
                'MusicAL',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 6),
              // Tagline
              const Text(
                'Tune in to more than Music',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF9E9E9E),
                ),
              ),
              const SizedBox(height: 40),
              // Action cards
              _ActionCard(
                iconBackgroundColor: const Color(0xFFFCE8EB),
                icon: const Icon(Icons.music_note_rounded, color: Color(0xFFE26E80), size: 26),
                title: 'Join a room',
                subtitle: 'Scan. Vote. Vibe.',
                onTap: () => Navigator.pushNamed(context, AppRoutes.joinRoom),
              ),
              if (canHostEvent) ...[
                const SizedBox(height: 14),
                _ActionCard(
                  iconBackgroundColor: const Color(0xFF2B2B2B),
                  icon: const Icon(
                    Icons.celebration_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  title: 'Host an event',
                  subtitle: 'Your party, your playlist.',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.eventCreate),
                ),
              ],
              if (canCreateRoom) ...[
                const SizedBox(height: 14),
                _ActionCard(
                  iconBackgroundColor: const Color(0xFFFCE8EB),
                  icon: const Icon(
                    Icons.storefront_rounded,
                    color: Color(0xFFE26E80),
                    size: 26,
                  ),
                  title: 'Create a room',
                  subtitle: 'Let your crowd take the stage.',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.createRoom,
                  ),
                ),
              ],
              const Spacer(),
              // Browse nearby venues button
              const GradientButton(
                label: 'Browse nearby venues',
                onPressed: null,
                icon: Icon(Icons.location_on_outlined, color: Colors.white, size: 18),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.iconBackgroundColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color iconBackgroundColor;
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
