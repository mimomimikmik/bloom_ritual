import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ritual.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, List<Ritual>> _history = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final history = await StorageService.getHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _isLoading = false;
      });
    }
  }

  List<FlSpot> _weeklySpots() {
    final spots = <FlSpot>[];
    final now = DateTime.now();
    for (var i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = DateFormat('yyyy-MM-dd').format(date);
      final rituals = _history[key] ?? [];
      final done = rituals.where((r) => r.isDone).length;
      spots.add(FlSpot((6 - i).toDouble(), done.toDouble()));
    }
    return spots;
  }

  List<FlSpot> _monthlySpots() {
    final spots = <FlSpot>[];
    final now = DateTime.now();
    for (var w = 3; w >= 0; w--) {
      var totalDone = 0;
      for (var d = 0; d < 7; d++) {
        final date = now.subtract(Duration(days: w * 7 + d));
        final key = DateFormat('yyyy-MM-dd').format(date);
        final rituals = _history[key] ?? [];
        totalDone += rituals.where((r) => r.isDone).length;
      }
      spots.add(FlSpot((3 - w).toDouble(), totalDone.toDouble()));
    }
    return spots;
  }

  int _totalDone() {
    var total = 0;
    for (final r in _history.values) {
      total += r.where((x) => x.isDone).length;
    }
    return total;
  }

  int _totalRituals() {
    var total = 0;
    for (final r in _history.values) {
      total += r.length;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bloom.bg,
        body: Center(child: CircularProgressIndicator(color: bloom.primary)),
      );
    }

    final weekly = _weeklySpots();
    final monthly = _monthlySpots();
    final totalDone = _totalDone();
    final totalRituals = _totalRituals();
    final consistency = totalRituals == 0
        ? 0
        : ((totalDone / totalRituals) * 100).round();

    return Scaffold(
      backgroundColor: bloom.bg,
      appBar: AppBar(
        title: const Text('📊 Statistik'),
        backgroundColor: bloom.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    label: 'Total Selesai',
                    value: '$totalDone',
                    emoji: '📈',
                    color: bloom.success,
                    bloom: bloom,
                    text: text,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    label: 'Konsistensi',
                    value: '$consistency%',
                    emoji: '🎯',
                    color: bloom.primary,
                    bloom: bloom,
                    text: text,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('7 Hari Terakhir', style: text.heading3),
            const SizedBox(height: 16),
            _chartCard(weekly, 'H', bloom, text),
            const SizedBox(height: 32),
            Text('4 Minggu Terakhir', style: text.heading3),
            const SizedBox(height: 16),
            _chartCard(monthly, 'M', bloom, text),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required String emoji,
    required Color color,
    required BloomColorTheme bloom,
    required BloomTextStyles text,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.85), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            value,
            style: text.heading1.copyWith(color: Colors.white, fontSize: 26),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: text.caption.copyWith(color: Colors.white.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }

  Widget _chartCard(
    List<FlSpot> spots,
    String xLabel,
    BloomColorTheme bloom,
    BloomTextStyles text,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
      decoration: BoxDecoration(
        color: bloom.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 220,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => FlLine(
                color: bloom.textLight.withOpacity(0.2),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) => Text(
                    value.toInt().toString(),
                    style: text.caption.copyWith(fontSize: 10),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '$xLabel${value.toInt() + 1}',
                      style: text.caption.copyWith(fontSize: 10),
                    ),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: bloom.primary,
                barWidth: 3,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, bar, index) =>
                      FlDotCirclePainter(
                        radius: 4,
                        color: bloom.primary,
                        strokeWidth: 2,
                        strokeColor: bloom.bgCard,
                      ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: bloom.primary.withOpacity(0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
