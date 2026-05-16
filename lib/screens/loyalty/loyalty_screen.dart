import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Loyalty')),
      drawer: const MainNavigationDrawer(),
      body: const _LoyaltyBody(),
    );
  }
}

class _LoyaltyBody extends StatelessWidget {
  const _LoyaltyBody();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to LoyaltyService via provider
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.star),
            title: Text('Total Points'),
            trailing: Text('0 pts'),
          ),
        ),
        SizedBox(height: 16),
        Text('Available Rewards', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Center(child: Text('No rewards available yet.')),
        SizedBox(height: 16),
        Text('Point History', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Center(child: Text('No history yet.')),
      ],
    );
  }
}
