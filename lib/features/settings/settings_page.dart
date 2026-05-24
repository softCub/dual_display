import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings_outlined, size: 48, color: Color(0xFF6B6B6B)),
          SizedBox(height: 12),
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Coming soon',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B6B6B)),
          ),
        ],
      ),
    );
  }
}
