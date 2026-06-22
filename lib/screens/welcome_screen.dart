// screens/welcome_screen.dart
// Main landing screen

import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A0E1A), Color(0xFF0D1B2E), Color(0xFF071020)],
              ),
            ),
          ),
          CustomPaint(painter: _GridPainter()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF00C2CB), Color(0xFF0066FF)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00C2CB).withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.navigation, size: 44, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Indoor Navigator',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Offline · QR-powered · Step-by-step',
                    style: TextStyle(fontSize: 13, color: Colors.white38),
                  ),
                  const Spacer(flex: 2),
                  _HomeButton(
                    label: 'Record Track',
                    subtitle: 'Create a new navigation path',
                    icon: Icons.radio_button_checked,
                    gradient: const [Color(0xFF0066FF), Color(0xFF00A3FF)],
                    glowColor: const Color(0xFF0066FF),
                    onTap: () => Navigator.pushNamed(context, '/record'),
                  ),
                  const SizedBox(height: 14),
                  _HomeButton(
                    label: 'Go Live',
                    subtitle: 'Navigate to a saved location',
                    icon: Icons.near_me,
                    gradient: const [Color(0xFF00B96B), Color(0xFF00D68F)],
                    glowColor: const Color(0xFF00B96B),
                    onTap: () => Navigator.pushNamed(context, '/live'),
                  ),
                  const SizedBox(height: 14),
                  _HomeButton(
                    label: 'Recorded Places',
                    subtitle: 'View, share & manage saved points',
                    icon: Icons.place,
                    gradient: const [Color(0xFFBB4DFF), Color(0xFFE040FB)],
                    glowColor: const Color(0xFFBB4DFF),
                    onTap: () => Navigator.pushNamed(context, '/places'),
                  ),
                  const Spacer(flex: 1),
                  const Text(
                    'All data stored offline on your device',
                    style: TextStyle(fontSize: 11, color: Colors.white24),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final Color glowColor;
  final VoidCallback onTap;

  const _HomeButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.glowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: glowColor.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      )),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.75),
                      )),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white60, size: 22),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 0.8;
    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
