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

  void trigger({Offset origin = const Offset(0.5, 0.8)}) {
    _particles.clear();
    for (int i = 0; i < 45; i++) {
      // 1. Sudut Muncrat (Burst): Mengarah ke atas (range 180° - 360°)
      // -pi adalah kiri, 0 adalah kanan, -pi/2 adalah lurus ke atas.
      final angle = -pi + (_random.nextDouble() * pi);

      _particles.add(ConfettiParticle(
        // 2. Pilih emoji secara ACak murni saat partikel dibuat
        emoji: ['🌸', '🌺', '🌼', '🍃', '🌟', '✨'][_random.nextInt(6)],
        x: origin.dx,
        y: origin.dy,
        angle: angle,
        // 3. Kecepatan Muncrat: Sangat cepat di awal
        velocity: _random.nextDouble() * 1.5 + 1.0,
        size: _random.nextDouble() * 12 + 14, // Ukuran 14-26
        rotation: _random.nextDouble() * 2 * pi,
        rotationSpeed: (_random.nextDouble() - 0.5) * 0.3,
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
  final String emoji; // Emoji disimpan di sini agar tidak berubah-ubah
  final double x, y, angle, velocity, size, rotation, rotationSpeed;

  ConfettiParticle({
    required this.emoji,
    required this.x,
    required this.y,
    required this.angle,
    required this.velocity,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double animationValue;

  ConfettiPainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final progress = animationValue;
      if (progress > 1.0) continue;

      // --- FISIKA GERAK PARABOLA ---

      // X bergerak linear berdasarkan kecepatan dan sudut
      final dx = particle.x * size.width +
          (cos(particle.angle) * particle.velocity * progress * 300);

      // Y dilempar ke atas (negatif), lalu ditarik gravitasi (positif) yang kuat
      final vy = sin(particle.angle) * particle.velocity * progress * 300;
      final gravity = progress * progress * 1000; // Tarikan ke bawah dipercepat
      final dy = particle.y * size.height + vy + gravity;

      // Fade out cepat di paruh akhir animasi
      final opacity = (1.0 - (progress * 1.8)).clamp(0.0, 1.0);

      // Ukuran emoji mengecil seiring jatuh (efek 3D)
      final currentSize = particle.size * (1.0 - (progress * 0.4));

      canvas.save();
      canvas.translate(dx, dy);
      canvas
          .rotate(particle.rotation + (particle.rotationSpeed * progress * 10));

      final textSpan = TextSpan(
        text: particle.emoji,
        style: TextStyle(
          fontSize: currentSize,
          color: Colors.white.withOpacity(opacity),
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      textPainter.paint(
          canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
