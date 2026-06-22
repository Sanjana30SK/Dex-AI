import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class AnimatedLogoCenter extends StatefulWidget {
  final double size;

  const AnimatedLogoCenter({super.key, this.size = 100.0});

  @override
  State<AnimatedLogoCenter> createState() => _AnimatedLogoCenterState();
}

class _AnimatedLogoCenterState extends State<AnimatedLogoCenter>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    // Rotation animation runs continuously
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // Pulse animation (breathing effect)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onHover(bool hover) {
    setState(() {
      _isHovered = hover;
    });
    if (hover) {
      // Accelerate rotation slightly when hovered
      _rotationController
          .animateTo(
            _rotationController.value + 0.2,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          )
          .then((_) {
            if (mounted && _isHovered) {
              _rotationController.duration = const Duration(seconds: 6);
              _rotationController.repeat();
            }
          });
    } else {
      // Return to normal speed
      _rotationController.duration = const Duration(seconds: 12);
      _rotationController.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double outerBoundary = widget.size * 1.8;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          // Double-pulse effect when tapped
          _pulseController.forward(from: 0.0);
        },
        child: SizedBox(
          width: outerBoundary,
          height: outerBoundary,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Pulsing Background Glow (Breathing Halo)
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Container(
                    width: widget.size * 1.45 * _pulseAnimation.value,
                    height: widget.size * 1.45 * _pulseAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          DexTheme.accentCyan.withValues(
                            alpha: 0.12 * (_isHovered ? 1.5 : 1.0),
                          ),
                          DexTheme.accentViolet.withValues(alpha: 0.04),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  );
                },
              ),

              // 2. Custom Painted Orbiting Rings & Particles
              AnimatedBuilder(
                animation: _rotationController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(outerBoundary, outerBoundary),
                    painter: OrbitPainter(
                      rotationAngle: _rotationController.value * 2 * math.pi,
                      isHovered: _isHovered,
                      logoSize: widget.size,
                    ),
                  );
                },
              ),

              // 3. Central spacer (floating bounce animation remains active, but logo is removed)
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      0,
                      -4 * math.sin(_pulseController.value * 2 * math.pi),
                    ),
                    child: SizedBox(width: widget.size, height: widget.size),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrbitPainter extends CustomPainter {
  final double rotationAngle;
  final bool isHovered;
  final double logoSize;

  OrbitPainter({
    required this.rotationAngle,
    required this.isHovered,
    required this.logoSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Rings dimensions
    final r1 = logoSize * 0.55; // Inner ring
    final r2 = logoSize * 0.82; // Outer ring

    // 1. Draw Inner Ring (Clockwise Rotation)
    final ring1Paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = SweepGradient(
        colors: [
          DexTheme.accentCyan.withValues(alpha: 0.6),
          DexTheme.accentCyan.withValues(alpha: 0.1),
          DexTheme.accentCyan.withValues(alpha: 0.6),
        ],
        transform: GradientRotation(rotationAngle),
      ).createShader(Rect.fromCircle(center: center, radius: r1));

    canvas.drawCircle(center, r1, ring1Paint);

    // 2. Draw Outer Ring (Counter-Clockwise Rotation)
    final ring2Paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = SweepGradient(
        colors: [
          DexTheme.accentViolet.withValues(alpha: 0.1),
          DexTheme.accentViolet.withValues(alpha: 0.7),
          DexTheme.accentViolet.withValues(alpha: 0.1),
        ],
        transform: GradientRotation(-rotationAngle * 1.5),
      ).createShader(Rect.fromCircle(center: center, radius: r2));

    canvas.drawCircle(center, r2, ring2Paint);

    // 3. Draw Inner Ring Particles (Clockwise)
    final particlePaint = Paint()..style = PaintingStyle.fill;

    // Draw 3 particles along the inner ring
    const numParticles = 3;
    for (int i = 0; i < numParticles; i++) {
      final double angle = rotationAngle + (i * 2 * math.pi / numParticles);
      final double px = center.dx + r1 * math.cos(angle);
      final double py = center.dy + r1 * math.sin(angle);

      // Glow effect for particle
      particlePaint.color = DexTheme.accentCyan.withValues(alpha: 0.3);
      canvas.drawCircle(Offset(px, py), isHovered ? 6.0 : 4.0, particlePaint);

      particlePaint.color = DexTheme.textHigh;
      canvas.drawCircle(Offset(px, py), isHovered ? 3.5 : 2.0, particlePaint);
    }

    // 4. Draw Outer Ring Particles (Counter-Clockwise, fast speed)
    const numOuterParticles = 4;
    for (int i = 0; i < numOuterParticles; i++) {
      final double angle =
          -rotationAngle * 1.5 +
          (i * 2 * math.pi / numOuterParticles) +
          (math.pi / 4);
      final double px = center.dx + r2 * math.cos(angle);
      final double py = center.dy + r2 * math.sin(angle);

      // Glow effect for particle
      particlePaint.color = DexTheme.accentViolet.withValues(alpha: 0.35);
      canvas.drawCircle(Offset(px, py), isHovered ? 7.0 : 5.0, particlePaint);

      particlePaint.color = DexTheme.accentCyan;
      canvas.drawCircle(Offset(px, py), isHovered ? 4.0 : 2.5, particlePaint);
    }

    // 5. Draw Orbiting Ring Dashes manually if not hovered
    if (!isHovered) {
      final dashPaint = Paint()
        ..color = DexTheme.accentCyan.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Draw static orbiting grid dots
      for (int i = 0; i < 24; i++) {
        final double angle = (i * 2 * math.pi / 24);
        final double px = center.dx + (r2 + 10) * math.cos(angle);
        final double py = center.dy + (r2 + 10) * math.sin(angle);
        canvas.drawCircle(Offset(px, py), 1, dashPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant OrbitPainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle ||
        oldDelegate.isHovered != isHovered;
  }
}
