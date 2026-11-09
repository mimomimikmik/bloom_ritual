import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  State<ConfettiOverlay> createState() => ConfettiOverlayState();
}

class ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ConfettiParticle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500))
      ..addListener(() {
        setState(() {});
      });
  }

  void trigger() {
    _particles.clear();
    for (int i = 0; i < 60; i++) {
      _particles.add(ConfettiParticle(
        color: [
          const Color(0xFFB8A9D9),
          const Color(0xFFFFB38E),
          const Color(0xFF90C9B5),
          const Color(0xFFF7A8B8),
          const Color(0xFFFDE047),
          const Color(0xFFEADDFF),
        ][_random.nextInt(6)],
        x: _random.nextDouble(),
        y: _random.nextDouble() * 0.4 + 0.3,
        angle: _random.nextDouble() * 2 * pi,
        velocity: _random.nextDouble() * 3 + 2,
        size: _random.nextDouble() * 6 + 4,
      ));
    }
    _controller.forward(from: 0).then((_) {
      if (mounted) _particles.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: ConfettiPainter(
            particles: _particles, animationValue: _controller.value),
        size: MediaQuery.of(context).size,
      ),
    );
  }
}

class ConfettiParticle {
  final Color color;
  final double x, y, angle, velocity, size;
  ConfettiParticle(
      {required this.color,
      required this.x,
      required this.y,
      required this.angle,
      required this.velocity,
      required this.size});
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double animationValue;
  ConfettiPainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var particle in particles) {
      final progress = animationValue;
      if (progress > 1.0) continue;

      final dx = particle.x * size.width +
          cos(particle.angle) * particle.velocity * progress * 150;
      final dy = particle.y * size.height +
          sin(particle.angle) * particle.velocity * progress * 150 +
          (progress * progress * 300);
      final opacity = (1.0 - progress).clamp(0.0, 1.0);

      paint.color = particle.color.withOpacity(opacity);
      canvas.drawCircle(Offset(dx, dy), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
