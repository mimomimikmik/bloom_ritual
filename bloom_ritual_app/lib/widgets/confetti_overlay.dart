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
        // Warna tidak digunakan lagi karena kita memakai emoji,
        // tapi dibiarkan agar tidak error
        color: Colors.pink,
        x: _random.nextDouble(),
        y: _random.nextDouble() * 0.4 + 0.3,
        angle: _random.nextDouble() * 2 * pi,
        velocity: _random.nextDouble() * 3 + 2,
        size: _random.nextDouble() * 10 + 14, // Ukuran emoji (14-24)
      ));
    }
    _controller.forward(from: 0).then((_) {
      if (mounted) setState(() => _particles.clear());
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

  // Daftar emoji bunga dan bintang
  final List<String> _flowers = ['🌸', '🌺', '🌼', '🍃', '🌟', '✨'];

  ConfettiPainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final progress = animationValue;
      if (progress > 1.0) continue;

      // Logika pergerakan (fisika parabola) tetap sama
      final dx = particle.x * size.width +
          cos(particle.angle) * particle.velocity * progress * 150;
      final dy = particle.y * size.height +
          sin(particle.angle) * particle.velocity * progress * 150 +
          (progress * progress * 300);

      final opacity = (1.0 - progress).clamp(0.0, 1.0);

      // Pilih emoji secara acak (menggunakan ukuran partikel sebagai seed acak)
      final emojiIndex = (particle.size * 100).toInt() % _flowers.length;
      final emoji = _flowers[emojiIndex];

      // Gambar Emoji menggunakan TextPainter
      final textSpan = TextSpan(
        text: emoji,
        style: TextStyle(
          fontSize: particle.size, // Ukuran emoji
          color: Colors.white.withOpacity(opacity), // Efek memudar
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      // Gambar tepat di tengah koordinat partikel
      textPainter.paint(canvas,
          Offset(dx - textPainter.width / 2, dy - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
