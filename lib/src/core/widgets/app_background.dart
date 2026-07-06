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
    final c = AppColors.of(context);
    return Stack(
      children: [
        Container(color: c.background),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _curved,
            builder: (_, _) => CustomPaint(
              painter: _OrbsPainter(_curved.value, c.isDark),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        CustomPaint(
          painter: DotGridPainter(c.isDark),
          child: const SizedBox.expand(),
        ),
        RepaintBoundary(child: widget.child),
      ],
    );
  }
}

// ── Orb painter ───────────────────────────────────────────────────────────────
class _OrbsPainter extends CustomPainter {
  final double t;
  final bool isDark;
  const _OrbsPainter(this.t, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = isDark ? 0.12 : 0.08;
    _draw(canvas,
        center: Offset(90 + 16 * t, 70 + 24 * t),
        radius: 150,
        color: const Color(0xFF3FD9A0),
        alpha: alpha);
    _draw(canvas,
        center: Offset(size.width - 80 - 20 * t, size.height - 60 + 20 * t),
        radius: 120,
        color: const Color(0xFFF09058),
        alpha: isDark ? 0.08 : 0.06);
    _draw(canvas,
        center: Offset(
            size.width - 110 + 16 * t, size.height * 0.4 + 80 + 30 * t),
        radius: 80,
        color: const Color(0xFF4A90D9),
        alpha: isDark ? 0.06 : 0.04);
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
  bool shouldRepaint(_OrbsPainter old) => old.t != t || old.isDark != isDark;
}

// ── Dot grid painter ──────────────────────────────────────────────────────────
class DotGridPainter extends CustomPainter {
  final bool isDark;
  const DotGridPainter(this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.black)
          .withValues(alpha: isDark ? 0.028 : 0.04)
      ..style = PaintingStyle.fill;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter old) => old.isDark != isDark;
}
