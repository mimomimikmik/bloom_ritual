import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';
import 'package:intl/intl.dart';

class RitualStatisticsScreen extends StatelessWidget {
  const RitualStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    // ===== DATA DINAMIS =====
    final consistencyPercent = (provider.consistencyRate * 100).round();
    final bloomsEarned = provider.totalBloomsEarned;
    final mindfulnessMinutes = provider.totalMindfulnessMinutes;
    final mindfulnessHours = (mindfulnessMinutes / 60).toStringAsFixed(1);
    final weeklyCompleted = provider.weeklyCompleted;
    final maxWeekly = weeklyCompleted.isEmpty
        ? 1
        : weeklyCompleted.reduce((a, b) => a > b ? a : b);
    final categoryBreakdown = provider.categoryBreakdown;

    // Day labels untuk 7 hari terakhir (index 0 = 6 hari lalu, 6 = hari ini)
    // Membuat label hari dinamis (6 hari lalu s/d hari ini)
    final now = DateTime.now();
    final dayLabels = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return DateFormat('E')
          .format(date); // 'E' menghasilkan 'Mon', 'Tue', 'Wed', dll.
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.gradientTop,
              AppColors.gradientMid,
              AppColors.gradientBottom,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ===== HEADER =====
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ritual Statistics',
                          style: GoogleFonts.quicksand(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your mindful consistency at a glance',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 13,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('📈', style: TextStyle(fontSize: 20)),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

              // ===== CONTENT =====
              Expanded(
                child: ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  children: [
                    // ===== SUMMARY METRICS GRID =====
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            emoji: '🔥',
                            value: '${provider.streakDays} Day',
                            label: 'Current Streak',
                            color: AppColors.secondaryFixed,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            emoji: '🌸',
                            value: '$bloomsEarned',
                            label: 'Blooms Earned',
                            color: AppColors.primaryFixed,
                          ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 100.ms)
                        .slideX(begin: -0.1, end: 0),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            emoji: '🎯',
                            value: '$consistencyPercent%',
                            label: 'Consistency Rate',
                            color: const Color(0xFFD5EAE0),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            emoji: '⏳',
                            value: '$mindfulnessHours hrs',
                            label: 'Total Mindfulness',
                            color: const Color(0xFFFFF0D4),
                          ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 150.ms)
                        .slideX(begin: 0.1, end: 0),

                    const SizedBox(height: 20),

                    // ===== WEEKLY ACTIVITY BAR CHART =====
                    ClayCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Weekly Activity',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'This Week',
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(7, (i) {
                              final count = weeklyCompleted[i];
                              final isPeak = count == maxWeekly && count > 0;
                              final isToday = i == 6;
                              final value =
                                  maxWeekly == 0 ? 0.0 : count / maxWeekly;
                              return _ChartBar(
                                day: dayLabels[i],
                                value: value,
                                completedCount: count,
                                isPeak: isPeak,
                                isToday: isToday,
                              );
                            }),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 20),

                    // ===== CATEGORY BREAKDOWN (DINAMIS) =====
                    ClayCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ritual Categories',
                            style: GoogleFonts.quicksand(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (categoryBreakdown.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Complete a ritual to see category breakdown 🌱',
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 12,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            )
                          else
                            ...categoryBreakdown.entries.map((entry) {
                              final category = entry.key;
                              final percent = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _CategoryProgressRow(
                                  category: category,
                                  emoji: _categoryEmoji(category),
                                  percent: percent,
                                  color: _categoryColor(category),
                                ),
                              );
                            }).toList(),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 250.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 20),

                    // ===== BADGES EARNED =====
                    ClayCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Earned Sanctuary Charms',
                            style: GoogleFonts.quicksand(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _CharmBadge(
                                emoji: '🌸',
                                name: 'First Bloom',
                                level: 'Level 1',
                                isUnlocked: bloomsEarned > 0,
                              ),
                              _CharmBadge(
                                emoji: '💧',
                                name: 'Hydration Hero',
                                level: 'Level 2',
                                isUnlocked: provider.hydrationGlasses >=
                                    provider.hydrationGoal,
                              ),
                              _CharmBadge(
                                emoji: '🧘',
                                name: 'Zen Seeker',
                                level: 'Level 1',
                                isUnlocked: mindfulnessMinutes >= 5,
                              ),
                              _CharmBadge(
                                emoji: '✨',
                                name: 'Consistency',
                                level: 'Level 3',
                                isUnlocked: consistencyPercent >= 80,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 24),
                  ],
                ),
              ),

              const BottomNavBar(currentIndex: 2),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Mindfulness':
        return '🌬️';
      case 'Wellness':
        return '💧';
      case 'Morning':
        return '☀️';
      case 'Self-Care':
        return '✨';
      case 'Movement':
        return '🧘';
      case 'Custom':
        return '🌸';
      default:
        return '🌿';
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Mindfulness':
        return AppColors.primary;
      case 'Wellness':
        return AppColors.tertiary;
      case 'Morning':
        return AppColors.secondary;
      case 'Self-Care':
        return const Color(0xFFFF9E71);
      case 'Movement':
        return const Color(0xFF246A55);
      default:
        return const Color(0xFF675492);
    }
  }
}

// ===== WIDGETS =====

class _MetricCard extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final Color color;

  const _MetricCard({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D88CA).withOpacity(0.14),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.nunitoSans(
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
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

class _ChartBar extends StatelessWidget {
  final String day;
  final double value;
  final int completedCount;
  final bool isPeak;
  final bool isToday;

  const _ChartBar({
    required this.day,
    required this.value,
    required this.completedCount,
    this.isPeak = false,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    const double maxHeight = 100;
    // ↓↓↓ GANTI BARIS INI ↓↓↓
    final double barHeight =
        value == 0 ? 4.0 : (maxHeight * value).clamp(4.0, maxHeight);
    // ↑↑↑ SAMPAI SINI ↑↑↑

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$completedCount',
          style: GoogleFonts.quicksand(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: isPeak ? AppColors.secondary : AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          width: 24,
          height: barHeight.clamp(4, maxHeight),
          decoration: BoxDecoration(
            color: isPeak
                ? AppColors.secondaryContainer
                : isToday
                    ? AppColors.primary
                    : AppColors.primaryFixed,
            borderRadius: BorderRadius.circular(12),
            border: isPeak
                ? Border.all(color: AppColors.secondary, width: 1.5)
                : null,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.nunitoSans(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CategoryProgressRow extends StatelessWidget {
  final String category;
  final String emoji;
  final double percent;
  final Color color;

  const _CategoryProgressRow({
    required this.category,
    required this.emoji,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  category,
                  style: GoogleFonts.quicksand(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            Text(
              '${(percent * 100).toInt()}%',
              style: GoogleFonts.nunitoSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CharmBadge extends StatelessWidget {
  final String emoji;
  final String name;
  final String level;
  final bool isUnlocked;

  const _CharmBadge({
    required this.emoji,
    required this.name,
    required this.level,
    this.isUnlocked = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Animasi / Container Badge
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 56, // Sedikit lebih besar
          height: 56,
          decoration: BoxDecoration(
            // Jika menyala: Putih bersih. Jika mati: Abu-abu pudar.
            color: isUnlocked ? Colors.white : AppColors.surfaceContainerHigh,
            shape: BoxShape.circle,
            border: Border.all(
              // Border lebih tebal dan berwarna sesuai status
              color: isUnlocked
                  ? AppColors.primary
                  : AppColors.outlineVariant.withOpacity(0.5),
              width: isUnlocked ? 2.5 : 1.5,
            ),
            boxShadow: isUnlocked
                ? [
                    // Glow effect warna ungu di belakang badge
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                    // Highlight putih di dalam
                    BoxShadow(
                      color: Colors.white.withOpacity(0.8),
                      offset: const Offset(-2, -2),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              emoji,
              style: TextStyle(
                fontSize: 26,
                // Jika mati, emoji terlihat pudar (grayscale/opacity)
                color: isUnlocked ? null : Colors.black.withOpacity(0.2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Nama Badge
        Text(
          name,
          textAlign: TextAlign.center,
          style: GoogleFonts.quicksand(
            fontSize: 11,
            fontWeight: isUnlocked ? FontWeight.w700 : FontWeight.w600,
            color: isUnlocked ? AppColors.onSurface : AppColors.outline,
          ),
        ),
        // Level / Status
        Text(
          isUnlocked ? level : 'Locked',
          style: GoogleFonts.nunitoSans(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isUnlocked ? AppColors.primary : AppColors.outline,
          ),
        ),
      ],
    );
  }
}
