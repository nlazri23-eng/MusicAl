import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/routes.dart';
import '../models/enums.dart';
import '../providers/auth_provider.dart';

class MainNavigationDrawer extends StatelessWidget {
  const MainNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final role = user?.role;
    final isBusinessOwner = role == UserRole.businessOwner;
    final isEventOrganizer = role == UserRole.eventOrganizer;
    final isAdmin = role == UserRole.platformAdmin;
    final canManageBusiness = isBusinessOwner || isAdmin;
    final canManageEvents = isEventOrganizer || isAdmin;
    final isSignedIn = user != null;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.fullName ?? 'CrowDJ'),
              accountEmail: Text(user?.email ?? 'Not signed in'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerLink(
                    icon: Icons.home,
                    label: 'Home',
                    routeName: AppRoutes.home,
                  ),
                  _DrawerLink(
                    icon: Icons.qr_code_scanner,
                    label: 'Join Room',
                    routeName: AppRoutes.joinRoom,
                  ),
                  if (isSignedIn)
                    _DrawerLink(
                      icon: Icons.card_giftcard,
                      label: 'My Loyalty',
                      routeName: AppRoutes.loyalty,
                    ),
                  if (canManageBusiness) ...[
                    const Divider(),
                    _DrawerLink(
                      icon: Icons.meeting_room,
                      label: 'Manage Rooms',
                      routeName: AppRoutes.room,
                    ),
                    _DrawerLink(
                      icon: Icons.add_business,
                      label: 'Create Room',
                      routeName: AppRoutes.createRoom,
                    ),
                    _DrawerLink(
                      icon: Icons.bar_chart,
                      label: 'Analytics',
                      routeName: AppRoutes.analytics,
                    ),
                    _DrawerLink(
                      icon: Icons.campaign,
                      label: 'Promotions',
                      routeName: AppRoutes.promotions,
                    ),
                    _DrawerLink(
                      icon: Icons.stars,
                      label: 'Loyalty Program',
                      routeName: AppRoutes.loyaltyManage,
                    ),
                  ],
                  if (canManageEvents) ...[
                    const Divider(),
                    _DrawerLink(
                      icon: Icons.celebration,
                      label: 'Create Event',
                      routeName: AppRoutes.eventCreate,
                    ),
                    _DrawerLink(
                      icon: Icons.event,
                      label: 'Event Room',
                      routeName: AppRoutes.eventRoom,
                    ),
                  ],
                  if (isAdmin) ...[
                    const Divider(),
                    _DrawerLink(
                      icon: Icons.admin_panel_settings,
                      label: 'Admin Panel',
                      routeName: AppRoutes.adminPanel,
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            if (isSignedIn)
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign Out'),
                onTap: () async {
                  await context.read<AuthProvider>().signOut();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.authGate,
                    (_) => false,
                  );
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Sign In'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.login);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.icon,
    required this.label,
    required this.routeName,
  });

  final IconData icon;
  final String label;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacementNamed(context, routeName);
      },
    );
  }
}
