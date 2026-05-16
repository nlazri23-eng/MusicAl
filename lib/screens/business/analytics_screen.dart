import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      drawer: const MainNavigationDrawer(),
      body: const _AnalyticsBody(),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to AnalyticsService via provider
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _MetricCard(label: 'Total Visitors', value: '--'),
        _MetricCard(label: 'Peak Hour', value: '--'),
        _MetricCard(label: 'Song Requests', value: '--'),
        _MetricCard(label: 'Avg. Rating', value: '--'),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;

  const _MetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
