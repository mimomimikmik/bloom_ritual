import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/clay_card.dart';
import '../../widgets/confetti_overlay.dart';
import '../../services/preferences_service.dart'; // Sesuaikan jika pakai solusi onboarding

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late TextEditingController _nameController;
  final GlobalKey<ConfettiOverlayState> _confettiKey =
      GlobalKey<ConfettiOverlayState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Tania');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleStartRituals(BuildContext context) async {
    // 1. Trigger ledakan confetti bunga
    _confettiKey.currentState?.trigger();

    // 2. (Opsional) Tandai onboarding selesai jika kamu pakai shared_preferences
    await PreferencesService.setOnboardingCompleted();

    // 3. Beri jeda sedikit agar animasi confetti terlihat sebelum pindah layar
    await Future.delayed(const Duration(milliseconds: 600));

    if (context.mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Panoramic Dreamscape Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/sanctuary_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.background),
            ),
          ),
          Positioned.fill(
            child: Container(
              color: AppColors.background.withOpacity(0.55),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              // <-- TAMBAHKAN INI
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    // Top Step 5 of 5
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 20),
                          onPressed: () => context.go('/pick-rituals'),
                          color: AppColors.primary,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.all(10),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color:
                                AppColors.surfaceContainerHigh.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_awesome,
                                  size: 14, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Step 5 of 5',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),

                    const SizedBox(
                        height: 40), // <-- GANTI Spacer(flex: 1) JADI SizedBox

                    // Hero Title
                    Text(
                      "What's your nickname?",
                      style: GoogleFonts.quicksand(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "I'll call you by this name every morning.",
                      style: GoogleFonts.nunitoSans(
                        fontSize: 15,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Nickname Input Box
                    ClayCard(
                      padding: const EdgeInsets.all(16),
                      color: Colors.white.withOpacity(0.95),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR MORNING COMPANION CALLS YOU',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Text('🌸', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _nameController,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                  onChanged: (val) => setState(() {}),
                                ),
                              ),
                              const Icon(Icons.edit_note_rounded,
                                  color: AppColors.primary, size: 24),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Mochi Guide Card
                    ClayCard(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.surfaceContainerLow.withOpacity(0.9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('🌱', style: TextStyle(fontSize: 24)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Mochi Guide',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '· Just now',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 11,
                                        color: AppColors.outline,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 13,
                                      color: AppColors.onSurface,
                                      height: 1.4,
                                    ),
                                    children: [
                                      const TextSpan(
                                          text: '🌸 Nice to meet you, '),
                                      TextSpan(
                                        text: _nameController.text.isEmpty
                                            ? 'Tania'
                                            : _nameController.text,
                                        style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            "! We're going to create magical, gentle mornings together.",
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Morning Trio Pills
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MorningPill(emoji: '☀️', label: 'Gentle Dawn'),
                        const SizedBox(width: 8),
                        _MorningPill(emoji: '☕', label: 'Sip Warmth'),
                        const SizedBox(width: 8),
                        _MorningPill(emoji: '🧘', label: 'Breathe Deep'),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Subtle Lock Text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_outline_rounded,
                            size: 13, color: AppColors.outline),
                        const SizedBox(width: 6),
                        Text(
                          'You can change your nickname anytime in settings',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 11,
                            color: AppColors.outline,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 40), // <-- GANTI Spacer(flex: 2) JADI SizedBox

                    // Start My Rituals CTA dengan Animasi Pulse
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => _handleStartRituals(context),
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
                              'Start My Rituals',
                              style: GoogleFonts.quicksand(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Animasi bunga berdenyut di dalam tombol
                            const Text('🌸', style: TextStyle(fontSize: 20))
                                .animate(
                                    onPlay: (controller) => controller.repeat())
                                .shimmer(duration: 1200.ms, color: Colors.white)
                                .scale(
                                    begin: const Offset(1, 1),
                                    end: const Offset(1.2, 1.2),
                                    duration: 800.ms,
                                    curve: Curves.easeInOut)
                                .then()
                                .scale(
                                    begin: const Offset(1.2, 1.2),
                                    end: const Offset(1, 1),
                                    duration: 800.ms,
                                    curve: Curves.easeInOut),
                          ],
                        ),
                      ),
                    ).animate().shake(
                        delay: 1.seconds,
                        duration: 500.ms), // Efek goyang ringan di tombol

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          // TAMBAHKAN OVERLAY CONFETTI DI SINI
          ConfettiOverlay(key: _confettiKey),
        ],
      ),
    );
  }
}

class _MorningPill extends StatelessWidget {
  final String emoji;
  final String label;

  const _MorningPill({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
