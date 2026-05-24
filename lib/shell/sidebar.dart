import 'package:flutter/material.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      color: const Color(0xFF141414),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _NavItem(
            icon: Icons.desktop_windows_outlined,
            tooltip: 'Displays',
            selected: selectedIndex == 0,
            onTap: () => onItemTapped(0),
          ),
          _NavItem(
            icon: Icons.play_circle_outline,
            tooltip: 'Streaming',
            selected: selectedIndex == 1,
            onTap: () => onItemTapped(1),
          ),
          const Spacer(),
          _NavItem(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            selected: selectedIndex == 2,
            onTap: () => onItemTapped(2),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      preferBelow: false,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1E1E1E) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(color: const Color(0xFF2E2E2E))
                : null,
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? Colors.white : const Color(0xFF6B6B6B),
          ),
        ),
      ),
    );
  }
}
