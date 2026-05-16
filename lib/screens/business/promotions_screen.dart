import 'package:flutter/material.dart';
import '../../widgets/main_navigation_drawer.dart';

class PromotionsScreen extends StatelessWidget {
  const PromotionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Promotions')),
      drawer: const MainNavigationDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: show create promotion dialog/sheet
        },
        child: const Icon(Icons.add),
      ),
      body: const _PromotionsBody(),
    );
  }
}

class _PromotionsBody extends StatelessWidget {
  const _PromotionsBody();

  @override
  Widget build(BuildContext context) {
    // TODO: connect to PromotionService via provider and render PromotionCard widgets
    return const Center(child: Text('No promotions yet.'));
  }
}
