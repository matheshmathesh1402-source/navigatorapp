// widgets/arrow_3d_widget.dart
//
// Renders the 3D navigation arrow.
// Strategy: Flutter CustomPainter draws a beautiful 3D-looking arrow
// with perspective projection, lighting, and smooth animated rotation.
// NO WebView, NO external packages — 100% reliable on all devices.

import 'dart:math' as math;
import 'package:flutter/material.dart';

class Arrow3DWidget extends StatefulWidget {
  final String direction; // 'forward' | 'left' | 'right' | 'backward' | 'none'
  final bool nearDestination;

  const Arrow3DWidget({
    super.key,
    required this.direction,
    this.nearDestination = false,
  });

  @override
  State<Arrow3DWidget> createState() => _Arrow3DWidgetState();
}

class _Arrow3DWidgetState extends State<Arrow3DWidget>
    with TickerProviderStateMixin {
  // Rotation animation (Y axis, radians)
  late AnimationController _rotCtrl;
  late Animation<double> _rotAnim;
  double _fromAngle = 0;
  double _toAngle = 0;

  // Float bob animation
  late AnimationController _bobCtrl;
  late Animation<double> _bobAnim;

  // Pulse for nearDestination
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    // Rotation: smooth 600ms tween between directions
    _rotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _rotAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _rotCtrl, curve: Curves.easeInOutCubic));
    _fromAngle = _dirToRad(widget.direction);
    _toAngle = _fromAngle;

    // Gentle float bob
    _bobCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _bobAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(CurvedAnimation(parent: _bobCtrl, curve: Curves.easeInOut));

    // Pulse glow
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(Arrow3DWidget old) {
    super.didUpdateWidget(old);
    if (old.direction != widget.direction) {
      // Get current interpolated angle as new start
      _fromAngle = _currentAngle;
      _toAngle = _dirToRad(widget.direction);
      _rotCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rotCtrl.dispose();
    _bobCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  double get _currentAngle {
    // Lerp shortest path between _fromAngle and _toAngle
    double diff = _toAngle - _fromAngle;
    while (diff > math.pi) diff -= math.pi * 2;
    while (diff < -math.pi) diff += math.pi * 2;
    return _fromAngle + diff * _rotAnim.value;
  }

  double _dirToRad(String dir) {
    switch (dir) {
      case 'right':
        return math.pi / 2;
      case 'backward':
        return math.pi;
      case 'left':
        return -math.pi / 2;
      default:
        return 0; // forward
    }
  }

  Color _glowColor(String dir) {
    switch (dir) {
      case 'left':
        return const Color(0xFF4488FF);
      case 'right':
        return const Color(0xFF00DD88);
      case 'backward':
        return const Color(0xFFFF6B35);
      default:
        return const Color(0xFF00C2CB);
    }
  }

  String _label(String dir) {
    switch (dir) {
      case 'left':
        return '◀  TURN LEFT';
      case 'right':
        return '▶  TURN RIGHT';
      case 'backward':
        return '▼  TURN AROUND';
      default:
        return '▲  GO STRAIGHT';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.direction == 'none' || widget.direction == 'arrived') {
      return const SizedBox.shrink();
    }

    final glow = _glowColor(widget.direction);
    final label = _label(widget.direction);

    return AnimatedBuilder(
      animation: Listenable.merge([_rotAnim, _bobAnim, _pulseAnim]),
      builder: (_, __) {
        final angle = _currentAngle;
        final bob = _bobAnim.value;
        final pulse = widget.nearDestination ? _pulseAnim.value : 1.0;

        return Transform.scale(
          scale: pulse,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── 3D Arrow painted with CustomPainter ────────────
              Transform.translate(
                offset: Offset(0, bob),
                child: SizedBox(
                  width: 180,
                  height: 180,
                  child: CustomPaint(
                    painter: _Arrow3DPainter(
                      angle: angle,
                      color: glow,
                      nearDestination: widget.nearDestination,
                      pulseValue: _pulseAnim.value,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // ── Direction label pill ─────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: glow,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: glow.withOpacity(0.55),
                      blurRadius: 18,
                      spreadRadius: 2,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
// 3D Arrow Painter — perspective-projected extruded arrow with lighting
// ══════════════════════════════════════════════════════════════════════
class _Arrow3DPainter extends CustomPainter {
  final double angle; // Y-axis rotation in radians
  final Color color;
  final bool nearDestination;
  final double pulseValue;

  _Arrow3DPainter({
    required this.angle,
    required this.color,
    required this.nearDestination,
    required this.pulseValue,
  });

  // ── 3D Vertex definition (X, Y, Z) — arrow points in +Z (forward) ──
  // Built once and rotated per frame
  static const double W = 0.15; // shaft half-width
  static const double H = 0.15; // shaft half-height
  static const double SZ = 0.65; // shaft length (tail)
  static const double AW = 0.42; // arrowhead half-width
  static const double AH = 0.32; // arrowhead half-height
  static const double AL = 0.65; // arrowhead length

  // Vertices: [x, y, z]
  // Shaft — 8 corners of a box from z=-SZ to z=0
  static final List<List<double>> _verts = [
    // Shaft back face  (z=-SZ)
    [-W, -H, -SZ], [W, -H, -SZ], [W, H, -SZ], [-W, H, -SZ],
    // Shaft front face (z=0)
    [-W, -H, 0], [W, -H, 0], [W, H, 0], [-W, H, 0],
    // Arrowhead base   (z=0, wider)
    [-AW, -AH, 0], [AW, -AH, 0], [AW, AH, 0], [-AW, AH, 0],
    // Arrowhead tip    (z=AL)
    [0, 0, AL],
  ];

  // Faces: [vertex indices, normal vector]
  static final List<Map<String, dynamic>> _faces = [
    // Shaft
    {
      'v': [0, 1, 2, 3],
      'n': [0.0, 0.0, -1.0],
    }, // back
    {
      'v': [7, 6, 5, 4],
      'n': [0.0, 0.0, 1.0],
    }, // front (connects to head)
    {
      'v': [0, 4, 5, 1],
      'n': [0.0, -1.0, 0.0],
    }, // bottom
    {
      'v': [3, 2, 6, 7],
      'n': [0.0, 1.0, 0.0],
    }, // top
    {
      'v': [0, 3, 7, 4],
      'n': [-1.0, 0.0, 0.0],
    }, // left
    {
      'v': [1, 5, 6, 2],
      'n': [1.0, 0.0, 0.0],
    }, // right
    // Arrowhead
    {
      'v': [8, 9, 10, 11],
      'n': [0.0, 0.0, -1.0],
    }, // arrowhead back
    {
      'v': [8, 12, 9],
      'n': [0.0, -0.6, 0.8],
    }, // arrowhead bottom-left
    {
      'v': [9, 12, 10],
      'n': [0.8, 0.0, 0.6],
    }, // arrowhead right
    {
      'v': [10, 12, 11],
      'n': [0.0, 0.8, 0.6],
    }, // arrowhead top
    {
      'v': [11, 12, 8],
      'n': [-0.8, 0.0, 0.6],
    }, // arrowhead left
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width * 0.70; // projection scale

    // ── Rotate vertices: Y axis (direction) + X tilt (tip upward) ────
    final c = math.cos(angle);
    final s = math.sin(angle);
    // X rotation of -90° tips the +Z arrow tip to point UP on screen.
    // Then a small extra X tilt (~20°) gives a nice 3D viewing angle.
    const double xTilt = -math.pi / 2 + 0.35; // -90° + 20° view tilt
    final cx2 = math.cos(xTilt);
    final sx2 = math.sin(xTilt);

    List<List<double>> rotated =
        _verts.map((v) {
          // Step 1: Y rotation (direction: forward/left/right/backward)
          final rx = v[0] * c + v[2] * s;
          final ry0 = v[1];
          final rz0 = -v[0] * s + v[2] * c;
          // Step 2: X rotation (tip +Z → points up on screen)
          final ry = ry0 * cx2 - rz0 * sx2;
          final rz = ry0 * sx2 + rz0 * cx2;
          return [rx, ry, rz];
        }).toList();

    // ── Perspective projection ──────────────────────────────────────
    // Camera at z=3, fov projection
    const double camZ = 3.2;
    List<Offset> proj =
        rotated.map((v) {
          final fac = camZ / (camZ - v[2]);
          final px = cx + v[0] * scale * fac;
          // slight upward tilt: subtract y, +0.1 y-offset to raise arrow
          final py = cy - (v[1] - 0.08) * scale * fac;
          return Offset(px, py);
        }).toList();

    // ── Sort faces back-to-front (painter's algorithm) ──────────────
    List<Map<String, dynamic>> sortedFaces = List.from(_faces);
    sortedFaces.sort((a, b) {
      final za =
          (a['v'] as List<int>)
              .map((i) => rotated[i][2])
              .reduce((x, y) => x + y) /
          (a['v'] as List<int>).length;
      final zb =
          (b['v'] as List<int>)
              .map((i) => rotated[i][2])
              .reduce((x, y) => x + y) /
          (b['v'] as List<int>).length;
      return za.compareTo(zb); // back first
    });

    // ── Light direction (key + fill) ───────────────────────────────
    final lightKey = _normalize([0.5, 0.8, 0.6]);
    final lightFill = _normalize([-0.6, 0.2, 0.4]);

    // ── Draw glow halo behind arrow ─────────────────────────────────
    final glowRadius = size.width * 0.48;
    final glowPaint =
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withOpacity(nearDestination ? 0.42 * pulseValue : 0.22),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: glowRadius),
          );
    canvas.drawCircle(Offset(cx, cy), glowRadius, glowPaint);

    // ── Draw each face ───────────────────────────────────────────────
    for (final face in sortedFaces) {
      final vIdx = face['v'] as List<int>;
      final norm = face['n'] as List<double>;

      // Rotate normal: same Y + X rotations as vertices
      final rnx = norm[0] * c + norm[2] * s;
      final rny0 = norm[1];
      final rnz0 = -norm[0] * s + norm[2] * c;
      final rn = [rnx, rny0 * cx2 - rnz0 * sx2, rny0 * sx2 + rnz0 * cx2];

      // Back-face culling
      if (rn[2] < 0) continue; // skip faces pointing away (rough cull)

      // Lighting
      final diffKey = math.max(0.0, _dot(rn, lightKey) * 0.65);
      final diffFill = math.max(0.0, _dot(rn, lightFill) * 0.20);
      final ambient = 0.28;
      final lit = (ambient + diffKey + diffFill).clamp(0.0, 1.0);

      // Rim glow on front faces
      final rim = math.max(0.0, rn[2]) * 0.18;

      // Build face path
      final path = Path();
      bool first = true;
      for (final i in vIdx) {
        if (first) {
          path.moveTo(proj[i].dx, proj[i].dy);
          first = false;
        } else
          path.lineTo(proj[i].dx, proj[i].dy);
      }
      path.close();

      // Face color
      final faceColor =
          Color.lerp(
            Color.fromARGB(
              255,
              (color.red * lit + rim * 60).clamp(0, 255).toInt(),
              (color.green * lit + rim * 80).clamp(0, 255).toInt(),
              (color.blue * lit + rim * 80).clamp(0, 255).toInt(),
            ),
            Colors.white,
            rim,
          )!;

      // Fill
      canvas.drawPath(
        path,
        Paint()
          ..color = faceColor
          ..style = PaintingStyle.fill,
      );

      // Edge outline (subtle)
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withOpacity(0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    // ── Specular highlight on tip ───────────────────────────────────
    final tipProj = proj[12];
    canvas.drawCircle(
      tipProj.translate(-4, -4),
      5,
      Paint()
        ..color = Colors.white.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  static List<double> _normalize(List<double> v) {
    final len = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    return [v[0] / len, v[1] / len, v[2] / len];
  }

  static double _dot(List<double> a, List<double> b) =>
      a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

  @override
  bool shouldRepaint(_Arrow3DPainter old) =>
      old.angle != angle ||
      old.color != color ||
      old.nearDestination != nearDestination ||
      old.pulseValue != pulseValue;
}
