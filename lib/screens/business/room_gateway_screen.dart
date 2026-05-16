import 'package:flutter/material.dart';
import '../../config/routes.dart';

class RoomGatewayScreen extends StatelessWidget {
  const RoomGatewayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Create a Room',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'How would you like to continue?',
                style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
              ),
              const SizedBox(height: 32),
              _ChoiceCard(
                iconBg: const Color(0xFF2B2B2B),
                icon: const Icon(Icons.person_rounded, color: Colors.white, size: 26),
                title: 'Sign in',
                subtitle: 'Sign in and set up your venue room.',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.login,
                  arguments: {'redirectTo': AppRoutes.roomCreate},
                ),
              ),
              const SizedBox(height: 14),
              _ChoiceCard(
                iconBg: const Color(0xFFFCE8EB),
                icon: const Icon(Icons.person_add_rounded,
                    color: Color(0xFFE26E80), size: 26),
                title: 'Sign up',
                subtitle: 'Create an account and launch your venue.',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.signup,
                  arguments: {'redirectTo': AppRoutes.roomCreate},
                ),
              ),
              const SizedBox(height: 14),
              _ChoiceCard(
                iconBg: const Color(0xFFFCE8EB),
                icon: const Icon(Icons.storefront_rounded,
                    color: Color(0xFFE26E80), size: 26),
                title: 'I am already managing a room',
                subtitle: 'Sign in and go straight to your venue.',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.login,
                  arguments: {'redirectTo': AppRoutes.businessDashboard},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.iconBg,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color iconBg;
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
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
                          fontSize: 13, color: Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: Color(0xFFBDBDBD)),
            ],
          ),
        ),
      ),
    );
  }
}
