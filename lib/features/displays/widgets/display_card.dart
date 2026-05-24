import 'package:flutter/material.dart';

import '../models/virtual_display.dart';

class DisplayCard extends StatelessWidget {
  const DisplayCard({
    super.key,
    required this.display,
    required this.selected,
    required this.onTap,
    required this.onToggle,
  });

  final VirtualDisplay display;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        height: double.infinity,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFF1E1E1E),
            width: selected ? 2 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    display.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: 0.65,
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: display.enabled,
                    onChanged: onToggle,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    activeThumbColor: const Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Resolution',
              style: TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
            ),
            Text(
              display.enabled
                  ? display.resolution.replaceAll('x', ' × ')
                  : 'Off',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: display.enabled ? Colors.white : const Color(0xFF6B6B6B),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Refresh rate',
              style: TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
            ),
            Text(
              display.enabled ? '${display.refreshRate} Hz' : '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: display.enabled ? Colors.white : const Color(0xFF6B6B6B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
