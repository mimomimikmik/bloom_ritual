import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';

class PickRitualsScreen extends StatelessWidget {
  const PickRitualsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFFCFAFE), // Putih dengan sedikit rona ungu
      body: Stack(
        children: [
          // Background pola simbol (Heart, Spade, Club, Diamond, Star)
          const Positioned.fill(
            child: CustomPaint(painter: SymbolPatternPainter()),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, size: 22),
                        onPressed: () => context.go('/'),
                        color: const Color(0xFF6D5D8C),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EBF5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Step 4 of 5',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6D5D8C),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/welcome'),
                        child: Text(
                          'Skip',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6D5D8C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7E6BB5), // Ungu aktif
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5DFEE), // Ungu pudar
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Title & Counter
                Consumer<BloomProvider>(
                  builder: (context, provider, _) {
                    final selectedCount = provider.selectedRitualIds.length;
                    return Column(
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          'Pick your rituals 🌿',
                          style: GoogleFonts.quicksand(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2D243B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            'Choose 1–5 rituals you need most. You can change them anytime later.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunitoSans(
                              fontSize: 14,
                              color: const Color(0xFF7A7186),
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Counter Pill (Warna Oranye/Peach)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0E5), // Oranye pucat
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.eco_rounded,
                                  size: 16, color: Color(0xFFD98B5B)),
                              const SizedBox(width: 6),
                              Text(
                                '$selectedCount of ${provider.rituals.length} selected',
                                style: GoogleFonts.quicksand(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD98B5B), // Teks oranye
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),

                // Ritual List
                Expanded(
                  child: Consumer<BloomProvider>(
                    builder: (context, provider, _) {
                      final allRituals = provider.rituals;
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 8),
                        itemCount: allRituals.length,
                        itemBuilder: (context, index) {
                          final ritual = allRituals[index];
                          final isSelected =
                              provider.selectedRitualIds.contains(ritual.id);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () =>
                                  provider.toggleRitualSelection(ritual.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  // Shadow sangat halus
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.025),
                                      offset: const Offset(0, 6),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: ritual.color.withOpacity(0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          ritual.emoji,
                                          style: const TextStyle(fontSize: 22),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ritual.name,
                                            style: GoogleFonts.quicksand(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF2D243B),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            ritual.description,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.nunitoSans(
                                              fontSize: 12,
                                              color: const Color(0xFF7A7186),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Checkmark Circle
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF7E6BB5)
                                            : const Color(0xFFF5F3F9),
                                        shape: BoxShape.circle,
                                        border: isSelected
                                            ? null
                                            : Border.all(
                                                color: const Color(0xFFE5DFEE),
                                                width: 1.5),
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check,
                                              color: Colors.white, size: 16)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Bottom CTA
                Consumer<BloomProvider>(
                  builder: (context, provider, _) {
                    final selectedCount = provider.selectedRitualIds.length;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: selectedCount > 0
                              ? () => context.go('/welcome')
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7E6BB5),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFE5DFEE),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Save & Continue ($selectedCount)',
                                style: GoogleFonts.quicksand(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// CustomPainter untuk menggambar pola Heart, Spade, Club, Diamond, Star
class SymbolPatternPainter extends CustomPainter {
  const SymbolPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE5DFEE)
          .withOpacity(0.5) // Warna ungu pudar transparan
      ..style = PaintingStyle.fill;

    // Kita gunakan TextPainter untuk menggambar simbol unicode agar rapi
    final symbols = ['♥', '♠', '♣', '♦', '✦'];
    final textStyle = TextStyle(
      color: const Color(0xFF9D88CA).withOpacity(0.15), // Warna ungu pastel
      fontSize: 20,
    );

    final random =
        Random(42); // Seed tetap agar pola tidak berubah-ubah saat di-scroll
    const double spacing = 60.0; // Jarak antar simbol

    for (double x = 0; x < size.width + spacing; x += spacing) {
      for (double y = 0; y < size.height + spacing; y += spacing) {
        // Acak posisi sedikit agar tidak terlihat seperti grid kaku
        final dx = x + random.nextDouble() * 40 - 20;
        final dy = y + random.nextDouble() * 40 - 20;

        // Acak simbol yang akan digambar
        final symbol = symbols[random.nextInt(symbols.length)];

        final textSpan = TextSpan(
          text: symbol,
          style: textStyle,
        );
        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();

        // Gambar teks ke canvas
        textPainter.paint(canvas, Offset(dx, dy));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
