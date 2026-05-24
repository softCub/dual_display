import 'package:flutter/material.dart';

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    required this.sublabel,
    required this.child,
  });

  final String label;
  final String sublabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
              Text(
                sublabel,
                style: const TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
              ),
            ],
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}
