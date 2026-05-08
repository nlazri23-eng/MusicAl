import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/dev_users.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';

// DEV_MODE only — this entire widget is a no-op when kDevMode = false.
// Delete this file (and its import sites) before shipping to production.

class DevQuickLogin extends StatelessWidget {
  const DevQuickLogin({super.key, required this.onLogin});

  /// Called after devSignIn() — use it to navigate or close modals.
  final void Function(RegisteredUser user) onLogin;

  @override
  Widget build(BuildContext context) {
    if (!kDevMode) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── DEV TOOLS divider ──────────────────────────────────────────────
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFCA28)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('⚡', style: TextStyle(fontSize: 11)),
                  SizedBox(width: 4),
                  Text(
                    'DEV TOOLS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7B5E00),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE0E0E0))),
          ],
        ),
        const SizedBox(height: 12),
        // ── role buttons ───────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _RoleButton(
                icon: Icons.storefront_outlined,
                label: 'Business',
                username: DevUsers.businessOwner.username,
                accentColor: const Color(0xFF2E7D32),
                onTap: () => _signIn(context, DevUsers.businessOwner),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RoleButton(
                icon: Icons.celebration_outlined,
                label: 'Event Host',
                username: DevUsers.eventOrganizer.username,
                accentColor: const Color(0xFFAD1457),
                onTap: () => _signIn(context, DevUsers.eventOrganizer),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _signIn(BuildContext context, RegisteredUser user) {
    context.read<AuthProvider>().devSignIn(user);
    onLogin(user);
  }
}

// ── Private role button ────────────────────────────────────────────────────

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.icon,
    required this.label,
    required this.username,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String username;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 15, color: accentColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '@$username',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFBBBBBB),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
