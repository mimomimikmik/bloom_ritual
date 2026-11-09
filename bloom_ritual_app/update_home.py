import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';
import '../shared/note_dialog.dart';

class HomeDashboardScreen extends StatefulWidget {
  final bool forceFullBloom;
  final bool forceChimes;

  const HomeDashboardScreen({
    super.key,
    this.forceFullBloom = false,
    this.forceChimes = false,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> with SingleTickerProviderStateMixin {
  String _selectedMood = 'Okay';
  bool _showConfettiBanner = false;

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
    if (widget.forceFullBloom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BloomProvider>().completeAllForFullBloomDemo();
        setState(() => _showConfettiBanner = true);
      });
    }
    if (widget.forceChimes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BloomProvider>().triggerChimes();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final activeRituals = provider.activeRituals;
    final completed = provider.completedCount;
    final total = provider.totalCount;
    final progress = total > 0 ? completed / total : 0.0;
    final isFullBloom = provider.isFullBloom || _showConfettiBanner;

    return Scaffold(
      body: Stack(
        children: [
          // Panoramic Dreamscape Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/sanctuary_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: AppColors.background.withOpacity(0.55),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Fixed Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                      // Logo & App Name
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
                                  color: const Color(0xFF9D88CA).withOpacity(0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text('🌸', style: TextStyle(fontSize: 20)),
                            ),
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

                      // Actions: Notifications & Real Tania Avatar
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Mindful reminders active for today! 🔔', style: GoogleFonts.nunitoSans()),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            icon: const Icon(Icons.notifications_none_rounded, size: 22),
                            color: AppColors.primary,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.go('/settings'),
                            child: Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [AppColors.primaryFixed, AppColors.secondaryFixed],
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  'assets/images/profile_avatar.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => const Center(child: Text('🧘‍♀️')),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Chimes Active Notification Banner (Screen 11 demo)
                if (provider.chimesActive)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
                  ),

                // Full Bloom Celebration Banner (Screen 12 demo)
                if (isFullBloom)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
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
                  ),

                // Scrollable Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    children: [
                      // Greeting & Settings Icon (Exact Stitch)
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
                                    'Hi, ${provider.userName}!',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text('🌸', style: TextStyle(fontSize: 22)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF9D88CA).withOpacity(0.12),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.primary),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Thursday, October 29, 2026',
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

                          // Settings Gear
                          GestureDetector(
                            onTap: () => context.go('/settings'),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF9D88CA).withOpacity(0.18),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text('⚙️', style: TextStyle(fontSize: 18)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Hero Streak Card (Exact Stitch)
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
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryContainer.withOpacity(0.25),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('🔥', style: TextStyle(fontSize: 14)),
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
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryFixed,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.9),
                                        offset: const Offset(2, 2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      isFullBloom ? '🌺' : '🌱',
                                      style: const TextStyle(fontSize: 26),
                                    ),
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
                                    const Icon(Icons.eco_rounded, size: 15, color: AppColors.primary),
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
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isFullBloom ? '$total/$total done - In Full Bloom! 🌸' : '$completed/$total done',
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
                                  isFullBloom ? AppColors.secondaryContainer : AppColors.primary,
                                ),
                                minHeight: 9,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // "How do you feel today?" Mood Selector Bar (Exact Stitch Screen 4)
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: _moods.map((m) {
                              final isSel = m['label'] == _selectedMood;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedMood = m['label']!),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSel ? Colors.white : Colors.white.withOpacity(0.65),
                                    borderRadius: BorderRadius.circular(16),
                                    border: isSel
                                        ? Border.all(color: AppColors.primary, width: 1.5)
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF9D88CA).withOpacity(isSel ? 0.2 : 0.08),
                                        offset: const Offset(0, 3),
                                        blurRadius: isSel ? 8 : 4,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(m['emoji']!, style: const TextStyle(fontSize: 22)),
                                      const SizedBox(height: 4),
                                      Text(
                                        m['label']!,
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 11,
                                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                                          color: isSel ? AppColors.primary : AppColors.onSurfaceVariant,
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

                      const SizedBox(height: 20),

                      // "Daily Rituals" Section (Exact Stitch)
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiaryContainer.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isFullBloom ? 'All 6 Bloomed 🌸' : 'Flow',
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
                            icon: const Icon(Icons.tune_rounded, size: 14, color: AppColors.primary),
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
                      ),

                      const SizedBox(height: 8),

                      // Ritual Cards
                      ...activeRituals.map((ritual) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => context.go('/ritual/${ritual.id}'),
                            child: ClayCard(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              color: ritual.isCompleted
                                  ? Colors.white.withOpacity(0.95)
                                  : Colors.white.withOpacity(0.85),
                              child: Row(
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
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ritual.name,
                                          style: GoogleFonts.quicksand(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          ritual.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 12,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  IconButton(
                                    icon: const Icon(Icons.mode_comment_outlined, size: 18),
                                    color: AppColors.primaryContainer,
                                    tooltip: 'Add note',
                                    onPressed: () => NoteDialog.show(context, ritual),
                                  ),

                                  GestureDetector(
                                    onTap: () => provider.toggleRitualComplete(ritual.id),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: ritual.isCompleted
                                            ? AppColors.tertiary
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: ritual.isCompleted
                                              ? AppColors.tertiary
                                              : AppColors.outlineVariant,
                                          width: 2,
                                        ),
                                      ),
                                      child: ritual.isCompleted
                                          ? const Icon(Icons.check, color: Colors.white, size: 16)
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 12),

                      // Variant Demo Strip (Screen 11 & Screen 12 switcher)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => provider.triggerChimes(),
                              icon: const Text('🎐'),
                              label: Text('Kawaii Chimes', style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w700)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.7),
                                side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                if (isFullBloom) {
                                  setState(() => _showConfettiBanner = false);
                                } else {
                                  provider.completeAllForFullBloomDemo();
                                  setState(() => _showConfettiBanner = true);
                                }
                              },
                              icon: const Text('🌸'),
                              label: Text(isFullBloom ? 'Reset Rituals' : 'Full Bloom (6/6)', style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w700)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isFullBloom ? AppColors.secondary : AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.7),
                                side: BorderSide(color: isFullBloom ? AppColors.secondary : AppColors.primary.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                const BottomNavBar(currentIndex: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
'''

with open(os.path.join(base, 'screens', 'home', 'home_dashboard_screen.dart'), 'w', encoding='utf-8') as f:
    f.write(home_code)
print("Updated home_dashboard_screen.dart")
