import 'package:flutter/material.dart';

class StreamingPage extends StatelessWidget {
  const StreamingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_outline, size: 48, color: Color(0xFF6B6B6B)),
          SizedBox(height: 12),
          Text(
            'Streaming',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Coming soon — build this after displays work',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B6B6B)),
          ),
        ],
      ),
    );
  }
}
