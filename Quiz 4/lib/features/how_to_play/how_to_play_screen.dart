import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "How to Play",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGuideCard(
            icon: Icons.gesture,
            iconColor: const Color(0xFF00E676),
            title: "1. Aim & Release",
            description:
                "Drag your finger on screen to aim the trajectory line. Release to launch all active balls in a continuous stream.",
          ),
          _buildGuideCard(
            icon: Icons.tag,
            iconColor: const Color(0xFF007AFF),
            title: "2. Brick Hit Counters",
            description:
                "Each brick shows a number representing the required hits to break it. Each ball hit decreases the counter by 1.",
          ),
          _buildGuideCard(
            icon: Icons.bolt,
            iconColor: const Color(0xFFFF9500),
            title: "3. Special Power-Ups",
            description:
                "• 💣 Bomb: Explodes 3x3 surrounding bricks.\n• ↔ / ↕ Laser: Destroys entire row or column.\n• ➕ Extra Ball: Permanently adds +1 ball to your pool.",
          ),
          _buildGuideCard(
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFFF3B30),
            title: "4. Game Over Condition",
            description:
                "After each turn, bricks move down 1 row. Do not let bricks reach the red bottom line!",
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: iconColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
