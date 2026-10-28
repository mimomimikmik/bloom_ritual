import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:intl/intl.dart';

import '../theme.dart';
import '../models/ritual.dart';
import '../services/storage_service.dart';
import '../widgets/streak_card.dart';
import '../widgets/ritual_tile.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Cantik';
  List<Ritual> _todayRituals = [];
  int _streakCount = 0;
  bool _isLoading = true;

  late ConfettiController _confettiController;

  // Daftar quote harian
  static const List<String> _dailyQuotes = [
    "Kamu tidak harus sempurna, cukup hadir untuk dirimu sendiri.",
    "Me-time bukan kemewahan, itu kebutuhan.",
    "Langkah kecil hari ini adalah perubahan besar esok hari.",
    "Bernapaslah. Kamu sudah melakukan yang terbaik hari ini.",
    "Cintai dirimu seperti kamu mencintai orang lain.",
    "Tidak apa-apa untuk melambat, asal jangan berhenti.",
    "Kamu lebih kuat dari yang kamu kira.",
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _loadData();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // 1. Ambil nama user
    final name = await StorageService.getUserName();

    // 2. Ambil ritual pilihan dari onboarding
    final choices = await StorageService.getRitualChoices();

    // 3. Ambil ritual hari ini yang sudah tersimpan (jika ada)
    final savedToday = await StorageService.getTodayRituals();

    // 4. Bangun list ritual untuk hari ini
    final now = DateTime.now();
    final List<Ritual> todayList = [];

    for (var i = 0; i < choices.length; i++) {
      final choice = choices[i];
      // Cari apakah ritual ini sudah ada di database hari ini
      final existing = savedToday.where((r) => r.name == choice['name']);

      if (existing.isNotEmpty) {
        // Jika sudah ada, pakai data yang sudah ada (biar status isDone tidak hilang)
        todayList.add(existing.first);
      } else {
        // Jika belum ada (hari baru), buat data baru dengan isDone = false
        todayList.add(
          Ritual(
            id: '${now.millisecondsSinceEpoch}_$i',
            name: choice['name']!,
            emoji: choice['emoji']!,
            isDone: false,
            date: now,
          ),
        );
      }
    }

    // 5. Hitung streak (hari berturut-turut)
    final streak = await _calculateStreak();

    if (mounted) {
      setState(() {
        _userName = name;
        _todayRituals = todayList;
        _streakCount = streak;
        _isLoading = false;
      });
    }
  }

  /// Logika sederhana untuk menghitung streak.
  /// Karena kita belum punya tabel history harian, kita asumsikan
  /// jika hari ini semua ritual selesai, streak +1.
  Future<int> _calculateStreak() async {
    // Ambil data streak dari SharedPreferences (kita buat key baru)
    final prefs = await StorageService.getPrefs();
    final lastDateStr = prefs.getString('last_ritual_date');
    final currentStreak = prefs.getInt('streak_count') ?? 0;

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastDateStr == todayStr) {
      return currentStreak; // Sudah dihitung hari ini
    }

    // Jika belum dihitung hari ini, cek apakah kemarin juga full
    final yesterdayStr = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));

    if (lastDateStr == yesterdayStr) {
      return currentStreak; // Streak berlanjut, nanti ditambah saat full
    } else if (lastDateStr != null && lastDateStr != yesterdayStr) {
      // Putus streak
      return 0;
    }

    return currentStreak;
  }

  Future<void> _toggleRitual(int index) async {
    final ritual = _todayRituals[index];
    final wasDone = ritual.isDone;

    setState(() {
      // Toggle status
      _todayRituals[index] = Ritual(
        id: ritual.id,
        name: ritual.name,
        emoji: ritual.emoji,
        isDone: !ritual.isDone,
        date: ritual.date,
      );
    });

    // Simpan perubahan ke storage
    await StorageService.saveRituals(_todayRituals);

    // Cek apakah semua ritual sekarang sudah selesai
    final allDone = _todayRituals.every((r) => r.isDone);

    if (allDone && !wasDone) {
      // Jika baru saja selesai semua, mainkan confetti & update streak
      _confettiController.play();
      await _updateStreakIfComplete();
    }
  }

  Future<void> _updateStreakIfComplete() async {
    final prefs = await StorageService.getPrefs();
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final lastDateStr = prefs.getString('last_ritual_date');

    if (lastDateStr != todayStr) {
      int currentStreak = prefs.getInt('streak_count') ?? 0;

      // Cek apakah kemarin juga complete
      final yesterdayStr = DateFormat('yyyy-MM-dd')
          .format(DateTime.now().subtract(const Duration(days: 1)));

      if (lastDateStr == yesterdayStr) {
        currentStreak++; // Lanjut streak
      } else {
        currentStreak = 1; // Mulai streak baru
      }

      await prefs.setString('last_ritual_date', todayStr);
      await prefs.setInt('streak_count', currentStreak);

      if (mounted) {
        setState(() => _streakCount = currentStreak);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: BloomColors.bg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final completedCount = _todayRituals.where((r) => r.isDone).length;
    final quote = _dailyQuotes[DateTime.now().day % _dailyQuotes.length];
    final todayFormatted = DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(DateTime.now());

    return Scaffold(
      backgroundColor: BloomColors.bg,
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadData,
              color: BloomColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ═══ HEADER ═══
                    _buildHeader(todayFormatted),
                    const SizedBox(height: 32),

                    // ═══ STREAK CARD ═══
                    StreakCard(
                      streakCount: _streakCount,
                      completedToday: completedCount,
                      totalRituals: _todayRituals.length,
                    ),
                    const SizedBox(height: 32),

                    // ═══ RITUAL LIST ═══
                    Text('Ritual Hari Ini', style: BloomText.heading3),
                    const SizedBox(height: 16),

                    if (_todayRituals.isEmpty)
                      _buildEmptyState()
                    else
                      ..._todayRituals.asMap().entries.map((entry) {
                        return RitualTile(
                          ritual: entry.value,
                          onToggle: () => _toggleRitual(entry.key),
                        );
                      }),

                    const SizedBox(height: 32),

                    // ═══ QUOTE HARI INI ═══
                    _buildQuoteCard(quote),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          // ═══ CONFETTI OVERLAY ═══
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                BloomColors.primary,
                BloomColors.accent,
                BloomColors.success,
                Colors.yellow,
                Colors.white,
              ],
              emissionFrequency: 0.05,
              numberOfParticles: 30,
              maxBlastForce: 30,
              minBlastForce: 10,
              gravity: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String dateFormatted) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hai, $_userName! 🌸', style: BloomText.heading2),
              const SizedBox(height: 4),
              Text(
                dateFormatted,
                style: BloomText.caption.copyWith(
                  fontSize: 13,
                  color: BloomColors.textMedium,
                ),
              ),
            ],
          ),
        ),
        // Tombol Settings
        GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
            // Reload data setelah kembali dari settings (jika nama diganti)
            _loadData();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BloomColors.bgCard,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.settings_outlined,
              color: BloomColors.primaryDark,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: BloomColors.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Belum ada ritual', style: BloomText.bodyBold),
          const SizedBox(height: 8),
          Text(
            'Buka Pengaturan untuk memilih ritual pertamamu.',
            textAlign: TextAlign.center,
            style: BloomText.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(String quote) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BloomColors.accent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: BloomColors.accent.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: BloomColors.accent,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            quote,
            textAlign: TextAlign.center,
            style: BloomText.body.copyWith(
              fontStyle: FontStyle.italic,
              color: BloomColors.textDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
