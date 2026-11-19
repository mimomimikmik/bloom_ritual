import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.background),
            ),
          ),

          // 🔽 2. OVERLAY GRADIENT (lebih halus & konsisten)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withOpacity(0.72),
                    AppColors.background.withOpacity(0.42),
                    AppColors.background.withOpacity(0.78),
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
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                size: 20),
                            onPressed: () => context.go('/home'),
                            color: AppColors.primary,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Settings',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.favorite_rounded,
                                      size: 18, color: AppColors.secondary),
                                ],
                              ),
                              Text(
                                'Personalize your cozy sanctuary',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.help_outline_rounded,
                            size: 22, color: AppColors.primary),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              title: Text('Help & FAQ',
                                  style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w700)),
                              content: Text(
                                'Hubungi kami di support@bloomritual.app untuk bantuan lebih lanjut.',
                                style: GoogleFonts.nunitoSans(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: Text('Close',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          );
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ],
                  ),
                ),

                // ===== CONTENT =====
                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      // Companion Card
                      ClayCard(
                        padding: const EdgeInsets.all(18),
                        color: Colors.white.withOpacity(0.92),
                        child: Row(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF9D88CA)
                                        .withOpacity(0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(34),
                                child: Image.asset(
                                  'assets/images/settings_avatar.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) =>
                                      const Center(
                                    child: Text('🌸',
                                        style: TextStyle(fontSize: 32)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryFixed,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Companion',
                                      style: GoogleFonts.nunitoSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tania & Blossom',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Caring since Oct 2026 · 14 Blooms',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ===== BENTO ROW 1: TEMA & CHIMES =====
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectionTile(
                              context,
                              icon: Icons.palette_outlined,
                              title: provider.selectedTheme,
                              subtitle: 'Ganti Palet Warna',
                              onTap: () => _showThemePicker(context, provider),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSelectionTile(
                              context,
                              icon: Icons.music_note_rounded,
                              title: provider.soundEnabled
                                  ? 'Kawaii Chimes'
                                  : 'Chimes Off',
                              subtitle: 'Pilih Suara Lonceng',
                              onTap: () => _showChimePicker(context, provider),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ===== BENTO ROW 2: SQUISHY FEEL & HAPTICS =====
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectionTile(
                              context,
                              icon: Icons.bubble_chart_outlined,
                              title: provider.selectedFeel,
                              subtitle: 'Bentuk Animasi Sentuh',
                              onTap: () => _showFeelPicker(context, provider),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ClayCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Icon(Icons.vibration,
                                          size: 22, color: AppColors.secondary),
                                      Switch(
                                        value: provider.hapticsEnabled,
                                        onChanged: (v) {
                                          provider.toggleHaptics(v);
                                        },
                                        activeColor: AppColors.secondary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Gentle Haptics',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    provider.hapticsEnabled
                                        ? 'Getaran halus aktif'
                                        : 'Getaran halus mati',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 11,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ===== ACTION ROWS =====
                      ClayCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _SettingsActionRow(
                              icon: Icons.shield_outlined,
                              title: 'Privacy & Offline Storage',
                              subtitle: 'Your sanctuary data stays private',
                              onTap: () => _showInfoDialog(
                                context,
                                'Privacy & Offline Storage',
                                'Semua data ritual, catatan, dan riwayat kamu disimpan secara offline di perangkat ini. Tidak ada data yang dikirim ke server.',
                              ),
                            ),
                            const Divider(height: 20),
                            _SettingsActionRow(
                              icon: Icons.spa_outlined,
                              title: 'About Bloom Ritual',
                              subtitle: 'v1.0.0 · Handcrafted with mindfulness',
                              onTap: () => _showInfoDialog(
                                context,
                                'About Bloom Ritual',
                                'Bloom Ritual v1.0.0\n\nAplikasi ritual harian untuk me-time yang lembut dan mindful. Dibuat dengan 💖 oleh Tania & Blossom.',
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),

                const BottomNavBar(currentIndex: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== HELPER: TILE YANG BISA DIKLIK =====
  Widget _buildSelectionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClayCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 22, color: AppColors.primary),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: AppColors.outline),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.quicksand(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.nunitoSans(
                fontSize: 11,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== DIALOG PILIH TEMA =====
  void _showThemePicker(BuildContext context, BloomProvider provider) {
    final themes = {
      'Lavender Bloom': AppColors.primary,
      'Peach Sunset': const Color(0xFFFF9E71),
      'Mint Garden': const Color(0xFF5D9F88),
      'Rose Petal': const Color(0xFFF7A8B8),
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Pilih Palet Warna',
                style: GoogleFonts.quicksand(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Warna akan diterapkan ke seluruh aplikasi.',
                style: GoogleFonts.nunitoSans(
                    fontSize: 12, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 16),
            ...themes.entries.map((e) {
              final isSel = provider.selectedTheme == e.key;
              return GestureDetector(
                onTap: () {
                  provider.setTheme(e.key);
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSel ? e.value.withOpacity(0.15) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isSel ? e.value : AppColors.outlineVariant,
                        width: isSel ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                            color: e.value, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(e.key,
                            style: GoogleFonts.quicksand(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                      if (isSel)
                        Icon(Icons.check_circle_rounded,
                            color: e.value, size: 22),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ===== DIALOG PILIH CHIMES =====
  void _showChimePicker(BuildContext context, BloomProvider provider) {
    final chimes = [
      {'name': 'Kawaii Harp', 'emoji': '🎐'},
      {'name': 'Soft Bell', 'emoji': '🔔'},
      {'name': 'Gentle Wind', 'emoji': '🍃'},
      {'name': 'Silent Mode', 'emoji': '🔕'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Pilih Suara Lonceng',
                style: GoogleFonts.quicksand(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Pilih suara yang menemani ritualmu.',
                style: GoogleFonts.nunitoSans(
                    fontSize: 12, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 16),
            ...chimes.map((c) {
              return GestureDetector(
                onTap: () {
                  if (c['name'] == 'Silent Mode') {
                    provider.toggleSound(false);
                  } else {
                    provider.toggleSound(true);
                    provider.triggerChimes();
                  }
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Text(c['emoji']!, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(c['name']!,
                            style: GoogleFonts.quicksand(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                      Icon(
                        c['name'] == 'Silent Mode'
                            ? (provider.soundEnabled
                                ? Icons.radio_button_unchecked
                                : Icons.check_circle_rounded)
                            : (provider.soundEnabled
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked),
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ===== DIALOG PILIH FEEL =====
  void _showFeelPicker(BuildContext context, BloomProvider provider) {
    final feels = [
      {'name': 'Pill', 'icon': Icons.rounded_corner},
      {'name': 'Flower', 'icon': Icons.local_florist},
      {'name': 'Heart', 'icon': Icons.favorite},
      {'name': 'Star', 'icon': Icons.star},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Pilih Bentuk Animasi',
                style: GoogleFonts.quicksand(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Bentuk animasi saat kamu menyentuh tombol.',
                style: GoogleFonts.nunitoSans(
                    fontSize: 12, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 16),
            ...feels.map((f) {
              final isSel = provider.selectedFeel == f['name'];
              return GestureDetector(
                onTap: () {
                  provider.setFeel(f['name'] as String);
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.primaryFixed : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isSel
                            ? AppColors.primary
                            : AppColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(f['icon'] as IconData,
                          size: 24, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(f['name'] as String,
                            style: GoogleFonts.quicksand(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                      if (isSel)
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary, size: 22),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ===== DIALOG INFO =====
  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: GoogleFonts.quicksand(fontWeight: FontWeight.w700)),
        content: Text(content, style: GoogleFonts.nunitoSans(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Close',
                style: GoogleFonts.quicksand(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.nunitoSans(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}
