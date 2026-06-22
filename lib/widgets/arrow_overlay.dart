// widgets/arrow_overlay.dart
// Displays directional arrow overlays on the camera preview

import 'package:flutter/material.dart';

class ArrowOverlay extends StatelessWidget {
  final String direction; // 'forward', 'left', 'right', 'none'
  final double distance;  // distance remaining in meters

  const ArrowOverlay({
    super.key,
    required this.direction,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Distance badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${distance.toStringAsFixed(1)} m',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Arrow icon
        if (direction != 'none') _buildArrow(),
        // Direction label
        if (direction != 'none') ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getLabel(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildArrow() {
    IconData icon;
    switch (direction) {
      case 'left':
        icon = Icons.arrow_back;
        break;
      case 'right':
        icon = Icons.arrow_forward;
        break;
      default:
        icon = Icons.arrow_upward;
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF1A73E8).withOpacity(0.85),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A73E8).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(icon, size: 60, color: Colors.white),
    );
  }

  String _getLabel() {
    switch (direction) {
      case 'left':
        return 'Turn Left';
      case 'right':
        return 'Turn Right';
      default:
        return 'Go Straight';
    }
  }
}
