import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../widgets/main_navigation_drawer.dart';

class BusinessDashboard extends StatelessWidget {
  const BusinessDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business Dashboard')),
      drawer: const MainNavigationDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DashboardTile(
            icon: Icons.bar_chart,
            label: 'Analytics',
            onTap: () => Navigator.pushNamed(context, AppRoutes.analytics),
          ),
          _DashboardTile(
            icon: Icons.campaign,
            label: 'Promotions',
            onTap: () => Navigator.pushNamed(context, AppRoutes.promotions),
          ),
          _DashboardTile(
            icon: Icons.card_giftcard,
            label: 'Loyalty Program',
            onTap: () => Navigator.pushNamed(context, AppRoutes.loyaltyManage),
          ),
          _DashboardTile(
            icon: Icons.meeting_room,
            label: 'Manage Rooms',
            onTap: () => Navigator.pushNamed(context, AppRoutes.room),
          ),
        ],
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashboardTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
