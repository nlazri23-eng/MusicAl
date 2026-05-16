import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      drawer: const MainNavigationDrawer(),
      body: const _AdminPanelBody(),
    );
  }
}

class _AdminPanelBody extends StatelessWidget {
  const _AdminPanelBody();

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Businesses'),
              Tab(text: 'Users'),
              Tab(text: 'Subscriptions'),
              Tab(text: 'Moderation'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _BusinessApprovalTab(),
                _UsersTab(),
                _SubscriptionsTab(),
                _ModerationTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessApprovalTab extends StatelessWidget {
  const _BusinessApprovalTab();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to BusinessRepository via provider
    return const Center(child: Text('Pending business approvals'));
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to UserRepository via provider
    return const Center(child: Text('All registered users'));
  }
}

class _SubscriptionsTab extends StatelessWidget {
  const _SubscriptionsTab();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to PaymentService via provider
    return const Center(child: Text('Active subscriptions & plans'));
  }
}

class _ModerationTab extends StatelessWidget {
  const _ModerationTab();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to ReviewService / ReportService via provider
    return const Center(child: Text('Flagged content & reports'));
  }
}
