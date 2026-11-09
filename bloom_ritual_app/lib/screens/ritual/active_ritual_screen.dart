import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/clay_card.dart';
import '../../widgets/confetti_overlay.dart';

class ActiveRitualScreen extends StatefulWidget {
  final String ritualId;

  const ActiveRitualScreen({super.key, required this.ritualId});

  @override
  State<ActiveRitualScreen> createState() => _ActiveRitualScreenState();
}

class _ActiveRitualScreenState extends State<ActiveRitualScreen>
    with TickerProviderStateMixin {
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;
  Timer? _timer;
  int _secondsRemaining = 75;
  bool _isRunning = true;
  bool _isCompleted = false; // ✅ tambah di state
  String _breathePhase = 'Exhale softly...';
  String _activeSoundscape = 'Soft Harp';

  final GlobalKey<ConfettiOverlayState> _confettiKey =
      GlobalKey<ConfettiOverlayState>();

  final List<Map<String, String>> _soundscapes = [
    {'emoji': '🎶', 'name': 'Soft Harp'},
    {'emoji': '🌧️', 'name': 'Forest Rain'},
    {'emoji': '🔮', 'name': 'Crystal Bowls'},
    {'emoji': '🌿', 'name': 'Silent Calm'},
  ];

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addStatusListener((status) {
        if (status == AnimationStatus.forward) {
          setState(() => _breathePhase = 'Inhale deeply...');
        } else if (status == AnimationStatus.reverse) {
          setState(() => _breathePhase = 'Exhale softly...');
        }
      });

    _breatheAnimation = Tween<double>(begin: 0.8, end: 1.25).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );

    _breatheController.repeat(reverse: true);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0 && _isRunning) {
        setState(() => _secondsRemaining--);
      } else if (_secondsRemaining == 0) {
        _timer?.cancel();
        _complete();
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _breatheController.repeat(reverse: true);
      } else {
        _breatheController.stop();
      }
    });
  }

  void _complete() {
    // ✅ FIX: guard
    if (_isCompleted) return;
    _isCompleted = true;

    _timer?.cancel();
    context.read<BloomProvider>().toggleRitualComplete(widget.ritualId);
    _confettiKey.currentState?.trigger();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌸', style: TextStyle(fontSize: 54))
                .animate()
                .scale(duration: 400.ms)
                .then()
                .shake(),
            const SizedBox(height: 12),
            Text(
              'Ritual Bloomed!',
              style: GoogleFonts.quicksand(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'With every breath, release what no longer serves your peace. You are blooming at your very own sacred pace.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go('/home');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Return to Sanctuary 🌸'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breatheController.dispose();
    super.dispose();
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/sanctuary_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.background),
            ),
          ),
          Positioned.fill(
            child: Container(color: AppColors.background.withOpacity(0.55)),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 20),
                        onPressed: () => context.pop(),
                        color: AppColors.primary,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            'Mindful Box Breathing',
                            style: GoogleFonts.quicksand(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            '3 Mins • Calming',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_active_outlined,
                            size: 20, color: AppColors.primary),
                        onPressed: () {},
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          _breathePhase,
                          style: GoogleFonts.quicksand(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        )
                            .animate(key: ValueKey(_breathePhase))
                            .fadeIn(duration: 400.ms),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          _formatTime(_secondsRemaining),
                          style: GoogleFonts.quicksand(
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          '4s In • 4s Hold • 4s Out',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 13,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: AnimatedBuilder(
                          animation: _breatheAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _breatheAnimation.value,
                              child: Container(
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primaryContainer
                                      .withOpacity(0.25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.9),
                                      offset: const Offset(4, 4),
                                      blurRadius: 10,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF9D88CA)
                                          .withOpacity(0.35),
                                      offset: const Offset(-3, -3),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: 130,
                                    height: 130,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Colors.white,
                                          AppColors.primaryFixed
                                        ],
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text('🌬️',
                                          style: TextStyle(fontSize: 50)),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.replay_5_rounded, size: 26),
                            color: AppColors.primary,
                            onPressed: () {
                              setState(() => _secondsRemaining =
                                  (_secondsRemaining + 5).clamp(0, 180));
                            },
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 32,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.forward_5_rounded, size: 26),
                            color: AppColors.primary,
                            onPressed: () {
                              setState(() => _secondsRemaining =
                                  (_secondsRemaining - 5).clamp(0, 180));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ClayCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.music_note_rounded,
                                    size: 18, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  'Ambient Sanctuary Soundscape',
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: _soundscapes.map((s) {
                                final isSel = s['name'] == _activeSoundscape;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _activeSoundscape = s['name']!),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSel
                                          ? AppColors.primaryFixed
                                          : AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(14),
                                      border: isSel
                                          ? Border.all(
                                              color: AppColors.primary,
                                              width: 1.5)
                                          : null,
                                    ),
                                    child: Column(
                                      children: [
                                        Text(s['emoji']!,
                                            style:
                                                const TextStyle(fontSize: 18)),
                                        const SizedBox(height: 2),
                                        Text(
                                          s['name']!,
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 10,
                                            fontWeight: isSel
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isSel
                                                ? AppColors.primary
                                                : AppColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClayCard(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white.withOpacity(0.85),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('✨', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Gentle Whisper',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '"With every breath, release what no longer serves your peace. You are blooming at your very own sacred pace."',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.onSurface,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _complete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      child: Text(
                        'Complete Ritual Early 🌸',
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ConfettiOverlay(key: _confettiKey),
        ],
      ),
    );
  }
}
