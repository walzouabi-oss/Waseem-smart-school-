import 'package:flutter/material.dart';

/// بطاقة ثلاثية الأبعاد: تميل بمنظور (perspective) مع حركة المؤشر أو اللمس،
/// مع ظل عميق ولمعة ضوئية تتحرك فوقها، وتدرّج لوني غني.
class TiltCard extends StatefulWidget {
  final List<Color> gradient;
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const TiltCard({
    super.key,
    required this.gradient,
    required this.child,
    this.onTap,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  // إزاحة المؤشر داخل البطاقة من -1 إلى 1
  double _dx = 0;
  double _dy = 0;
  bool _pressed = false;

  void _update(Offset localPosition, Size size) {
    setState(() {
      _dx = ((localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
      _dy = ((localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    });
  }

  void _reset() => setState(() {
        _dx = 0;
        _dy = 0;
        _pressed = false;
      });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 160);
        return MouseRegion(
          onHover: (event) => _update(event.localPosition, size),
          onExit: (_) => _reset(),
          child: GestureDetector(
            onTapDown: (details) {
              setState(() => _pressed = true);
              _update(details.localPosition, size);
            },
            onTapUp: (_) {
              _reset();
              widget.onTap?.call();
            },
            onTapCancel: _reset,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _pressed ? 0.97 : 1.0),
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              builder: (context, scale, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012) // منظور ثلاثي الأبعاد
                    ..rotateX(-_dy * 0.10)
                    ..rotateY(_dx * 0.10)
                    ..scale(scale),
                  child: child,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: widget.padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: widget.gradient,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.gradient.last.withValues(alpha: 0.45),
                      blurRadius: 24,
                      offset: Offset(-_dx * 8, 14 + _dy * 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Stack(
                  children: [
                    // لمعة ضوئية تتبع المؤشر
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            gradient: RadialGradient(
                              center: Alignment(_dx * 0.8, _dy * 0.8),
                              radius: 1.1,
                              colors: [
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    widget.child,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
