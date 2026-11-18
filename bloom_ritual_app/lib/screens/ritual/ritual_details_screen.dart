import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/clay_card.dart';
import '../shared/note_dialog.dart';
import '../../models/ritual.dart';
import 'package:flutter/services.dart';

class RitualDetailsScreen extends StatefulWidget {
  final String ritualId;

  const RitualDetailsScreen({super.key, required this.ritualId});

  @override
  State<RitualDetailsScreen> createState() => _RitualDetailsScreenState();
}

class _RitualDetailsScreenState extends State<RitualDetailsScreen> {
  // Daftar charm (icon name + label)
  final List<Map<String, String>> _charms = [
    {'icon': 'water_drop', 'label': 'Water Drop'},
    {'icon': 'local_florist', 'label': 'Local Florist'},
    {'icon': 'auto_awesome', 'label': 'Auto Awesome'},
    {'icon': 'emoji_food_beverage', 'label': 'Food Beverage'},
    {'icon': 'menu_book', 'label': 'Menu Book'},
    {'icon': 'self_improvement', 'label': 'Self Improvement'},
  ];

  // 🔥 State untuk soundscape yang dipilih
  String _selectedSoundscape = 'Soft Harp 🎶';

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
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    debugPrint("🔍 RITUAL DETAILS REBUILD: ID = ${widget.ritualId}");

    final ritual = provider.getRitualById(widget.ritualId);

    if (ritual == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🌸', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                'Ritual not found',
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      );
    }

    final isHydration = ritual.isHydrationRitual;
    final counterEmoji = ritual.counterEmoji ?? '✨';
    final counterUnit = ritual.counterUnit ?? 'step';

    final cadence = provider.getCadence(ritual.id);
    final targetCount = provider.getTargetCount(ritual.id);
    final completedCount = provider.getCompletedCount(ritual.id);
    final reminderTime = provider.getReminderTime(ritual.id);
    final currentCharm = provider.getCharm(ritual.id);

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
                // ===== HEADER BAR =====
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 16, color: AppColors.primary),
                        label: Text(
                          'Back to Rituals',
                          style: GoogleFonts.quicksand(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.85),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              ritual.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 22,
                              color: ritual.isFavorite
                                  ? Colors.redAccent
                                  : AppColors.primary,
                            ),
                            onPressed: () {
                              context
                                  .read<BloomProvider>()
                                  .toggleFavorite(ritual.id);
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            icon: const Icon(Icons.mode_comment_outlined,
                                size: 22, color: AppColors.primary),
                            tooltip: 'Add note',
                            onPressed: () => NoteDialog.show(context, ritual),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ===== SCROLLABLE CONTENT =====
                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    children: [
                      // ===== HERO CARD =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: Colors.white.withOpacity(0.92),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: ritual.color.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: ritual.color.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(ritual.emoji,
                                        style: const TextStyle(fontSize: 32)),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.tertiaryFixed
                                              .withOpacity(0.3),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration: const BoxDecoration(
                                                color: AppColors.tertiary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${ritual.category} • Daily Habit',
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.tertiary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        ritual.name,
                                        style: GoogleFonts.quicksand(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        ritual.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 13,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // ===== HERO STATS =====
                            Row(
                              children: [
                                _buildHeroStat(
                                  emoji: '🔥',
                                  value: '${provider.streakDays} Days',
                                  label: 'Current Streak',
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 12),
                                _buildHeroStat(
                                  emoji: '🌸',
                                  value: '${provider.totalBloomsEarned} Total',
                                  label: 'Blooms Sealed',
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                _buildHeroStat(
                                  emoji: '🌿',
                                  value: '+5 Petals',
                                  label: 'Reward Value',
                                  color: AppColors.tertiary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.1, end: 0),

                      // 🔥 JARAK DIPERBESAR (sebelumnya tidak ada jarak)
                      const SizedBox(height: 24),

                      // ===== NOTES CARD (RITUAL REFLECTIONS) =====
                      _buildNotesCard(context, provider, ritual),

                      // 🔥 JARAK DIPERBESAR
                      const SizedBox(height: 24),

                      // ===== SOUNDSCAPE SELECTOR (DIPINDAH KE ATAS START BUTTON) =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: Colors.white.withOpacity(0.92),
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 40,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _soundscapes.length,
                                itemBuilder: (context, index) {
                                  final s = _soundscapes[index];
                                  final isSel =
                                      s['name'] == _selectedSoundscape;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedSoundscape = s['name']!;
                                      });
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
                      )
                          .animate()
                          .fadeIn(delay: 50.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 20),

                      // ===== TARGET INTAKE & CADENCE =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: Colors.white.withOpacity(0.92),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isHydration
                                          ? 'Target Intake'
                                          : 'Daily Target',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isHydration
                                          ? '250ml per refreshing glass'
                                          : '$targetCount $counterUnit per day',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                // Counter controls
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      _buildCounterBtn(
                                        icon: Icons.remove,
                                        onTap: () {
                                          final current = provider
                                              .getTargetCount(ritual.id);
                                          if (current > 1) {
                                            provider.setTargetCount(
                                                ritual.id, current - 1);
                                          }
                                        },
                                        isPrimary: false,
                                      ),
                                      SizedBox(
                                        width: 36,
                                        child: Center(
                                          child: Text(
                                            '$targetCount',
                                            style: GoogleFonts.quicksand(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      _buildCounterBtn(
                                        icon: Icons.add,
                                        onTap: () {
                                          final current = provider
                                              .getTargetCount(ritual.id);
                                          if (current < 50) {
                                            provider.setTargetCount(
                                                ritual.id, current + 1);
                                          }
                                        },
                                        isPrimary: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Cadence Frequency',
                              style: GoogleFonts.nunitoSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // ===== CADENCE =====
                            Row(
                              children:
                                  ['Everyday', 'Weekdays', 'Custom'].map((cad) {
                                final isSel = cad == cadence;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        provider.setCadence(ritual.id, cad),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isSel
                                            ? AppColors.primary
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isSel
                                              ? AppColors.primary
                                              : AppColors.outlineVariant
                                                  .withOpacity(0.5),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          cad,
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 12,
                                            fontWeight: isSel
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isSel
                                                ? Colors.white
                                                : AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                            // ===== GENTLE REMINDER =====
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: AppColors.secondaryFixed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.notifications_active_rounded,
                                      color: AppColors.secondary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Gentle Reminder',
                                          style: GoogleFonts.quicksand(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          'Kawaii Harp Chime active',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 12,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _showTimePicker(context,
                                        ritual.id, reminderTime, provider),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.05),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.access_time,
                                              size: 14,
                                              color: AppColors.primary),
                                          const SizedBox(width: 6),
                                          Text(
                                            reminderTime,
                                            style: GoogleFonts.quicksand(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 100.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 20),

                      // ===== RITUAL CHARM & AURA =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: Colors.white.withOpacity(0.92),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Ritual Charm & Aura',
                                  style: GoogleFonts.quicksand(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  'Preview: $currentCharm',
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: _charms.map((charm) {
                                final iconName = charm['icon']!;
                                final label = charm['label']!;
                                final isSelected = currentCharm == label;
                                final iconData = _getIconData(iconName);

                                return GestureDetector(
                                  onTap: () =>
                                      provider.setCharm(ritual.id, label),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.tertiaryFixed
                                          : AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(14),
                                      border: isSelected
                                          ? Border.all(
                                              color: AppColors.tertiary,
                                              width: 1.5)
                                          : null,
                                    ),
                                    child: Icon(
                                      iconData,
                                      size: 22,
                                      color: isSelected
                                          ? AppColors.tertiary
                                          : AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 200.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 20),

                      // ===== DAILY BLOOM TRACK =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: Colors.white.withOpacity(0.92),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.favorite_border_rounded,
                                        size: 18, color: AppColors.secondary),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Daily Bloom Track',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '$completedCount of $targetCount $counterUnit',
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.tertiary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // ===== COUNTER DINAMIS =====
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(targetCount, (idx) {
                                final isFilled = idx < completedCount;
                                return GestureDetector(
                                  onTap: () => provider.setCompletedCount(
                                      ritual.id, idx + 1),
                                  child: Container(
                                    width: targetCount > 10 ? 20 : 32,
                                    height: targetCount > 10 ? 34 : 42,
                                    decoration: BoxDecoration(
                                      color: isFilled
                                          ? AppColors.tertiaryFixed
                                          : AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isFilled
                                            ? AppColors.tertiary
                                            : AppColors.outlineVariant,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        isFilled ? counterEmoji : '○',
                                        style: TextStyle(
                                          fontSize: isFilled ? 16 : 14,
                                          color: AppColors.outlineVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 20),
                            // ===== QUOTE DINAMIS =====
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryFixed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.format_quote_rounded,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '"${ritual.quote ?? "Every small petal counts toward your garden."}"',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 13,
                                            fontStyle: FontStyle.italic,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '--- ${ritual.quoteAuthor ?? "Bloom Companion"}',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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

                // ===== BOTTOM BUTTONS =====
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Column(
                    children: [
                      if (['Mindfulness', 'Movement', 'Wellness', 'Self-Care']
                          .contains(ritual.category)) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // 🔥 Kirim soundscape yang dipilih ke session screen
                              final soundscapeFile = _soundscapes.firstWhere(
                                (s) => s['name'] == _selectedSoundscape,
                                orElse: () => _soundscapes.first,
                              )['file']!;

                              context.push(
                                '/ritual-session/${ritual.id}',
                                extra: soundscapeFile,
                              );
                            },
                            icon: const Icon(Icons.play_circle_fill_rounded,
                                size: 24),
                            label: Text(
                              'Start Ritual Session ✨',
                              style: GoogleFonts.quicksand(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.tertiary,
                              foregroundColor: Colors.white,
                              elevation: 6,
                              shadowColor: AppColors.tertiary.withOpacity(0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            provider.incrementCompletedCount(ritual.id);
                            if (provider.hapticsEnabled)
                              HapticFeedback.selectionClick();
                            if (provider.soundEnabled) provider.triggerChimes();
                          },
                          icon: Icon(
                            isHydration
                                ? Icons.water_drop_rounded
                                : Icons.add_circle_rounded,
                            size: 22,
                          ),
                          label: Text(
                            isHydration
                                ? 'Log Sip & Bloom ✨'
                                : 'Log $counterUnit ✨',
                            style: GoogleFonts.quicksand(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shadowColor: AppColors.primary.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                NoteDialog.show(context, ritual);
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.85),
                                foregroundColor: AppColors.onSurfaceVariant,
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(
                                'Add Note',
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                provider.toggleArchiveRitual(ritual.id);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ritual.isArchived
                                          ? 'Ritual di-unarchive! 🌸'
                                          : 'Ritual Archived! 📦',
                                      style: GoogleFonts.nunitoSans(),
                                    ),
                                    backgroundColor: AppColors.primary,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.85),
                                foregroundColor: ritual.isArchived
                                    ? AppColors.tertiary
                                    : AppColors.error,
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(
                                ritual.isArchived ? 'Unarchive' : 'Archive',
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  // ===== Time picker untuk reminder =====
  Future<void> _showTimePicker(
    BuildContext context,
    String ritualId,
    String currentTime,
    BloomProvider provider,
  ) async {
    final parts = currentTime.split(' ');
    final hm = parts[0].split(':');
    final hour = int.tryParse(hm[0]) ?? 7;
    final minute = int.tryParse(hm[1]) ?? 30;
    final isPm = parts.length > 1 && parts[1] == 'PM';

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: isPm ? (hour % 12) + 12 : hour,
        minute: minute,
      ),
      initialEntryMode: TimePickerEntryMode.dialOnly,
    );

    if (picked != null) {
      final h12 = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      final formatted =
          '${h12.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')} $period';
      provider.setReminderTime(ritualId, formatted);
    }
  }

  // ===== Helper widgets =====
  Widget _buildHeroStat({
    required String emoji,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.quicksand(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(
                fontSize: 10,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon,
            size: 18, color: isPrimary ? Colors.white : AppColors.primary),
      ),
    );
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'water_drop':
        return Icons.water_drop_outlined;
      case 'local_florist':
        return Icons.local_florist_outlined;
      case 'auto_awesome':
        return Icons.auto_awesome_outlined;
      case 'emoji_food_beverage':
        return Icons.emoji_food_beverage_outlined;
      case 'menu_book':
        return Icons.menu_book_outlined;
      case 'self_improvement':
        return Icons.self_improvement_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  // ===== Helper: Notes Card =====
  Widget _buildNotesCard(
    BuildContext context,
    BloomProvider provider,
    Ritual ritual,
  ) {
    final notes = provider.ritualNotes[ritual.id] ?? [];

    return ClayCard(
      padding: const EdgeInsets.all(20),
      color: Colors.white.withOpacity(0.92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.mode_comment_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ritual Reflections',
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  if (notes.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryFixed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${notes.length}',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              TextButton.icon(
                onPressed: () => NoteDialog.show(context, ritual),
                icon: const Icon(Icons.add_rounded,
                    size: 16, color: AppColors.primary),
                label: Text(
                  'Add',
                  style: GoogleFonts.nunitoSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (notes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('🌱', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    'No reflections yet',
                    style: GoogleFonts.quicksand(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Write your first gentle note for this ritual',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunitoSans(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notes.length > 5 ? 5 : notes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        left: BorderSide(
                          color: AppColors.primary
                              .withOpacity(idx == 0 ? 0.8 : 0.3),
                          width: idx == 0 ? 3 : 2,
                        ),
                      ),
                    ),
                    child: Text(
                      notes[idx],
                      style: GoogleFonts.nunitoSans(
                        fontSize: 13,
                        color: AppColors.onSurface,
                        height: 1.35,
                      ),
                    ),
                  );
                },
              ),
            ),
          if (notes.length > 5) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => NoteDialog.show(context, ritual),
                child: Text(
                  'View all ${notes.length} reflections',
                  style: GoogleFonts.nunitoSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }
}
