import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'tag': 'Gentle Beginnings',
      'tagIcon': Icons.eco,
      'title': 'Welcome, Gorgeous.',
      'subtitle':
          'Your daily 5-minute me-time sanctuary. Soft, slow, and truly yours.',
      'badge1': '✨',
      'badge2': '🌸',
      'imageAsset': 'assets/images/hero_blossom.png',
    },
    {
      'tag': 'Guilt-Free Slowness',
      'tagIcon': Icons.spa,
      'title': 'Not a task. Pure me-time.',
      'subtitle':
          'Take five mindful minutes for yourself — not for your checklist, not for anyone else.',
      'badge1': '☕',
      'badge2': '💖',
      'imageAsset': 'assets/images/hero_matcha.png',
    },
    {
      'tag': 'Tomorrow Morning',
      'tagIcon': Icons.wb_sunny,
      'title': 'Bloom one petal at a time.',
      'subtitle':
          'Pick the soft rituals you need most, wake up gently, and watch yourself glow.',
      'badge1': '🌱',
      'badge2': '✨',
      'imageAsset': 'assets/images/hero_terrarium.png',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/pick-rituals');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Panoramic Dreamscape Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.png',
              fit: BoxFit.cover,
            ),
          ),
          // Soft ambient overlay
          Positioned.fill(
            child: Container(
              color: AppColors.background.withOpacity(0.55),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Progress Stepper Pills
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: List.generate(3, (index) {
                      final isActive = index == _currentPage;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.secondaryContainer
                                : AppColors.surfaceContainerHighest
                                    .withOpacity(0.85),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.8),
                                offset: const Offset(0, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Carousel Slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 12),
                              // Claymorphic Squircle Hero Visual with Real 3D Stitch Art
                              Center(
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    // Clay Cushion
                                    Container(
                                      width: 250,
                                      height: 250,
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceContainerLow
                                            .withOpacity(0.85),
                                        borderRadius: BorderRadius.circular(44),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.white.withOpacity(0.95),
                                            offset: const Offset(2, 2),
                                            blurRadius: 6,
                                          ),
                                          BoxShadow(
                                            color: const Color(0xFF9D88CA)
                                                .withOpacity(0.22),
                                            offset: const Offset(-3, -3),
                                            blurRadius: 6,
                                          ),
                                          BoxShadow(
                                            color: const Color(0xFF675492)
                                                .withOpacity(0.22),
                                            offset: const Offset(0, 14),
                                            blurRadius: 28,
                                            spreadRadius: -2,
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(44),
                                        child: Image.asset(
                                          slide['imageAsset'],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),

                                    // Floating Top-Right Badge
                                    Positioned(
                                      top: -8,
                                      right: -8,
                                      child: Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: AppColors.secondaryFixed,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.white.withOpacity(0.9),
                                              offset: const Offset(1, 1),
                                              blurRadius: 3,
                                            ),
                                            BoxShadow(
                                              color: AppColors.secondary
                                                  .withOpacity(0.2),
                                              offset: const Offset(0, 3),
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            slide['badge1'],
                                            style:
                                                const TextStyle(fontSize: 18),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Floating Bottom-Left Badge
                                    Positioned(
                                      bottom: -8,
                                      left: -8,
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: AppColors.tertiaryContainer
                                              .withOpacity(0.3),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.white.withOpacity(0.9),
                                              offset: const Offset(1, 1),
                                              blurRadius: 3,
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            slide['badge2'],
                                            style:
                                                const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 32),

                              // Tag Chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHigh
                                      .withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.8),
                                      offset: const Offset(1, 1),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(slide['tagIcon'] as IconData,
                                        size: 14, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      slide['tag'],
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Heading
                              Text(
                                slide['title'],
                                textAlign: TextAlign.center,
                                style: GoogleFonts.quicksand(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                  letterSpacing: -0.5,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Subtitle
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  slide['subtitle'],
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 15,
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Navigation Actions
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shadowColor: AppColors.primary.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentPage == _slides.length - 1
                                    ? 'Start My Rituals 🌸'
                                    : 'Next 🌸',
                                style: GoogleFonts.quicksand(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_currentPage < _slides.length - 1)
                        TextButton(
                          onPressed: () => context.go('/pick-rituals'),
                          child: Text(
                            'Skip to rituals',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
