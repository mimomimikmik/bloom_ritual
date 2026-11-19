import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bloom_provider.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'package:intl/intl.dart';

class RitualStatisticsScreen extends StatefulWidget {
  const RitualStatisticsScreen({super.key});

  @override
  State<RitualStatisticsScreen> createState() => _RitualStatisticsScreenState();
}

class _RitualStatisticsScreenState extends State<RitualStatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    // Data Dinamis
    final completedToday = provider.completedCount;
    final totalRituals = provider.totalCount;
    final consistencyPercent =
        totalRituals > 0 ? (completedToday / totalRituals * 100).round() : 0;
    final streakDays = provider.streakDays;

    final weeklyData = provider.last7DaysCompleted;
    final monthlyData = provider.last4WeeksCompleted;
    final ritualBreakdown = provider.ritualBreakdown;

    // 🔥 FIX: cari ritual dengan persentase tertinggi tanpa reduce
    Map<String, dynamic>? faithfulRitual;
    if (ritualBreakdown.isNotEmpty) {
      faithfulRitual = ritualBreakdown.first;
      for (final item in ritualBreakdown) {
        final currentPercent = (item['percent'] as num?)?.toDouble() ?? 0.0;
        final bestPercent =
            (faithfulRitual?['percent'] as num?)?.toDouble() ?? 0.0;
        if (currentPercent > bestPercent) {
          faithfulRitual = item;
        }
      }
    }

    // 🔥 FIX: maxY grafik 7 hari dibuat dinamis
    final maxWeekly =
        weeklyData.isNotEmpty ? weeklyData.reduce((a, b) => a > b ? a : b) : 10;
    final maxY = (maxWeekly < 5 ? 5 : maxWeekly + 2).toDouble();

    final now = DateTime.now();
    final dayLabels = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return DateFormat('E').format(date);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      body: Stack(
        children: [
          // 🔽 1. BACKGROUND GAMBAR
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color(0xFFFAF8FC)),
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
                    const Color(0xFFFAF8FC).withOpacity(0.78),
                    const Color(0xFFFAF8FC).withOpacity(0.45),
                    const Color(0xFFFAF8FC).withOpacity(0.82),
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
                // --- HEADER & FILTER ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Bloom Stats ',
                                style: GoogleFonts.quicksand(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D243B),
                                ),
                              ),
                              const Text('🌸', style: TextStyle(fontSize: 20)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Watching your habits blossom\ngently',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 12,
                              color: const Color(0xFF7A7186),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                      // 👇 FILTER DROPDOWN
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          final now = DateTime.now();
                          if (value == 'This Week') {
                            provider.setDateFilter(
                                now.subtract(const Duration(days: 7)), value);
                          } else if (value == 'This Month') {
                            provider.setDateFilter(
                                now.subtract(const Duration(days: 30)), value);
                          } else if (value == 'All Time') {
                            provider.setDateFilter(DateTime(2020), value);
                          }
                        },
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        color: Colors.white,
                        itemBuilder: (context) => [
                          _buildMenuItem('This Week', provider.filterLabel),
                          _buildMenuItem('This Month', provider.filterLabel),
                          _buildMenuItem('All Time', provider.filterLabel),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFF9D88CA).withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Text(
                                provider.filterLabel,
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D243B),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down,
                                  size: 16, color: Color(0xFF2D243B)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    children: [
                      // --- KARTU STATISTIK ATAS ---
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: '🍃',
                              iconBgColor: const Color(0xFFE6F4EA),
                              value: '$completedToday',
                              valueColor: const Color(0xFF246A55),
                              label: 'COMPLETED',
                              subLabel: 'Sprout bloomed!',
                              subLabelIcon: '🌱',
                              badgeText: 'Today',
                              badgeBgColor: const Color(0xFFF5F5F5),
                              badgeTextColor: const Color(0xFF7A7186),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: '✨',
                              iconBgColor: const Color(0xFFF0EBF5),
                              value: '$consistencyPercent%',
                              valueColor: const Color(0xFF675492),
                              label: 'CONSISTENCY',
                              subLabel: 'Starting warm',
                              subLabelIcon: '📈',
                              badgeText: '+5%',
                              badgeBgColor: const Color(0xFFF0EBF5),
                              badgeTextColor: const Color(0xFF9D88CA),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 100.ms),

                      const SizedBox(height: 12),

                      // --- BARIS 2: STREAK & FAITHFUL ---
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.88),
                                borderRadius: BorderRadius.circular(30),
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
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFFF0E5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Text('🔥',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Current Streak',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF2D243B),
                                          ),
                                        ),
                                        Text(
                                          '$streakDays Day gentle rhythm',
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 9,
                                            color: const Color(0xFF7A7186),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.88),
                                borderRadius: BorderRadius.circular(30),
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
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF7E8F0),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Text('💖',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Faithful: ${faithfulRitual != null ? faithfulRitual['name'] : 'None'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.nunitoSans(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF9D88CA),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 16),

                      // --- GRAFIK 7 HARI TERAKHIR ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.88),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9D88CA).withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Last 7 Days Flow ',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF2D243B),
                                      ),
                                    ),
                                    const Text('🌿',
                                        style: TextStyle(fontSize: 14)),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0EBF5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${weeklyData.isNotEmpty ? weeklyData.last : 0} bloomed',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF5D4F7A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 150,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    show: true,
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                top: 10.0),
                                            child: Text(
                                              dayLabels[value.toInt()],
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF7A7186),
                                              ),
                                            ),
                                          );
                                        },
                                        reservedSize: 30,
                                      ),
                                    ),
                                    leftTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    topTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  minX: 0,
                                  maxX: 6,
                                  minY: 0,
                                  maxY: maxY,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: List.generate(
                                          7,
                                          (i) => FlSpot(
                                              i.toDouble(),
                                              weeklyData.length > i
                                                  ? weeklyData[i].toDouble()
                                                  : 0)),
                                      isCurved: true,
                                      color: const Color(0xFF9D88CA),
                                      barWidth: 3,
                                      isStrokeCapRound: true,
                                      dotData: FlDotData(
                                        show: true,
                                        getDotPainter:
                                            (spot, percent, barData, index) {
                                          return FlDotCirclePainter(
                                            radius: 3,
                                            color: Colors.white,
                                            strokeWidth: 2,
                                            strokeColor:
                                                const Color(0xFF9D88CA),
                                          );
                                        },
                                      ),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFF9D88CA)
                                                .withOpacity(0.2),
                                            const Color(0xFF9D88CA)
                                                .withOpacity(0.0),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms),

                      const SizedBox(height: 16),

                      // --- LAST 4 WEEKS BLOOM ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.88),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9D88CA).withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Last 4 Weeks Bloom ',
                                          style: GoogleFonts.quicksand(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF2D243B),
                                          ),
                                        ),
                                        const Text('🌸',
                                            style: TextStyle(fontSize: 14)),
                                      ],
                                    ),
                                    Text(
                                      'Monthly habit growth journey',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 11,
                                        color: const Color(0xFF7A7186),
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(Icons.bar_chart_rounded,
                                    size: 20, color: Color(0xFFFFB38E)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 100,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: (monthlyData.isNotEmpty
                                          ? (monthlyData.reduce(
                                                  (a, b) => a > b ? a : b) +
                                              5)
                                          : 20)
                                      .toDouble(),
                                  barTouchData: BarTouchData(enabled: false),
                                  titlesData: FlTitlesData(
                                    show: true,
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8.0),
                                            child: Text(
                                              'Wk ${value.toInt() + 1}',
                                              style: GoogleFonts.nunitoSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF7A7186),
                                              ),
                                            ),
                                          );
                                        },
                                        reservedSize: 24,
                                      ),
                                    ),
                                    leftTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    topTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                  ),
                                  gridData: FlGridData(show: false),
                                  borderData: FlBorderData(show: false),
                                  barGroups: List.generate(4, (i) {
                                    return BarChartGroupData(
                                      x: i,
                                      barRods: [
                                        BarChartRodData(
                                          toY: monthlyData.length > i
                                              ? monthlyData[i].toDouble()
                                              : 0,
                                          width: 16,
                                          color: const Color(0xFFFFB38E),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E5),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  "You're building gentle momentum, ${provider.displayName}! 🌸",
                                  style: GoogleFonts.nunitoSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFD98B5B),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 400.ms),

                      const SizedBox(height: 16),

                      // --- PETALS BLOOMED ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.88),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9D88CA).withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Petals Bloomed ',
                                      style: GoogleFonts.quicksand(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF2D243B),
                                      ),
                                    ),
                                    const Text('🌸',
                                        style: TextStyle(fontSize: 14)),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0EBF5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${ritualBreakdown.length} Rituals',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF5D4F7A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (ritualBreakdown.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: Text(
                                    'Belum ada ritual yang tercatat 🌱',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 11,
                                      color: const Color(0xFF7A7186),
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...ritualBreakdown
                                  .map((data) => _buildProgressBar(
                                        data['name'] ?? 'Ritual',
                                        data['emoji'] ?? '🌸',
                                        (data['percent'] as num?)?.toDouble() ??
                                            0.0,
                                        (data['color'] as Color?) ??
                                            const Color(0xFF9D88CA),
                                      )),
                          ],
                        ),
                      ).animate().fadeIn(delay: 500.ms),

                      const SizedBox(height: 16),

                      // --- DAILY SOFT WHISPER ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E5),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('💌', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'DAILY SOFT WHISPER',
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                          color: const Color(0xFFD98B5B),
                                        ),
                                      ),
                                      const Icon(Icons.chevron_left,
                                          size: 14, color: Color(0xFFD98B5B)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '"Consistency isn\'t perfection — it\'s returning to yourself with love."',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2D243B),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 600.ms),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
                const BottomNavBar(currentIndex: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper untuk Dropdown Item
  PopupMenuItem<String> _buildMenuItem(String value, String current) {
    return PopupMenuItem(
      value: value,
      child: Text(
        value,
        style: GoogleFonts.nunitoSans(
          fontSize: 13,
          fontWeight: value == current ? FontWeight.w700 : FontWeight.w500,
          color: value == current
              ? const Color(0xFF9D88CA)
              : const Color(0xFF2D243B),
        ),
      ),
    );
  }

  // Widget bantuan untuk Kartu Statistik Atas
  Widget _buildStatCard({
    required String icon,
    required Color iconBgColor,
    required String value,
    required Color valueColor,
    required String label,
    required String subLabel,
    required String subLabelIcon,
    String? badgeText,
    Color? badgeBgColor,
    Color? badgeTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D88CA).withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration:
                    BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
                child: Center(
                    child: Text(icon, style: const TextStyle(fontSize: 16))),
              ),
              if (badgeText != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeText,
                    style: GoogleFonts.nunitoSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.quicksand(
                fontSize: 28, fontWeight: FontWeight.w700, color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.nunitoSans(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: const Color(0xFF5D4F7A),
            ),
          ),
          Row(
            children: [
              Text(subLabelIcon, style: const TextStyle(fontSize: 9)),
              const SizedBox(width: 2),
              Text(
                subLabel,
                style: GoogleFonts.nunitoSans(
                    fontSize: 9, color: const Color(0xFFA093B8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget bantuan untuk Progress Bar
  Widget _buildProgressBar(
      String name, String emoji, double progress, Color color) {
    // Pastikan progress antara 0.0 - 1.0
    final safeProgress = progress.clamp(0.0, 1.0);
    final percentText = (safeProgress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunitoSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D243B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percentText%',
                style: GoogleFonts.quicksand(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: safeProgress,
              backgroundColor: const Color(0xFFF0EBF5),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
