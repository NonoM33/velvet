import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/widgets/velvet_bottom_nav.dart';

class MainShellPage extends StatelessWidget {
  const MainShellPage({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onTabTapped(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: VelvetBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => _onTabTapped(context, index),
      ),
    );
  }
}
