import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'sidebar.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: navigationShell.currentIndex,
            onItemTapped: _onDestinationSelected,
          ),
          Container(width: 1, color: const Color(0xFF1E1E1E)),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
