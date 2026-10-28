import 'package:flutter/material.dart';

import '../theme.dart';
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
    if (mounted) {
      setState(() {
        _nameController.text = name;
        _currentRituals = choices;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveName() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;
    await StorageService.setUserName(newName);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('✅ Nama berhasil disimpan')));
      Navigator.pop(context); // Kembali ke Home agar nama terupdate
    }
  }

  // Buka dialog untuk menambah ritual
  Future<void> _addRitual() async {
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
        title: const Text('Tambah Ritual'),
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
                title: Text(ritual['name']!),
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
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
      if (mounted) {
        // Restart seluruh aplikasi ke halaman paling awal
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (route) => false,
        );
      }
    }
  }

  // Atur Reminder
  Future<void> _setReminder() async {
    // Minta izin dulu
    await NotificationService.requestPermission();
    // Jadwalkan reminder
    await NotificationService.scheduleDailyReminder();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Pengingat harian diaktifkan (24 jam dari sekarang)'),
          backgroundColor: BloomColors.success,
        ),
      );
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

    return Scaffold(
      backgroundColor: BloomColors.bg,
      appBar: AppBar(
        title: const Text('⚙️ Pengaturan'),
        backgroundColor: BloomColors.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ═══ GANTI NAMA ═══
            Text('Nama Panggilan', style: BloomText.heading3),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: BloomColors.bgCard,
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
                    backgroundColor: BloomColors.primary,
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
                Text('Ritual Harianmu', style: BloomText.heading3),
                TextButton.icon(
                  onPressed: _addRitual,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: TextButton.styleFrom(
                    foregroundColor: BloomColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_currentRituals.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BloomColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Belum ada ritual. Tambahkan sekarang!',
                  style: BloomText.caption,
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
                    color: BloomColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text(r['emoji']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(r['name']!, style: BloomText.bodyBold),
                      ),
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
            Text('Pengingat', style: BloomText.heading3),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _setReminder,
              child: Container(
                decoration: BoxDecoration(
                  color: BloomColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: BloomColors.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aktifkan Pengingat Harian',
                            style: BloomText.bodyBold,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Notifikasi muncul tiap 24 jam',
                            style: BloomText.caption,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: BloomColors.textLight,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ═══ DANGER ZONE ═══
            Text(
              'Zona Berbahaya',
              style: BloomText.heading3.copyWith(color: Colors.red),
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
                            style: BloomText.bodyBold.copyWith(
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hapus semua data dan mulai dari awal',
                            style: BloomText.caption,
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
            Center(child: Text('Bloom v1.0.0', style: BloomText.caption)),
          ],
        ),
      ),
    );
  }
}
