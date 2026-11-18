import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/confetti_overlay.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class RitualSessionScreen extends StatefulWidget {
  final String ritualId;

  const RitualSessionScreen({super.key, required this.ritualId});

  @override
  State<RitualSessionScreen> createState() => _RitualSessionScreenState();
}

class _RitualSessionScreenState extends State<RitualSessionScreen>
    with TickerProviderStateMixin {
  // ===== STATE BREATHING =====
  late AnimationController _orbController;
  late Animation<double> _orbAnimation;
  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isRunning = true;
  String _breathePhase = '';
  String _activeSoundscape = 'Soft Harp 🎶';
  AudioPlayer _audioPlayer = AudioPlayer();

  // ✅ guard agar _complete() tidak jalan 2x
  bool _isCompleted = false;

  final GlobalKey<ConfettiOverlayState> _confettiKey =
      GlobalKey<ConfettiOverlayState>();

  final List<Map<String, String>> _soundscapes = [
    {'emoji': '🎶', 'name': 'Soft Harp 🎶', 'file': 'audio/soft_harp.mp3'},
    {
      'emoji': '🌧️',
      'name': 'Forest Rain 🌧️',
      'file': 'audio/forest_rain.mp3'
    },
    {
      'emoji': '🔮',
      'name': 'Crystal Bowls 🔮',
      'file': 'audio/crystal_bowls.mp3'
    },
    {'emoji': '🌿', 'name': 'Silent Calm 🌿', 'file': 'audio/silent_calm.mp3'},
  ];

  @override
  void initState() {
    super.initState();

    // 🔥 Ambil soundscape dari route extra (jika ada)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final extra = GoRouterState.of(context).extra as String?;
      if (extra != null && extra.isNotEmpty) {
        // Cari nama soundscape berdasarkan file
        final found = _soundscapes.firstWhere(
          (s) => s['file'] == extra,
          orElse: () => _soundscapes.first,
        );
        setState(() {
          _activeSoundscape = found['name']!;
        });
        _playSoundscape(extra);
      } else {
        // Default: putar Soft Harp
        _playSoundscape('audio/soft_harp.mp3');
      }
    });

    // Ambil data ritual dari provider
    final provider = context.read<BloomProvider>();
    final ritual = provider.getRitualById(widget.ritualId);
    final durationMinutes = ritual?.duration ?? 3;
    _secondsRemaining = durationMinutes * 60;

    _breathePhase = _getInitialPhase(ritual?.category ?? 'Mindfulness');

    // Orb animation (4 detik per fase napas)
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addStatusListener((status) {
        if (status == AnimationStatus.forward) {
          setState(() => _breathePhase = _getInhaleText(ritual?.category));
        } else if (status == AnimationStatus.reverse) {
          setState(() => _breathePhase = _getExhaleText(ritual?.category));
        }
      });

    _orbAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _orbController, curve: Curves.easeInOut),
    );

    _orbController.repeat(reverse: true);
    _startTimer();
  }

  // ===== HELPER: TEKS NAPAS DINAMIS =====
  String _getInitialPhase(String category) {
    switch (category) {
      case 'Wellness':
        return 'Sip gently...';
      case 'Movement':
        return 'Stretch softly...';
      case 'Self-Care':
        return 'Breathe & glow...';
      case 'Morning':
        return 'Wake up gently...';
      case 'Custom':
        return 'Begin softly...';
      default:
        return 'Exhale softly...';
    }
  }

  String _getInhaleText(String? category) {
    switch (category) {
      case 'Wellness':
        return 'Sip mindfully...';
      case 'Movement':
        return 'Reach upward...';
      case 'Self-Care':
        return 'Inhale calm...';
      case 'Morning':
        return 'Breathe in light...';
      case 'Custom':
        return 'Inhale softly...';
      default:
        return 'Inhale deeply...';
    }
  }

  String _getExhaleText(String? category) {
    switch (category) {
      case 'Wellness':
        return 'Refresh softly...';
      case 'Movement':
        return 'Release tension...';
      case 'Self-Care':
        return 'Glow gently...';
      case 'Morning':
        return 'Exhale the dawn...';
      case 'Custom':
        return 'Release softly...';
      default:
        return 'Exhale softly...';
    }
  }

  Future<void> _playSoundscape(String filePath) async {
    await _audioPlayer.stop();
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource(filePath));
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

  // 🔥 FIX: Pause/Resume audio juga
  void _togglePlayPause() {
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _orbController.repeat(reverse: true);
        _audioPlayer.resume(); // Lanjutkan lagu
      } else {
        _orbController.stop();
        _audioPlayer.pause(); // Jeda lagu
      }
    });
  }

  void _complete() {
    if (_isCompleted) return;
    _isCompleted = true;

    _audioPlayer.stop();
    final provider = context.read<BloomProvider>();
    if (provider.hapticsEnabled) HapticFeedback.heavyImpact();
    if (provider.soundEnabled) provider.triggerChimes();
    context.read<BloomProvider>().toggleRitualComplete(widget.ritualId);
    _confettiKey.currentState?.trigger();
    _orbController.stop();
    _timer?.cancel();

    final ritual = context.read<BloomProvider>().getRitualById(widget.ritualId);
    final quote =
        ritual?.quote ?? 'You are blooming at your very own sacred pace.';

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
              quote,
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
    _audioPlayer.dispose();
    _timer?.cancel();
    _orbController.dispose();
    super.dispose();
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '0$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final ritual = provider.getRitualById(widget.ritualId);
    final ritualName = ritual?.name ?? 'Ritual Session';
    final category = ritual?.category ?? 'Mindfulness';
    final durationMin = ritual?.duration ?? 3;
    final emoji = ritual?.emoji ?? '🌬️';
    final affirmation = ritual?.quote ??
        '"With every breath, release what no longer serves your peace."';
    final ritualColor = ritual?.color ?? AppColors.primaryContainer;

    return Scaffold(
      body: Stack(
        children: [
          // ===== BACKGROUND =====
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
                // ===== HEADER DINAMIS =====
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
                            'Ritual Session',
                            style: GoogleFonts.quicksand(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            ritualName,
                            style: GoogleFonts.nunitoSans(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child:
                              Text(emoji, style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ),

                // ===== SESSION CONTEXT PILL =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.tertiary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              category.toUpperCase(),
                              style: GoogleFonts.nunitoSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '$durationMin Mins • Calming',
                              style: GoogleFonts.nunitoSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.notifications_active,
                                  size: 16, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ===== BREATHING ORB DINAMIS =====
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _orbAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _orbAnimation.value,
                          child: Container(
                            width: 240,
                            height: 240,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white,
                                  ritualColor.withOpacity(0.7),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.9),
                                  offset: const Offset(4, 4),
                                  blurRadius: 10,
                                ),
                                BoxShadow(
                                  color: ritualColor.withOpacity(0.35),
                                  offset: const Offset(-3, -3),
                                  blurRadius: 10,
                                ),
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.2),
                                  offset: const Offset(0, 20),
                                  blurRadius: 40,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _breathePhase,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatTime(_secondsRemaining),
                                  style: GoogleFonts.quicksand(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '4s In • 4s Hold • 4s Out',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 10,
                                      color: AppColors.onSurfaceVariant,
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
                ),

                // ===== PRIMARY CONTROLS =====
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _controlCircleButton(
                        icon: Icons.replay_5_rounded,
                        onPressed: () {
                          setState(() {
                            _secondsRemaining = (_secondsRemaining + 15)
                                .clamp(0, durationMin * 60 + 15);
                          });
                        },
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: _togglePlayPause,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary,
                                ritualColor,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isRunning ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isRunning ? 'Pause Ritual' : 'Resume ▶️',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      _controlCircleButton(
                        icon: Icons.forward_5_rounded,
                        onPressed: () {
                          setState(() {
                            _secondsRemaining = (_secondsRemaining - 15)
                                .clamp(0, durationMin * 60 + 15);
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // ===== SOUNDSCAPE CHIPS =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.music_note,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Ambient Sanctuary Soundscape',
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _soundscapes.length,
                          itemBuilder: (context, index) {
                            final s = _soundscapes[index];
                            final isSel = s['name'] == _activeSoundscape;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _activeSoundscape = s['name']!);
                                _playSoundscape(s['file']!);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? AppColors.secondaryFixed
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: isSel
                                      ? Border.all(
                                          color: AppColors.secondary,
                                          width: 1.5)
                                      : null,
                                ),
                                child: Text(
                                  s['name']!,
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isSel
                                        ? AppColors.secondary
                                        : AppColors.onSurface,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ===== AFFIRMATION CARD DINAMIS =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryFixed,
                          ),
                          child: const Icon(Icons.volunteer_activism,
                              size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Gentle Whisper',
                                style: GoogleFonts.quicksand(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                affirmation,
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.onSurfaceVariant,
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

                const SizedBox(height: 16),

                // ===== COMPLETE EARLY BUTTON =====
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _complete,
                      icon: const Icon(Icons.favorite, size: 18),
                      label: Text(
                        'Complete Ritual Early 🌸',
                        style: GoogleFonts.quicksand(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainer,
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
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

  Widget _controlCircleButton(
      {required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.onSurfaceVariant, size: 22),
      ),
    );
  }
}
