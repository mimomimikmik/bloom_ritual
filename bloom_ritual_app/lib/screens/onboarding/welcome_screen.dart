import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/preferences_service.dart';
import '../../widgets/confetti_overlay.dart';
import 'package:provider/provider.dart';
import '../../providers/bloom_provider.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late TextEditingController _nameController;
  final GlobalKey<ConfettiOverlayState> _confettiKey =
      GlobalKey<ConfettiOverlayState>();

  // State untuk animasi tombol
  bool _isButtonPressed = false;
  String _typedName = 'Tania'; // untuk live update di Mochi Guide

  @override
  void initState() {
    super.initState();
    // baca dari provider jika sudah ada
    final provider = context.read<BloomProvider>();
    _nameController = TextEditingController(text: provider.displayName);
    _typedName = provider.displayName;

    // listen perubahan text → update Mochi Guide
    _nameController.addListener(() {
      final t = _nameController.text.trim();
      if (t.isNotEmpty && t != _typedName) {
        setState(() => _typedName = t);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleStartRituals(BuildContext context) async {
    // 1. Simpan nama ke provider DULU
    final provider = context.read<BloomProvider>();
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      provider.setDisplayName(name);
    }

    // 2. Trigger confetti
    _confettiKey.currentState?.trigger();

    // 3. Tandai onboarding selesai
    await PreferencesService.setOnboardingCompleted();

    // 4. Jeda sebentar agar confetti terlihat, lalu pindah halaman
    await Future.delayed(const Duration(milliseconds: 800));
    if (context.mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFE),
      body: Stack(
        children: [
          // 🔽 1. BACKGROUND GAMBAR
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color(0xFFFCFAFE)),
            ),
          ),

          // 🔽 2. OVERLAY GRADIENT
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFCFAFE).withOpacity(0.72),
                    const Color(0xFFFCFAFE).withOpacity(0.42),
                    const Color(0xFFFCFAFE).withOpacity(0.78),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // 🔽 3. KONTEN
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // --- HEADER ---
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back_rounded,
                                      size: 22),
                                  onPressed: () => context.go('/pick-rituals'),
                                  color: const Color(0xFF6D5D8C),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withOpacity(0.92),
                                    padding: const EdgeInsets.all(10),
                                    shadowColor: const Color(0xFF9D88CA)
                                        .withOpacity(0.15),
                                    elevation: 2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.92),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF9D88CA)
                                            .withOpacity(0.15),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.auto_awesome,
                                          size: 14, color: Color(0xFF6D5D8C)),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Step 5 of 5',
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF6D5D8C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 44),
                              ],
                            ),
                          ),

                          // Gradient Progress Bar
                          Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 8),
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE8A1B8), Color(0xFFE89E75)],
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // --- ILUSTRASI SHINY STAR ---
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(36),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF9D88CA)
                                          .withOpacity(0.15),
                                      offset: const Offset(0, 8),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(Icons.auto_awesome,
                                      size: 50, color: Color(0xFFF8D66D)),
                                ),
                              ),
                              Positioned(
                                top: -10,
                                right: -10,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF8C7C7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                      child: Text('🌸',
                                          style: TextStyle(fontSize: 18))),
                                ),
                              ),
                              Positioned(
                                bottom: -5,
                                right: -15,
                                child: const Icon(Icons.check_rounded,
                                    size: 40, color: Color(0xFFF05353)),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // --- TEXT TITLE ---
                          Text(
                            'What\'s your nickname?',
                            style: GoogleFonts.quicksand(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2D243B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'I\'ll call you by this name every morning.',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 15,
                              color: const Color(0xFF7A7186),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // --- KOTAK INPUT NAMA ---
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.92),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.6),
                                    offset: const Offset(0, -4),
                                    blurRadius: 8,
                                  ),
                                  BoxShadow(
                                    color: const Color(0xFF9D88CA)
                                        .withOpacity(0.12),
                                    offset: const Offset(0, 6),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'YOUR MORNING COMPANION CALLS YOU',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                      color: const Color(0xFFA093B8),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Text('🌸',
                                          style: TextStyle(fontSize: 20)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _nameController,
                                          style: GoogleFonts.quicksand(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF5D4F7A),
                                          ),
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                      const Icon(Icons.edit_rounded,
                                          size: 20, color: Color(0xFF9D88CA)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // --- KOTAK CHAT MOCHI GUIDE ---
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFF0EBF5).withOpacity(0.88),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF9D88CA)
                                        .withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                        child: Text('🌱',
                                            style: TextStyle(fontSize: 20))),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Mochi Guide',
                                              style: GoogleFonts.quicksand(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF5D4F7A),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(Icons.circle,
                                                size: 6,
                                                color: Color(0xFF5D9F88)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Just now',
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 11,
                                                color: const Color(0xFFA093B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '🌸 Nice to meet you, Tania! We\'re going to create magical mornings together.',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 13,
                                            color: const Color(0xFF5D4F7A),
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Spacer(),

                          // --- PILIHAN WAKTU ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildTimeOption('☀️', 'Gentle Dawn'),
                              const SizedBox(width: 24),
                              _buildTimeOption('☕', 'Sip Warmth'),
                              const SizedBox(width: 24),
                              _buildTimeOption('🌿', 'Breathe Deep'),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // --- TOMBOL START MY RITUALS ---
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _isButtonPressed = true),
                              onTapUp: (_) =>
                                  setState(() => _isButtonPressed = false),
                              onTapCancel: () =>
                                  setState(() => _isButtonPressed = false),
                              onTap: () => _handleStartRituals(context),
                              child: AnimatedScale(
                                scale: _isButtonPressed ? 0.96 : 1.0,
                                duration: const Duration(milliseconds: 100),
                                curve: Curves.easeInOut,
                                child: Container(
                                  width: double.infinity,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF9D88CA),
                                        Color(0xFFF2A385)
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF9D88CA)
                                            .withOpacity(
                                                _isButtonPressed ? 0.1 : 0.3),
                                        offset:
                                            Offset(0, _isButtonPressed ? 4 : 8),
                                        blurRadius: _isButtonPressed ? 8 : 16,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Start My Rituals',
                                          style: GoogleFonts.quicksand(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text('🌸',
                                            style: TextStyle(fontSize: 18)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // --- FOOTER TEXT ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.lock_outline_rounded,
                                  size: 14, color: Color(0xFFA093B8)),
                              const SizedBox(width: 6),
                              Text(
                                'You can change your nickname anytime in settings',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  color: const Color(0xFFA093B8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // --- OVERLAY CONFETTI ---
          ConfettiOverlay(key: _confettiKey),
        ],
      ),
    );
  }

  Widget _buildTimeOption(String emoji, String label) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF9D88CA).withOpacity(0.12),
                offset: const Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child:
              Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.nunitoSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF7A7186),
          ),
        ),
      ],
    );
  }
}
