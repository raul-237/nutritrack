import 'package:flutter/material.dart';
import '../theme.dart';

class AppBackground extends StatefulWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final CurvedAnimation _curved;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _curved = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _curved.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: AppColors.background),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _curved,
            builder: (_, _) => CustomPaint(
              painter: _OrbsPainter(_curved.value),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        CustomPaint(
          painter: DotGridPainter(),
          child: const SizedBox.expand(),
        ),
        RepaintBoundary(child: widget.child),
      ],
    );
  }
}

// ── Orb painter ───────────────────────────────────────────────────────────────
// Draws orbs directly on canvas — no widget tree rebuild per frame.

class _OrbsPainter extends CustomPainter {
  final double t;
  const _OrbsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Orb 1 – teal, top-left (was: size 300, top=-80+24t, left=-60+16t)
    _draw(canvas,
        center: Offset(90 + 16 * t, 70 + 24 * t),
        radius: 150,
        color: const Color(0xFF3FD9A0),
        alpha: 0.12);
    // Orb 2 – amber, bottom-right (was: size 240, bottom=-60-20t, right=-40+20t)
    _draw(canvas,
        center: Offset(size.width - 80 - 20 * t, size.height - 60 + 20 * t),
        radius: 120,
        color: const Color(0xFFF09058),
        alpha: 0.08);
    // Orb 3 – blue, mid-right (was: size 160, top=h*0.4+30t, right=30-16t)
    _draw(canvas,
        center: Offset(
            size.width - 110 + 16 * t, size.height * 0.4 + 80 + 30 * t),
        radius: 80,
        color: const Color(0xFF4A90D9),
        alpha: 0.06);
  }

  void _draw(Canvas canvas,
      {required Offset center,
      required double radius,
      required Color color,
      required double alpha}) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_OrbsPainter old) => old.t != t;
}

// ── Dot grid painter ──────────────────────────────────────────────────────────

class DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.028)
      ..style = PaintingStyle.fill;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
