import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../providers/theme_provider.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  List<Map<String, String>> _currentRituals = [];
  bool _isLoading = true;

  // ── State untuk reminder ──
  TimeOfDay? _reminderTime;
  bool _reminderActive = false;

  // Daftar ritual master untuk dipilih
  static const List<Map<String, String>> _allAvailableRituals = [
    {'name': 'Minum air 2L', 'emoji': '💧'},
    {'name': 'Journaling', 'emoji': '📖'},
    {'name': 'Skincare', 'emoji': '✨'},
    {'name': 'Stretching 5 menit', 'emoji': '🧘‍♀️'},
    {'name': 'Baca 10 halaman', 'emoji': '📚'},
    {'name': 'Jalan pagi', 'emoji': '🌿'},
    {'name': 'Meditasi', 'emoji': '🌸'},
    {'name': 'No social media 1 jam', 'emoji': '📵'},
    {'name': 'Tidur 8 jam', 'emoji': '🛌'},
    {'name': 'Minum vitamin', 'emoji': '💊'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final name = await StorageService.getUserName();
    final choices = await StorageService.getRitualChoices();

    // Tambahan untuk load reminder
    final prefs = await SharedPreferences.getInstance();
    final savedHour = prefs.getInt(NotificationService.prefsKeyReminderHour);
    final savedMinute = prefs.getInt(
      NotificationService.prefsKeyReminderMinute,
    );
    final isActive = await NotificationService.isDailyReminderActive();

    if (mounted) {
      setState(() {
        _nameController.text = name;
        _currentRituals = choices;
        _isLoading = false;
        if (savedHour != null && savedMinute != null) {
          _reminderTime = TimeOfDay(hour: savedHour, minute: savedMinute);
        }
        _reminderActive = isActive;
      });
    }
  }

  Future<void> _saveName() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;
    await StorageService.setUserName(newName);

    if (!mounted) return;
    final bloom = context.bloomTheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✅ Nama berhasil disimpan'),
        backgroundColor: bloom.success,
      ),
    );
    Navigator.pop(context); // Kembali ke Home agar nama terupdate
  }

  // Buka dialog untuk menambah ritual
  Future<void> _addRitual() async {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    final selectedNames = _currentRituals.map((r) => r['name']).toList();
    final available = _allAvailableRituals
        .where((r) => !selectedNames.contains(r['name']))
        .toList();

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ritual sudah ditambahkan.')),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: bloom.bgCard,
        title: Text('Tambah Ritual', style: text.heading3),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: available.length,
            itemBuilder: (context, index) {
              final ritual = available[index];
              return ListTile(
                leading: Text(
                  ritual['emoji']!,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(ritual['name']!, style: text.bodyBold),
                onTap: () async {
                  setState(() {
                    _currentRituals.add(ritual);
                  });
                  await StorageService.saveRitualChoices(_currentRituals);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // Menghapus ritual
  Future<void> _removeRitual(int index) async {
    setState(() {
      _currentRituals.removeAt(index);
    });
    await StorageService.saveRitualChoices(_currentRituals);
  }

  // Reset Data
  Future<void> _resetData() async {
    final bloom = context.bloomTheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: bloom.bgCard,
        title: const Text('Reset Data?'),
        content: const Text(
          'Semua data (nama, ritual, streak, dan riwayat) akan dihapus permanen. Aplikasi akan kembali ke halaman awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Hapus Semua',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.resetAll();
      await NotificationService.cancelAll();
      if (!mounted) return;
      // Restart seluruh aplikasi ke halaman paling awal
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (route) => false,
      );
    }
  }

  // Atur Reminder
  // Ganti method _setReminder() yang lama dengan ini:
  Future<void> _setReminder() async {
    final bloom = context.bloomTheme;

    final granted = await NotificationService.requestPermission();
    if (!granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚠️ Izin notifikasi ditolak.'),
          backgroundColor: Colors.orange.shade700,
        ),
      );
      return;
    }

    if (!mounted) return;

    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 7, minute: 0),
      helpText: 'Pilih jam pengingat harian',
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.light(
              primary: bloom.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    await NotificationService.scheduleDailyReminder(
      hour: picked.hour,
      minute: picked.minute,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(NotificationService.prefsKeyReminderHour, picked.hour);
    await prefs.setInt(
      NotificationService.prefsKeyReminderMinute,
      picked.minute,
    );

    if (!mounted) return;
    setState(() {
      _reminderTime = picked;
      _reminderActive = true;
    });

    final formatted = DateFormat('HH:mm')
        .format(DateTime(2000, 1, 1, picked.hour, picked.minute));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Pengingat diaktifkan pukul $formatted'),
        backgroundColor: bloom.success,
      ),
    );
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

    return Scaffold(
      backgroundColor: bloom.bg,
      appBar: AppBar(
        title: const Text('⚙️ Pengaturan'),
        backgroundColor: bloom.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ═══ GANTI NAMA ═══
            Text('Nama Panggilan', style: text.heading3),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: text.bodyBold,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: bloom.bgCard,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _saveName,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bloom.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ═══ KELOLA RITUAL ═══
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ritual Harianmu', style: text.heading3),
                TextButton.icon(
                  onPressed: _addRitual,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: TextButton.styleFrom(foregroundColor: bloom.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_currentRituals.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: bloom.bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Belum ada ritual. Tambahkan sekarang!',
                  style: text.caption,
                  textAlign: TextAlign.center,
                ),
              )
            else
              ..._currentRituals.asMap().entries.map((entry) {
                final i = entry.key;
                final r = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: bloom.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text(r['emoji']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(r['name']!, style: text.bodyBold)),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _removeRitual(i),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 32),

            // ═══ REMINDER ═══
            Text('Pengingat', style: text.heading3),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _setReminder,
              child: Container(
                decoration: BoxDecoration(
                  color: bloom.bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: bloom.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aktifkan Pengingat Harian',
                            style: text.bodyBold,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Notifikasi muncul tiap 24 jam',
                            style: text.caption,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: bloom.textLight,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ═══ TEMA WARNA ═══
            Text('Tema Warna', style: text.heading3),
            const SizedBox(height: 12),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return Row(
                  children: BloomColorTheme.allThemes.map((themeOption) {
                    final isActive =
                        themeProvider.currentTheme.name == themeOption.name;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => themeProvider.changeTheme(themeOption),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: themeOption.primaryGradient,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isActive
                                      ? themeOption.primaryDark
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: isActive
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 22,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              themeOption.name,
                              style: text.caption.copyWith(
                                color: isActive
                                    ? themeOption.primaryDark
                                    : bloom.textMedium,
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 32),

            // ═══ DANGER ZONE ═══
            Text(
              'Zona Berbahaya',
              style: text.heading3.copyWith(color: Colors.red),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _resetData,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.delete_forever, color: Colors.red),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reset Semua Data',
                            style: text.bodyBold.copyWith(color: Colors.red),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hapus semua data dan mulai dari awal',
                            style: text.caption,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            Center(child: Text('Bloom v2.0.0', style: text.caption)),
          ],
        ),
      ),
    );
  }
}
