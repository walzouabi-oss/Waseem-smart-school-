import 'dart:math' as math;

import 'package:flutter/material.dart';

/// خلفية حية: تدرّج عميق مع فقاعات وأشكال عائمة تتحرك ببطء
/// لإعطاء إحساس بالعمق ثلاثي الأبعاد خلف المحتوى.
class FloatingBackground extends StatefulWidget {
  final Widget child;

  const FloatingBackground({super.key, required this.child});

  @override
  State<FloatingBackground> createState() => _FloatingBackgroundState();
}

class _FloatingBackgroundState extends State<FloatingBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF141433), Color(0xFF1D1B4B), Color(0xFF0E2A47)],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _FloatingShapesPainter(_controller.value),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _Shape {
  final double x; // 0..1
  final double y; // 0..1
  final double radius;
  final Color color;
  final double speed;
  final double phase;
  final bool isRing;

  const _Shape(this.x, this.y, this.radius, this.color, this.speed, this.phase,
      this.isRing);
}

const _shapes = <_Shape>[
  _Shape(0.12, 0.18, 90, Color(0xFF5B4BDB), 1.0, 0.0, false),
  _Shape(0.88, 0.12, 70, Color(0xFF00B4DB), 0.8, 1.4, false),
  _Shape(0.78, 0.55, 110, Color(0xFF8E2DE2), 0.6, 2.6, false),
  _Shape(0.08, 0.72, 80, Color(0xFF00C9A7), 0.9, 3.9, false),
  _Shape(0.45, 0.90, 60, Color(0xFFFF6B9D), 1.1, 5.1, false),
  _Shape(0.30, 0.40, 26, Color(0xFFFFC93C), 1.3, 0.7, true),
  _Shape(0.66, 0.30, 18, Color(0xFF4DD0E1), 1.5, 2.2, true),
  _Shape(0.20, 0.88, 20, Color(0xFFBA68C8), 1.2, 4.4, true),
  _Shape(0.92, 0.82, 30, Color(0xFFFF8A65), 1.0, 1.1, true),
];

class _FloatingShapesPainter extends CustomPainter {
  final double t; // 0..1

  _FloatingShapesPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final shape in _shapes) {
      final wave = math.sin((t * shape.speed + shape.phase) * 2 * math.pi);
      final drift = math.cos((t * shape.speed * 0.7 + shape.phase) * 2 * math.pi);
      final center = Offset(
        shape.x * size.width + drift * 14,
        shape.y * size.height + wave * 22,
      );
      if (shape.isRing) {
        final paint = Paint()
          ..color = shape.color.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawCircle(center, shape.radius, paint);
      } else {
        final rect = Rect.fromCircle(center: center, radius: shape.radius);
        final paint = Paint()
          ..shader = RadialGradient(
            colors: [
              shape.color.withValues(alpha: 0.38),
              shape.color.withValues(alpha: 0),
            ],
          ).createShader(rect);
        canvas.drawCircle(center, shape.radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FloatingShapesPainter oldDelegate) => oldDelegate.t != t;
}
