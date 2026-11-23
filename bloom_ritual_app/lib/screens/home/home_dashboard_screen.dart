import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';
import '../../widgets/confetti_overlay.dart';
import '../shared/note_dialog.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _showConfettiBanner = false;

  // 👇 State untuk animasi burst
  String? _recentlyCompletedId;

  final GlobalKey<ConfettiOverlayState> _confettiKey =
      GlobalKey<ConfettiOverlayState>();

  final GlobalKey<ConfettiOverlayState> _moodConfettiKey =
      GlobalKey<ConfettiOverlayState>();

  // 👇 TAMBAHKAN INI: Key untuk confetti ritual
  final GlobalKey<ConfettiOverlayState> _ritualConfettiKey =
      GlobalKey<ConfettiOverlayState>();

  // 🔊 Audio player untuk chime saat Celebrate
  final AudioPlayer _celebrationPlayer = AudioPlayer();

  final List<Map<String, String>> _moods = [
    {'emoji': '🥺', 'label': 'Sad'},
    {'emoji': '☁️', 'label': 'Mellow'},
    {'emoji': '🌸', 'label': 'Okay'},
    {'emoji': '☀️', 'label': 'Happy'},
    {'emoji': '✨', 'label': 'Radiant'},
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final activeRituals = provider.activeRituals;
    final completed = provider.completedCount;
    final total = provider.totalCount;
    final progress = total > 0 ? completed / total : 0.0;
    final isFullBloom = provider.isFullBloom || _showConfettiBanner;

    // 🔽 DETEKSI TRANSISI: trigger pop up + chime + confetti
    // saat completed == total (baik manual centang / Celebrate / Full Bloom)
    if (provider.isFullBloom && !provider.hasShownFullBloomToday) {
      provider.markFullBloomDialogShown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _showConfettiBanner = true);
        _confettiKey.currentState?.trigger();
        _playCelebrationChime();
        _showGlowingDialog(context, provider);
      });
    }

    // Reset banner kalau full bloom batal
    if (!provider.isFullBloom && _showConfettiBanner) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _showConfettiBanner = false);
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.background),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withOpacity(0.72),
                    AppColors.background.withOpacity(0.42),
                    AppColors.background.withOpacity(0.78),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ===== HEADER =====
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.85),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9D88CA).withOpacity(0.12),
                        offset: const Offset(0, 4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF9D88CA).withOpacity(0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                                child:
                                    Text('🌸', style: TextStyle(fontSize: 20))),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bloom Ritual',
                                style: GoogleFonts.quicksand(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                'Home',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 11,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _HeaderIconButton(
                                icon: provider.soundEnabled ? '🔔' : '🔕',
                                label:
                                    provider.soundEnabled ? 'Chimes' : 'Muted',
                                color: AppColors.primary,
                                onTap: () {
                                  provider.toggleSound(!provider.soundEnabled);
                                  if (provider.soundEnabled)
                                    provider.triggerChimes();
                                },
                              ),
                              const SizedBox(width: 6),
                              _HeaderIconButton(
                                icon: provider.hapticsEnabled ? '📳' : '📴',
                                label:
                                    provider.hapticsEnabled ? 'Haptics' : 'Off',
                                color: AppColors.secondary,
                                onTap: () => provider
                                    .toggleHaptics(!provider.hapticsEnabled),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: () {
                                  _showNotificationDialog(context, provider);
                                },
                                icon: Icon(
                                  provider.notificationsEnabled
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_none_rounded,
                                  size: 22,
                                ),
                                color: AppColors.primary,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.all(8),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => context.go('/settings'),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primaryFixed,
                                        AppColors.secondaryFixed
                                      ],
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: _buildHeaderAvatar(
                                        provider), // 👈 pakai helper
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (provider.chimesActive)
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    color: AppColors.secondaryContainer.withOpacity(0.9),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🎐', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          'Kawaii Chimes Ringing ~ Gentle Haptics Activated!',
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: -1, end: 0),

                if (isFullBloom)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF9D88CA), Color(0xFFFF9E71)],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🎉 🌸', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          'All Bloomed! 🌸✨ Every ritual flourished today.',
                          style: GoogleFonts.quicksand(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: -1, end: 0),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Hi, ${provider.displayName}!',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text('🌸',
                                          style: TextStyle(fontSize: 22))
                                      .animate(
                                          onPlay: (controller) =>
                                              controller.repeat(reverse: true))
                                      .moveY(
                                          begin: 0,
                                          end: -6,
                                          duration: 1200.ms,
                                          curve: Curves.easeInOut),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF9D88CA)
                                          .withOpacity(0.12),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.calendar_today_rounded,
                                        size: 12, color: AppColors.primary),
                                    const SizedBox(width: 5),
                                    Text(
                                      DateFormat('EEEE, MMMM d, yyyy')
                                          .format(DateTime.now()),
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => context.go('/history'),
                                icon: const Icon(Icons.receipt_long_outlined,
                                    size: 20),
                                color: AppColors.primary,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.all(8),
                                  shadowColor:
                                      const Color(0xFF9D88CA).withOpacity(0.18),
                                  elevation: 2,
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: () => context.go('/statistics'),
                                icon: const Icon(Icons.bar_chart_rounded,
                                    size: 20),
                                color: AppColors.primary,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.all(8),
                                  shadowColor:
                                      const Color(0xFF9D88CA).withOpacity(0.18),
                                  elevation: 2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 16),
                      ClayCard(
                        padding: const EdgeInsets.all(18),
                        color: isFullBloom
                            ? const Color(0xFFF6EEFF)
                            : Colors.white.withOpacity(0.88),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryContainer
                                            .withOpacity(0.25),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('🔥',
                                              style: TextStyle(fontSize: 14)),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${provider.streakDays} Day Streak',
                                            style: GoogleFonts.nunitoSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      isFullBloom
                                          ? 'All Bloomed! 🌸✨'
                                          : "You're blooming wonderfully!",
                                      style: GoogleFonts.quicksand(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isFullBloom
                                          ? 'Every ritual flourished today. Your garden is radiant!'
                                          : 'Every small petal counts toward your garden.',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (provider.chimesActive) {
                                      SystemSound.play(SystemSoundType.click);
                                    }
                                    if (provider.hapticsEnabled) {
                                      HapticFeedback.mediumImpact();
                                    }
                                    if (!provider.isFullBloom) {
                                      // Confetti + chime + dialog otomatis
                                      // lewat deteksi transisi di build()
                                      provider.completeAllForFullBloomDemo();
                                    }
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: isFullBloom
                                              ? const Color(0xFFD4F0E2)
                                              : const Color(0xFFF0EBF5),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isFullBloom
                                                ? const Color(0xFF90C9B5)
                                                : const Color(0xFF9D88CA)
                                                    .withOpacity(0.5),
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: _FloatingEmoji(
                                            emoji: isFullBloom ? '🌸' : '🌱',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        isFullBloom
                                            ? 'Perfect\nDay'
                                            : '✨ Celebrate',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: isFullBloom
                                              ? const Color(0xFF246A55)
                                              : AppColors.primary,
                                          height: 1.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.eco_rounded,
                                        size: 15, color: AppColors.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Today's Harmony",
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isFullBloom
                                        ? '$total/$total done - In Full Bloom! 🌸'
                                        : '$completed/$total done',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor: AppColors.surfaceContainer,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isFullBloom
                                      ? AppColors.secondaryContainer
                                      : AppColors.primary,
                                ),
                                minHeight: 9,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 100.ms).slideY(
                          begin: 0.2, end: 0, curve: Curves.easeOutBack),
                      const SizedBox(height: 18),
                      // 👇 BUNGKUS DENGAN STACK UNTUK CONFETTI MOOD
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'How do you feel today?',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Self-Care',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: _moods.map((m) {
                                  final isSel =
                                      m['label'] == provider.selectedMood;
                                  return Builder(builder: (moodContext) {
                                    return GestureDetector(
                                      onTap: () {
                                        if (provider.chimesActive) {
                                          SystemSound.play(
                                              SystemSoundType.click);
                                        }
                                        if (provider.hapticsEnabled) {
                                          HapticFeedback.lightImpact();
                                        }

                                        final RenderBox box = moodContext
                                            .findRenderObject() as RenderBox;
                                        final Offset localPosition =
                                            box.localToGlobal(Offset.zero);
                                        final Size boxSize = box.size;
                                        final screenSize =
                                            MediaQuery.of(context).size;
                                        final Offset origin = Offset(
                                          (localPosition.dx +
                                                  boxSize.width / 2) /
                                              screenSize.width,
                                          (localPosition.dy +
                                                  boxSize.height / 2) /
                                              screenSize.height,
                                        );

                                        _moodConfettiKey.currentState
                                            ?.trigger(origin: origin);
                                        provider.setMood(m['label']!);
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isSel
                                              ? Colors.white
                                              : Colors.white.withOpacity(0.65),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: isSel
                                              ? Border.all(
                                                  color: AppColors.primary,
                                                  width: 1.5)
                                              : null,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF9D88CA)
                                                  .withOpacity(
                                                      isSel ? 0.2 : 0.08),
                                              offset: const Offset(0, 3),
                                              blurRadius: isSel ? 8 : 4,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(m['emoji']!,
                                                    style: const TextStyle(
                                                        fontSize: 22))
                                                .animate(target: isSel ? 1 : 0)
                                                .scale(
                                                    begin: const Offset(1, 1),
                                                    end: const Offset(1.2, 1.2),
                                                    duration: 200.ms),
                                            const SizedBox(height: 4),
                                            Text(
                                              m['label']!,
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 11,
                                                fontWeight: isSel
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: isSel
                                                    ? AppColors.primary
                                                    : AppColors
                                                        .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  });
                                }).toList(),
                              ),
                            ],
                          )
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .slideY(begin: 0.1, end: 0),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ConfettiOverlay(key: _moodConfettiKey),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Daily Rituals',
                                style: GoogleFonts.quicksand(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiaryContainer
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isFullBloom ? 'All Bloomed 🌸' : 'Flow',
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.tertiary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => context.go('/pick-rituals'),
                            icon: const Icon(Icons.tune_rounded,
                                size: 14, color: AppColors.primary),
                            label: Text(
                              'Edit order',
                              style: GoogleFonts.nunitoSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 300.ms),
                      const SizedBox(height: 8),
                      // 👇 DAILY RITUALS DENGAN EFEK BURST & CORET
                      ...activeRituals.asMap().entries.map((entry) {
                        final index = entry.key;
                        final ritual = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => context.push('/ritual/${ritual.id}'),
                            child: ClayCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              color: ritual.isCompleted
                                  ? Colors.white.withOpacity(0.95)
                                  : Colors.white.withOpacity(0.85),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: ritual.color.withOpacity(0.25),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            ritual.emoji,
                                            style:
                                                const TextStyle(fontSize: 22),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ritual.name,
                                              style: GoogleFonts.quicksand(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: ritual.isCompleted
                                                    ? AppColors.onSurfaceVariant
                                                    : AppColors.onSurface,
                                                decoration: ritual.isCompleted
                                                    ? TextDecoration.lineThrough
                                                    : TextDecoration.none,
                                                decorationColor:
                                                    AppColors.primary,
                                                decorationThickness: 2,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              ritual.isCompleted
                                                  ? 'Completed with love!'
                                                  : ritual.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 12,
                                                color: ritual.isCompleted
                                                    ? const Color(0xFF5D9F88)
                                                    : AppColors
                                                        .onSurfaceVariant,
                                                fontWeight: ritual.isCompleted
                                                    ? FontWeight.w700
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                            if (provider.ritualNotes[ritual.id]
                                                    ?.isNotEmpty ??
                                                false)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 4),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                        Icons
                                                            .mode_comment_outlined,
                                                        size: 11,
                                                        color:
                                                            AppColors.tertiary),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        provider
                                                            .ritualNotes[
                                                                ritual.id]!
                                                            .first,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: GoogleFonts
                                                            .nunitoSans(
                                                          fontSize: 11,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          color: AppColors
                                                              .tertiary,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.mode_comment_outlined,
                                            size: 18),
                                        color: AppColors.primaryContainer,
                                        tooltip: (provider
                                                    .ritualNotes[ritual.id]
                                                    ?.isNotEmpty ??
                                                false)
                                            ? 'View notes (${provider.ritualNotes[ritual.id]!.length})'
                                            : 'Add note',
                                        onPressed: () =>
                                            NoteDialog.show(context, ritual),
                                      ),
                                      // 👇 AREA TOMBOL CHECK DENGAN EFEK TEKAN
                                      Builder(builder: (checkBtnContext) {
                                        return GestureDetector(
                                          onTapDown: (_) => setState(() =>
                                              _recentlyCompletedId =
                                                  ritual.id), // Efek tekan
                                          onTapUp: (_) => setState(() =>
                                              _recentlyCompletedId =
                                                  null), // Lepas
                                          onTapCancel: () => setState(() =>
                                              _recentlyCompletedId =
                                                  null), // Batal tekan
                                          onTap: () {
                                            final wasCompleted =
                                                ritual.isCompleted;

                                            provider.toggleRitualComplete(
                                                ritual.id);

                                            if (!wasCompleted) {
                                              if (provider.chimesActive) {
                                                SystemSound.play(
                                                    SystemSoundType.click);
                                              }
                                              if (provider.hapticsEnabled) {
                                                HapticFeedback.lightImpact();
                                              }

                                              // 👇 LOGIKA CONFETTI BARU
                                              final RenderBox box =
                                                  checkBtnContext
                                                          .findRenderObject()
                                                      as RenderBox;
                                              final Offset localPosition = box
                                                  .localToGlobal(Offset.zero);
                                              final Size boxSize = box.size;
                                              final screenSize =
                                                  MediaQuery.of(context).size;
                                              final Offset origin = Offset(
                                                (localPosition.dx +
                                                        boxSize.width / 2) /
                                                    screenSize.width,
                                                (localPosition.dy +
                                                        boxSize.height / 2) /
                                                    screenSize.height,
                                              );

                                              _ritualConfettiKey.currentState
                                                  ?.trigger(origin: origin);
                                            }
                                          },
                                          child: AnimatedScale(
                                            scale: _recentlyCompletedId ==
                                                    ritual.id
                                                ? 0.85
                                                : 1.0, // Animasi mengecil saat ditekan
                                            duration: const Duration(
                                                milliseconds: 150),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: ritual.isCompleted
                                                    ? const Color(0xFF246A55)
                                                    : Colors.transparent,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: ritual.isCompleted
                                                      ? const Color(0xFF246A55)
                                                      : AppColors
                                                          .outlineVariant,
                                                  width: 2,
                                                ),
                                              ),
                                              child: ritual.isCompleted
                                                  ? const Icon(Icons.check,
                                                      color: Colors.white,
                                                      size: 16)
                                                  : null,
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                  // Animasi burst lama dihapus karena sudah diganti confetti
                                ],
                              ),
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: (400 + index * 100).ms)
                            .slideX(begin: 0.1, end: 0, curve: Curves.easeOut);
                      }),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => provider.triggerChimes(),
                              icon: const Text('🎐'),
                              label: Text('Kawaii Chimes',
                                  style: GoogleFonts.quicksand(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.7),
                                side: BorderSide(
                                    color: AppColors.primary.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                if (provider.isFullBloom) {
                                  provider.resetAllRituals();
                                  // Banner akan otomatis reset ke false
                                  // lewat build() blok "Reset banner kalau full bloom batal"
                                } else {
                                  // Confetti + chime + dialog otomatis
                                  // lewat deteksi transisi di build()
                                  provider.completeAllForFullBloomDemo();
                                }
                              },
                              icon: const Text('🌸'),
                              label: Text(
                                provider.isFullBloom
                                    ? 'Reset Rituals'
                                    : 'Full Bloom ($completed/$total)',
                                style: GoogleFonts.quicksand(
                                    fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: provider.isFullBloom
                                    ? AppColors.secondary
                                    : AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.7),
                                side: BorderSide(
                                    color: provider.isFullBloom
                                        ? AppColors.secondary
                                        : AppColors.primary.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 800.ms),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                const BottomNavBar(currentIndex: 0),
              ],
            ),
          ),
          ConfettiOverlay(key: _confettiKey),
          // 👇 TAMBAHKAN INI: ConfettiOverlay khusus untuk ritual
          ConfettiOverlay(key: _ritualConfettiKey),
        ],
      ),
    );
  }

  /// 🔊 Play chime.mp3 saat user klik Celebrate / Full Bloom
  Future<void> _playCelebrationChime() async {
    final provider = context.read<BloomProvider>();
    if (!provider.soundEnabled) {
      debugPrint('🔇 Chime skipped — sound is off');
      return;
    }
    try {
      await _celebrationPlayer.stop();
      await _celebrationPlayer.setVolume(1.0);
      await _celebrationPlayer.play(
        AssetSource('audio/chime.mp3'),
      );
    } catch (e) {
      debugPrint('🔇 Failed to play chime.mp3: $e');
    }
  }

  /// Avatar di header: pakai file custom kalau ada, kalau tidak fallback ke asset.
  Widget _buildHeaderAvatar(BloomProvider provider) {
    final path = provider.avatarPath;
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => Image.asset(
            'assets/images/profile_avatar.png',
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => const Center(child: Text('🧘‍♀️')),
          ),
        );
      }
    }
    return Image.asset(
      'assets/images/profile_avatar.png',
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => const Center(child: Text('🧘‍♀️')),
    );
  }

  @override
  void dispose() {
    _celebrationPlayer.dispose();
    super.dispose();
  }

  void _showNotificationDialog(BuildContext context, BloomProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Text('🔔', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Mindful Reminders',
              style: GoogleFonts.quicksand(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              provider.notificationsEnabled
                  ? 'Pengingat aktif! Anda akan mendapat notifikasi sesuai waktu ritual.'
                  : 'Pengingat sedang nonaktif. Aktifkan untuk mendapat notifikasi ritual.',
              style: GoogleFonts.nunitoSans(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Aktifkan Pengingat',
                style: GoogleFonts.quicksand(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                'Notifikasi akan muncul sesuai jam ritual',
                style: GoogleFonts.nunitoSans(fontSize: 11),
              ),
              value: provider.notificationsEnabled,
              activeColor: AppColors.primary,
              onChanged: (v) {
                provider.toggleNotifications(v);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 👇 FUNGSI UNTUK POP UP "YOU ARE GLOWING" (DIPERBARUI)
void _showGlowingDialog(BuildContext context, BloomProvider provider) {
  // PENTING: Gunakan context dari dialog untuk navigasi
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      backgroundColor: const Color(0xFFFCFAFE),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon Close di pojok kanan atas
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.close, size: 16, color: Colors.grey),
                ),
              ),
            ),

            // Badge "All 6 Rituals Bloomed!"
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD4F0E2), // Hijau pastel
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌸', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    'All Rituals Bloomed! 🌟',
                    style: GoogleFonts.nunitoSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF246A55),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bunga Besar dengan Efek Bercahaya
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF7A8B8).withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
                const Text('🌸', style: TextStyle(fontSize: 60))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 1.1),
                        duration: 1500.ms),
              ],
            ),
            const SizedBox(height: 16),

            // Teks Judul
            Text(
              'You are Glowing, ${provider.displayName}!',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your garden of mindfulness, hydration, and self-love has fully blossomed today. What a gorgeous day of harmony!',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Badges (Poin & Streak)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text('🌸', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        '+50 Bloom\nPetals',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFD98B5B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EBF5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        'Perfect Day\nStreak +1',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ============================================================
            // 👇 TOMBOL 1: COLLECT PETALS & CELEBRATE (DIPERBARUI)
            // ============================================================
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF9D88CA), Color(0xFFF2A385)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9D88CA).withOpacity(0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () async {
                  // 1. Tutup dialog dulu
                  Navigator.of(ctx).pop();

                  // 2. Berikan efek suara chime lagi (opsional)
                  try {
                    // Anda bisa mengakses player audio dari state utama jika perlu,
                    // atau cukup trigger chime dari provider jika ada.
                    // Di sini kita asumsikan provider punya method triggerChimes
                    provider.triggerChimes();
                  } catch (e) {
                    debugPrint("Gagal memutar suara: $e");
                  }

                  // 3. Tampilkan Snackbar sebagai konfirmasi
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Petals collected! 🌸 Your garden is blooming beautifully.",
                        style:
                            GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Collect Petals & Celebrate ',
                      style: GoogleFonts.quicksand(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Text('🌸', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ============================================================
            // 👇 TOMBOL 2 & 3: REFLECTION & SHARE (DIPERBARUI)
            // ============================================================
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Tutup dialog
                      Navigator.of(ctx).pop();
                      // Navigasi ke halaman History
                      // Pastikan route '/history' sudah terdaftar di GoRouter
                      context.go('/history');
                    },
                    icon: const Icon(Icons.receipt_long, size: 14),
                    label: Text('View Today\'s\nReflection',
                        style: GoogleFonts.nunitoSans(
                            fontSize: 10, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side:
                          BorderSide(color: AppColors.primary.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      // Tutup dialog
                      Navigator.of(ctx).pop();

                      // Logika Share
                      // Catatan: Untuk share gambar kartu yang kompleks,
                      // Anda perlu widget capture (seperti package screenshot).
                      // Di sini kita share teks sederhana sebagai placeholder.
                      final textToShare =
                          "I just completed all my rituals on Bloom Ritual! 🌸✨\n"
                          "Feeling mindful, hydrated, and glowing today. "
                          "Join me in this self-care journey! 💖\n"
                          "#BloomRitual #SelfCare #Mindfulness";

                      await Share.share(textToShare,
                          subject: 'My Bloom Ritual Achievement!');
                    },
                    icon: const Icon(Icons.ios_share, size: 14),
                    label: Text('Share Bloom\nCard',
                        style: GoogleFonts.nunitoSans(
                            fontSize: 10, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side:
                          BorderSide(color: AppColors.primary.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _HeaderIconButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HeaderIconButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9D88CA).withOpacity(0.12),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(label,
                style: GoogleFonts.nunitoSans(
                    fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

// 👇 WIDGET ANIMASI BUNGA NAIK-TURUN (DENGAN SLIDE TRANSITION YANG AMAN)
class _FloatingEmoji extends StatefulWidget {
  final String emoji;
  const _FloatingEmoji({required this.emoji});

  @override
  State<_FloatingEmoji> createState() => _FloatingEmojiState();
}

class _FloatingEmojiState extends State<_FloatingEmoji>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.15),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _animation,
      child: Text(
        widget.emoji,
        style: const TextStyle(fontSize: 32),
      ),
    );
  }
}
