import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class LoyaltyManageScreen extends StatelessWidget {
  const LoyaltyManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loyalty Program')),
      drawer: const MainNavigationDrawer(),
      body: const _LoyaltyManageBody(),
    );
  }
}

class _LoyaltyManageBody extends StatelessWidget {
  const _LoyaltyManageBody();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to LoyaltyService via provider
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Program Settings'),
              Tab(text: 'Members'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Center(child: Text('Configure point rules & reward levels')),
                Center(child: Text('Member list and point balances')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
