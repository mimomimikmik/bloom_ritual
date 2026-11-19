import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:go_router/go_router.dart';

class RitualHistoryScreen extends StatefulWidget {
  const RitualHistoryScreen({super.key});

  @override
  State<RitualHistoryScreen> createState() => _RitualHistoryScreenState();
}

class _RitualHistoryScreenState extends State<RitualHistoryScreen> {
  String _selectedFilter = 'All History';

  final List<String> _filters = ['All History', 'This Week', 'Favorites 💖'];

  // Daftar hari dalam seminggu untuk kalender mini
  List<Map<String, dynamic>> get _weekDays {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));

    final icons = ['✨', '🌸', '🌟', '🌱', '✨', '🌸', '🌱'];

    return List.generate(7, (index) {
      final date = startOfWeek.add(Duration(days: index));
      final isToday = date.day == now.day &&
          date.month == now.month &&
          date.year == now.year;

      return {
        'day': DateFormat('E').format(date).substring(0, 1),
        'date': date.day.toString(),
        'icon': isToday ? '🌱' : icons[index],
        'isActive': isToday,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // 🔽 1. BACKGROUND GAMBAR
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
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
              ),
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
                    AppColors.gradientTop.withOpacity(0.72),
                    AppColors.gradientMid.withOpacity(0.42),
                    AppColors.gradientBottom.withOpacity(0.78),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // 🔽 3. KONTEN
          SafeArea(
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
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/home');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF9D88CA)
                                        .withOpacity(0.15),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 20,
                                  color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('📜 ',
                                      style: TextStyle(fontSize: 24)),
                                  Text(
                                    'Ritual History',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Every single petal you tended along your gentle path ✨',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideX(begin: -0.1, end: 0),

                // ===== FILTER CHIPS =====
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSel = filter == _selectedFilter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppColors.primaryContainer
                                  : Colors.white.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF9D88CA).withOpacity(0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Row(
                                children: [
                                  if (index == 0)
                                    const Icon(Icons.calendar_view_day,
                                        size: 14, color: Colors.white),
                                  if (index == 1)
                                    const Icon(Icons.date_range,
                                        size: 14, color: AppColors.onSurface),
                                  if (index == 0) const SizedBox(width: 6),
                                  if (index == 1) const SizedBox(width: 6),
                                  Text(
                                    filter,
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 13,
                                      fontWeight: isSel
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSel
                                          ? Colors.white
                                          : AppColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    children: [
                      // ===== MINI CALENDAR =====
                      ClayCard(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white.withOpacity(0.92),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_month_rounded,
                                        size: 20, color: AppColors.primary),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat('MMMM yyyy')
                                          .format(DateTime.now()),
                                      style: GoogleFonts.quicksand(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryFixed,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Week ${((DateTime.now().day - 1) / 7).ceil() + 1} 🌸',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: _weekDays.map((day) {
                                final isActive = day['isActive'] == true;
                                return Column(
                                  children: [
                                    Text(
                                      day['day'],
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 12,
                                        fontWeight: isActive
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isActive
                                            ? AppColors.primary
                                            : AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? AppColors.primaryContainer
                                            : AppColors.surfaceContainerLow,
                                        shape: BoxShape.circle,
                                        boxShadow: isActive
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withOpacity(0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          day['date'],
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 13,
                                            fontWeight: isActive
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isActive
                                                ? Colors.white
                                                : AppColors.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      day['icon'],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 100.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 16),

                      // ===== TIMELINE DINAMIS BERDASARKAN FILTER =====
                      ...(() {
                        final filteredDates =
                            provider.getFilteredHistoryDates(_selectedFilter);

                        if (filteredDates.isEmpty) {
                          return [
                            ClayCard(
                              padding: const EdgeInsets.all(20),
                              color: Colors.white.withOpacity(0.92),
                              child: Column(
                                children: [
                                  const Text('🌱',
                                      style: TextStyle(fontSize: 32)),
                                  const SizedBox(height: 10),
                                  Text(
                                    _selectedFilter == 'Favorites 💖'
                                        ? 'No favorite rituals completed yet.'
                                        : _selectedFilter == 'This Week'
                                            ? 'No rituals completed this week yet.'
                                            : 'No history yet. Complete a ritual to start!',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Every small step counts toward your full blossom 🌸',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 200.ms)
                                .slideY(begin: 0.1, end: 0),
                            const SizedBox(height: 16),
                          ];
                        }

                        return filteredDates.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final date = entry.value;
                          final today = DateTime.now();
                          final isToday = date.year == today.year &&
                              date.month == today.month &&
                              date.day == today.day;

                          final items = _selectedFilter == 'Favorites 💖'
                              ? provider.getFavoriteRitualsOn(date)
                              : provider.getRitualsWithStatusOn(date);
                          final completedCount =
                              items.where((e) => e.value).length;
                          final totalCount = items.length;

                          final dateLabel =
                              DateFormat('EEEE, MMM d').format(date);
                          final dateFull =
                              DateFormat('EEEE, MMM d, yyyy').format(date);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ClayCard(
                              padding: const EdgeInsets.all(16),
                              color: Colors.white.withOpacity(0.92),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            if (isToday)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryFixed,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  'Today 🌸',
                                                  style: GoogleFonts.nunitoSans(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                            if (isToday)
                                              const SizedBox(width: 10),
                                            Flexible(
                                              child: Text(
                                                isToday ? dateLabel : dateFull,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.quicksand(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.onSurface,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: completedCount == totalCount &&
                                                  totalCount > 0
                                              ? AppColors.secondaryFixed
                                              : AppColors.primaryFixed,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '$completedCount/$totalCount bloomed 🌸',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                completedCount == totalCount &&
                                                        totalCount > 0
                                                    ? AppColors.secondary
                                                    : AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: items.map((e) {
                                      return _buildChip(e.key.name, e.value);
                                    }).toList(),
                                  ),
                                  if (items.any((e) => provider
                                      .getDailyNotesFor(date, e.key.id)
                                      .isNotEmpty)) ...[
                                    const SizedBox(height: 12),
                                    ...items.expand((e) {
                                      final notes = provider.getDailyNotesFor(
                                          date, e.key.id);
                                      return notes.take(1).map((note) {
                                        return Container(
                                          margin:
                                              const EdgeInsets.only(bottom: 6),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color:
                                                AppColors.surfaceContainerLow,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(Icons.edit_note,
                                                  size: 18,
                                                  color: AppColors.secondary),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  '"$note"',
                                                  style: GoogleFonts.nunitoSans(
                                                    fontSize: 12,
                                                    fontStyle: FontStyle.italic,
                                                    color: AppColors
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      });
                                    }),
                                  ],
                                ],
                              ),
                            )
                                .animate()
                                .fadeIn(delay: (200 + idx * 100).ms)
                                .slideY(begin: 0.1, end: 0),
                          );
                        }).toList();
                      })(),

                      const SizedBox(height: 8),

                      // ===== KARTU EXPORT =====
                      ClayCard(
                        padding: const EdgeInsets.all(20),
                        color: AppColors.surfaceContainerLow.withOpacity(0.92),
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: const BoxDecoration(
                                color: AppColors.tertiaryFixed,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child:
                                    Text('🌱', style: TextStyle(fontSize: 30)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Want to see earlier memories? 🌱',
                              style: GoogleFonts.quicksand(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Your gentle journey began this week. Every small step counts toward your full blossom.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunitoSans(
                                fontSize: 13,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  final totalDays =
                                      provider.historyDates.length;
                                  final totalRituals = provider.historyDates
                                      .map((d) => provider
                                          .getCompletedRitualsOn(d)
                                          .length)
                                      .fold<int>(0, (a, b) => a + b);

                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(24)),
                                      title: Row(
                                        children: [
                                          const Text('💌',
                                              style: TextStyle(fontSize: 24)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Ritual Journey',
                                              style: GoogleFonts.quicksand(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Your gentle journey summary:',
                                            style: GoogleFonts.nunitoSans(
                                              fontSize: 13,
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          _buildExportRow('📅', 'Active Days',
                                              '$totalDays'),
                                          _buildExportRow(
                                              '🌸',
                                              'Rituals Completed',
                                              '$totalRituals'),
                                          _buildExportRow('✨', 'Blooms Earned',
                                              '${provider.totalBloomsEarned}'),
                                          _buildExportRow('🔥', 'Streak',
                                              '${provider.streakDays} days'),
                                          const SizedBox(height: 8),
                                          Text(
                                            'A copy of your journey has been prepared. Share it with someone you love 💖',
                                            style: GoogleFonts.nunitoSans(
                                              fontSize: 11,
                                              fontStyle: FontStyle.italic,
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(),
                                          child: Text(
                                            'Close',
                                            style: GoogleFonts.quicksand(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final provider =
                                                context.read<BloomProvider>();
                                            final totalDays =
                                                provider.historyDates.length;
                                            final totalRituals = provider
                                                .historyDates
                                                .map((d) => provider
                                                    .getCompletedRitualsOn(d)
                                                    .length)
                                                .fold<int>(0, (a, b) => a + b);
                                            final blooms =
                                                provider.totalBloomsEarned;
                                            final streak = provider.streakDays;

                                            final doc = pw.Document();
                                            doc.addPage(
                                              pw.Page(
                                                pageFormat: PdfPageFormat.a4,
                                                build: (pw.Context context) {
                                                  return pw.Center(
                                                    child: pw.Column(
                                                      mainAxisAlignment: pw
                                                          .MainAxisAlignment
                                                          .center,
                                                      children: [
                                                        pw.Text(
                                                            'Ritual Journey',
                                                            style: pw.TextStyle(
                                                                fontSize: 30)),
                                                        pw.SizedBox(height: 20),
                                                        pw.Text(
                                                            'Active Days: $totalDays',
                                                            style: pw.TextStyle(
                                                                fontSize: 18)),
                                                        pw.Text(
                                                            'Rituals Completed: $totalRituals',
                                                            style: pw.TextStyle(
                                                                fontSize: 18)),
                                                        pw.Text(
                                                            'Blooms Earned: $blooms',
                                                            style: pw.TextStyle(
                                                                fontSize: 18)),
                                                        pw.Text(
                                                            'Streak: $streak days',
                                                            style: pw.TextStyle(
                                                                fontSize: 18)),
                                                        pw.SizedBox(height: 30),
                                                        pw.Text(
                                                            'A copy of your journey has been prepared. Share it with someone you love 💖',
                                                            textAlign: pw
                                                                .TextAlign
                                                                .center),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                            );

                                            final output =
                                                await getTemporaryDirectory();
                                            final file = File(
                                                '${output.path}/ritual_journey.pdf');
                                            await file
                                                .writeAsBytes(await doc.save());

                                            Navigator.of(context).pop();
                                            await SharePlus.instance.share(
                                              ShareParams(
                                                text: 'My Ritual Journey 🌸',
                                                files: [XFile(file.path)],
                                                subject:
                                                    'Ritual Journey Export',
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20)),
                                          ),
                                          child: Text(
                                            'Confirm Export',
                                            style: GoogleFonts.quicksand(
                                                fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.forward_to_inbox_rounded,
                                    size: 18),
                                label: Text(
                                  'Export Ritual Journey 💌',
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryContainer,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  elevation: 4,
                                  shadowColor:
                                      AppColors.primary.withOpacity(0.3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 500.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                const BottomNavBar(currentIndex: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.tertiaryFixed.withOpacity(0.4)
            : AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDone)
            const Icon(Icons.check, size: 12, color: AppColors.tertiary),
          if (isDone) const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.nunitoSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDone ? AppColors.tertiary : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportRow(String emoji, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.nunitoSans(
                fontSize: 13,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
