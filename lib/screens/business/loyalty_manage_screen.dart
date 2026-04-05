import 'package:flutter/material.dart';

class LoyaltyManageScreen extends StatelessWidget {
  const LoyaltyManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loyalty Program')),
      body: const _LoyaltyManageBody(),
    );
  }
}

class _LoyaltyManageBody extends StatelessWidget {
  const _LoyaltyManageBody();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to LoyaltyService via provider
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Program Settings'),
              Tab(text: 'Members'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                const Center(child: Text('Configure point rules & reward levels')),
                const Center(child: Text('Member list and point balances')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
