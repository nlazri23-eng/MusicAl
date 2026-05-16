import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auth_modal.dart';
import '../../widgets/dev_quick_login.dart';
import '../../widgets/gradient_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => showAuthModal(context),
                        child: Consumer<AuthProvider>(
                          builder: (_, auth, __) => Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: auth.isAuthenticated ? const Color(0xFFE26E80) : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFE0E0E0)),
                            ),
                            child: Icon(
                              auth.isAuthenticated ? Icons.person : Icons.person_outline,
                              size: 20,
                              color: auth.isAuthenticated ? Colors.white : const Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'MusicAL',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tune in to more than Music',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                    const SizedBox(height: 40),
                    _ActionCard(
                      iconBackgroundColor: const Color(0xFFFDE8EC),
                      icon: const Icon(Icons.music_note_rounded, color: Color(0xFFE8697A), size: 24),
                      title: 'Join a room',
                      subtitle: 'Scan. Vote. Vibe.',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.joinRoom),
                      hoverGradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFFBDEE3), Color(0xFFFFF0E4)],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ActionCard(
                      iconBackgroundColor: const Color(0xFFFAF5EA),
                      icon: const Icon(Icons.celebration_rounded, color: Color(0xFF1C1C1C), size: 24),
                      title: 'Host an event',
                      subtitle: 'Your party, your playlist.',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.eventCreate),
                      hoverGradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFF5EBD8), Color(0xFFFBEBEB)],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ActionCard(
                      iconBackgroundColor: const Color(0xFFFDE8EC),
                      icon: const Icon(Icons.storefront_rounded, color: Color(0xFFE8697A), size: 24),
                      title: 'Create a room',
                      subtitle: 'Let your crowd take the stage.',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.signup),
                      hoverGradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFFBDEE3), Color(0xFFFFF0E4)],
                      ),
                    ),
                    const SizedBox(height: 20),
                    DevQuickLogin(
                      onLogin: (user) {
                        switch (user.role) {
                          case UserRole.platformAdmin:
                            Navigator.pushNamed(context, AppRoutes.adminPanel);
                          case UserRole.eventOrganizer:
                            Navigator.pushNamed(
                              context,
                              AppRoutes.eventRoom,
                              arguments: {
                                'roomCode': 'EVT001',
                                'eventTitle': "Sam's Birthday Bash",
                                'isHost': true,
                              },
                            );
                          default:
                            break;
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: GradientButton(
                label: 'Browse nearby venues',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.browseVenues),
                icon: const Icon(Icons.location_on_outlined, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatefulWidget {
  const _ActionCard({
    required this.iconBackgroundColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.hoverGradient,
  });

  final Color iconBackgroundColor;
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final LinearGradient hoverGradient;

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: _hovered ? null : Colors.white,
            gradient: _hovered ? widget.hoverGradient : null,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _hovered
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: widget.iconBackgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: widget.icon),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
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
      ),
    );
  }
}
