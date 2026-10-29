import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ritual.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/ritual_tile.dart';
import '../widgets/streak_card.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String _userName = 'Cantik';
  List<Ritual> _todayRituals = [];
  int _streakCount = 0;
  String? _todayMood;
  bool _isLoading = true;

  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  static const List<Map<String, String>> _moods = [
    {'emoji': '😢', 'label': 'Sedih'},
    {'emoji': '😐', 'label': 'Biasa'},
    {'emoji': '🙂', 'label': 'Baik'},
    {'emoji': '😊', 'label': 'Senang'},
    {'emoji': '🤩', 'label': 'Luar biasa'},
  ];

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
    WidgetsBinding.instance.addObserver(this);
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 6),
    );
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confettiController.dispose();
    // Hentikan dulu, lalu lepas native player sepenuhnya
    _audioPlayer.stop();
    _audioPlayer.release();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Saat aplikasi masuk background / di-minimize, hentikan audio
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _audioPlayer.stop();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final name = await StorageService.getUserName();
    final choices = await StorageService.getRitualChoices();
    final savedToday = await StorageService.getTodayRituals();
    final mood = await StorageService.getTodayMood();

    final now = DateTime.now();
    final List<Ritual> todayList = [];

    for (var i = 0; i < choices.length; i++) {
      final choice = choices[i];
      final existing = savedToday.where((r) => r.name == choice['name']);

      if (existing.isNotEmpty) {
        todayList.add(existing.first);
      } else {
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

    final streak = await _calculateStreak();

    if (mounted) {
      setState(() {
        _userName = name;
        _todayRituals = todayList;
        _streakCount = streak;
        _todayMood = mood;
        _isLoading = false;
      });
    }
  }

  Future<int> _calculateStreak() async {
    final prefs = await StorageService.getPrefs();
    final lastDateStr = prefs.getString('last_ritual_date');
    final currentStreak = prefs.getInt('streak_count') ?? 0;

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastDateStr == todayStr) {
      return currentStreak;
    }

    final yesterdayStr = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));

    if (lastDateStr == yesterdayStr) {
      return currentStreak;
    } else if (lastDateStr != null && lastDateStr != yesterdayStr) {
      return 0;
    }

    return currentStreak;
  }

  Future<void> _setMood(String emoji) async {
    setState(() => _todayMood = emoji);
    await StorageService.saveMoodToday(emoji);
  }

  Future<void> _toggleRitual(int index) async {
    final ritual = _todayRituals[index];
    final wasDone = ritual.isDone;

    String? note = ritual.note;
    if (!ritual.isDone) {
      note = await _askNote(ritual.name);
      if (!mounted) return;
    }

    setState(() {
      _todayRituals[index] = Ritual(
        id: ritual.id,
        name: ritual.name,
        emoji: ritual.emoji,
        isDone: !ritual.isDone,
        date: ritual.date,
        note: note,
      );
    });

    await StorageService.saveRituals(_todayRituals);

    final allDone = _todayRituals.every((r) => r.isDone);

    if (allDone && !wasDone) {
      _confettiController.play();
      await _playCelebration();
      await _updateStreakIfComplete();
    }
  }

  Future<void> _playCelebration() async {
    try {
      // Pastikan tidak ada audio lain yang berjalan
      await _audioPlayer.stop();
      // Mainkan dari awal
      await _audioPlayer.play(AssetSource('sounds/celebration.mp3'));
    } catch (_) {
      // sound opsional, abaikan kalau gagal
    }
  }

  Future<String?> _askNote(String ritualName) async {
    final bloom = context.bloomTheme;
    final text = context.bloomText;
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: bloom.bgCard,
        title: Text('Catatan untuk "$ritualName"', style: text.heading3),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 100,
          autofocus: true,
          style: text.body,
          decoration: InputDecoration(
            hintText: 'Misal: pakai serum baru',
            hintStyle: text.caption,
            filled: true,
            fillColor: bloom.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Lewati'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: bloom.primary),
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    return (result == null || result.isEmpty) ? null : result;
  }

  Future<void> _updateStreakIfComplete() async {
    final prefs = await StorageService.getPrefs();
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final lastDateStr = prefs.getString('last_ritual_date');

    if (lastDateStr != todayStr) {
      int currentStreak = prefs.getInt('streak_count') ?? 0;

      final yesterdayStr = DateFormat('yyyy-MM-dd')
          .format(DateTime.now().subtract(const Duration(days: 1)));

      if (lastDateStr == yesterdayStr) {
        currentStreak++;
      } else {
        currentStreak = 1;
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
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bloom.bg,
        body: Center(child: CircularProgressIndicator(color: bloom.primary)),
      );
    }

    final completedCount = _todayRituals.where((r) => r.isDone).length;
    final quote = _dailyQuotes[DateTime.now().day % _dailyQuotes.length];
    final todayFormatted = DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(DateTime.now());

    return Scaffold(
      backgroundColor: bloom.bg,
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadData,
              color: bloom.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(todayFormatted),
                    const SizedBox(height: 32),
                    StreakCard(
                      streakCount: _streakCount,
                      completedToday: completedCount,
                      totalRituals: _todayRituals.length,
                    ),
                    const SizedBox(height: 32),
                    _buildMoodTracker(),
                    const SizedBox(height: 32),
                    Text('Ritual Hari Ini', style: text.heading3),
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
                    _buildQuoteCard(quote),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                bloom.primary,
                bloom.accent,
                bloom.success,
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
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hai, $_userName! 🌸', style: text.heading2),
              const SizedBox(height: 4),
              Text(
                dateFormatted,
                style: text.caption.copyWith(
                  fontSize: 13,
                  color: bloom.textMedium,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );
            _loadData();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bloom.bgCard,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: bloom.primary.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.history, color: bloom.primaryDark, size: 22),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            );
            _loadData();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bloom.bgCard,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: bloom.primary.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.bar_chart, color: bloom.primaryDark, size: 22),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
            _loadData();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bloom.bgCard,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: bloom.primary.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.settings_outlined,
              color: bloom.primaryDark,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMoodTracker() {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bloom.bgCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bloom.primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bagaimana perasaanmu hari ini?', style: text.heading3),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _moods.map((m) {
              final selected = _todayMood == m['emoji'];
              return GestureDetector(
                onTap: () => _setMood(m['emoji']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? bloom.primaryLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? bloom.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(m['emoji']!, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 4),
                      Text(
                        m['label']!,
                        style: text.caption.copyWith(
                          fontSize: 10,
                          color: selected
                              ? bloom.primaryDark
                              : bloom.textMedium,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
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
    );
  }

  Widget _buildEmptyState() {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: bloom.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Belum ada ritual', style: text.bodyBold),
          const SizedBox(height: 8),
          Text(
            'Buka Pengaturan untuk memilih ritual pertamamu.',
            textAlign: TextAlign.center,
            style: text.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(String quote) {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bloom.accent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bloom.accent.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(Icons.format_quote_rounded, color: bloom.accent, size: 32),
          const SizedBox(height: 12),
          Text(
            quote,
            textAlign: TextAlign.center,
            style: text.body.copyWith(
              fontStyle: FontStyle.italic,
              color: bloom.textDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
