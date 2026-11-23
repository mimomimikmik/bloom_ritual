import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/clay_card.dart';
import 'package:url_launcher/url_launcher.dart';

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
              'assets/images/sanctuary_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.background),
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
                              title: Row(
                                children: [
                                  const Text('💌',
                                      style: TextStyle(fontSize: 24)),
                                  const SizedBox(width: 8),
                                  Text('Help & FAQ',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                              content: Text(
                                'Butuh bantuan atau punya pertanyaan seputar aplikasi? Silakan hubungi kami melalui Email atau WhatsApp.',
                                style: GoogleFonts.nunitoSans(fontSize: 13),
                              ),
                              actions: [
                                // Tombol Email
                                TextButton.icon(
                                  onPressed: () async {
                                    final Uri emailLaunchUri = Uri(
                                      scheme: 'mailto',
                                      path: 'momoninoperta@gmail.com',
                                      query: 'subject=Bantuan Bloom Ritual',
                                    );
                                    if (!await launchUrl(emailLaunchUri)) {
                                      // Jika gagal buka email, tampilkan snackbar
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Tidak dapat membuka aplikasi Email')),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.email_outlined,
                                      size: 18),
                                  label: Text('Email',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700)),
                                ),

                                // Tombol WhatsApp
                                TextButton.icon(
                                  onPressed: () async {
                                    // Ganti 6281234567890 dengan nomor WhatsApp CS kamu (awali dengan 62)
                                    final Uri waLaunchUri = Uri.parse(
                                        'https://wa.me/6281215783267?text=Halo%20Bloom%20Ritual,%20saya%20butuh%20bantuan.');
                                    if (!await launchUrl(waLaunchUri,
                                        mode: LaunchMode.externalApplication)) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Tidak dapat membuka WhatsApp')),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      size: 18, color: Colors.green),
                                  label: Text('WhatsApp',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.green)),
                                ),

                                // Tombol Close
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: Text('Close',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey)),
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
                      // ===== COMPANION CARD (EDITABLE) =====
                      _CompanionCard(provider: provider),

                      const SizedBox(height: 14),

                      // ===== BENTO: CHIMES TOGGLE + HAPTICS TOGGLE =====
                      Row(
                        children: [
                          // Chimes toggle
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
                                      const Icon(Icons.music_note_rounded,
                                          size: 22, color: AppColors.primary),
                                      Switch(
                                        value: provider.soundEnabled,
                                        onChanged: (v) {
                                          provider.toggleSound(v);
                                          if (v) provider.triggerChimes();
                                        },
                                        activeColor: AppColors.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Kawaii Chimes',
                                    style: GoogleFonts.quicksand(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    provider.soundEnabled
                                        ? 'Suara lonceng aktif'
                                        : 'Suara lonceng mati',
                                    style: GoogleFonts.nunitoSans(
                                      fontSize: 11,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Haptics toggle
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
                              icon: Icons.menu_book_rounded,
                              title: 'Guide: Cara Pakai App',
                              subtitle:
                                  'Panduan lengkap dari awal hingga akhir',
                              subtitle: 'Panduan lengkap dari awal hingga akhir',
                              onTap: () => _showGuideBottomSheet(context),
                            ),
                            const Divider(height: 20),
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

  // ===== BOTTOM SHEET: PANDUAN LENGKAP =====
  void _showGuideBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (ctx, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFCFAFE),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // ===== HANDLE BAR =====
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // ===== HEADER =====
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryFixed,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text('📖', style: TextStyle(fontSize: 22)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Panduan Bloom Ritual',
                            style: GoogleFonts.quicksand(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'Dari awal hingga akhir 🌸',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.onSurfaceVariant),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // ===== LIST SECTION =====
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    // 🔹 Section 1: Apa itu Bloom Ritual?
                    _GuideSection(
                      number: '1',
                      emoji: '🌸',
                      title: 'Apa itu Bloom Ritual?',
                      description:
                          'Bloom Ritual adalah aplikasi ritual harian untuk me-time yang lembut dan mindful. Setiap ritual yang kamu selesaikan akan "menumbuhkan" taman batinmu — memberikan ketenangan, kebiasaan baik, dan cinta pada diri sendiri. Tidak ada tekanan, tidak ada target berat. Hanya dirimu dan waktu 5 menit untuk bernapas.',
                      tips: [
                        'Filosofi: "Every small petal counts" — setiap langkah kecil berarti.',
                        'Fokus pada konsistensi, bukan kesempurnaan.',
                        'Tidak ada data yang dikirim ke server — semua offline & privat.',
                      ],
                    ),

                    // 🔹 Section 2: Langkah Pertama (Onboarding)
                    _GuideSection(
                      number: '2',
                      emoji: '🌱',
                      title: 'Langkah Pertama: Onboarding',
                      description:
                          'Saat pertama kali membuka app, kamu akan disambut dengan 3 slide pengenalan. Swipe ke kiri untuk lanjut, atau tap "Skip to rituals" jika ingin langsung memilih ritual. Slide ini menjelaskan bahwa Bloom Ritual BUKAN to-do list — ini ruang me-time kamu.',
                      tips: [
                        'Slide 1: Welcome — filosofi aplikasi.',
                        'Slide 2: Guilt-free slowness — tidak perlu merasa bersalah.',
                        'Slide 3: Bloom one petal at a time — fokus pada satu langkah kecil.',
                      ],
                    ),

                    // 🔹 Section 3: Pilih Ritual
                    _GuideSection(
                      number: '3',
                      emoji: '✅',
                      title: 'Pilih Ritual Favoritmu',
                      description:
                          'Setelah onboarding, kamu akan diminta memilih 1–5 ritual yang paling kamu butuhkan. Ada banyak pilihan: Wellness, Self-Care, Mindfulness, Movement, dan lain-lain. Tap card untuk memilih (centang hijau), tap lagi untuk membatalkan.',
                      tips: [
                        'Pilih yang paling relevan dengan kondisimu SEKARANG.',
                        'Bisa diubah kapan saja lewat "Edit order" di Home.',
                        'Ritual yang belum dipilih masih bisa ditambahkan nanti.',
                      ],
                    ),

                    // 🔹 Section 4: Set Nama Panggilan
                    _GuideSection(
                      number: '4',
                      emoji: '✍️',
                      title: 'Set Nama Panggilan',
                      description:
                          'Di langkah terakhir onboarding, isi nama panggilanmu. Nama ini akan muncul di Home ("Hi, [nama]!") dan di pop-up "You are Glowing" saat semua ritual selesai. Ada juga Mochi Guide yang menyapamu dengan hangat.',
                      tips: [
                        'Gunakan nama yang membuatmu nyaman.',
                        'Bisa diubah kapan saja lewat Settings → Companion Card.',
                        'Nama akan muncul di setiap greeting harian.',
                      ],
                    ),

                    // 🔹 Section 5: Home Dashboard
                    _GuideSection(
                      number: '5',
                      emoji: '🏡',
                      title: 'Mengenal Home Dashboard',
                      description:
                          'Home adalah pusat aktivitas harianmu. Di sini kamu bisa melihat: (1) Greeting + tanggal, (2) Progress ritual harian, (3) Tombol Celebrate, (4) Mood tracker, (5) Daftar Daily Rituals, dan (6) Akses cepat ke History & Stats.',
                      tips: [
                        'Progress bar menunjukkan berapa ritual yang sudah selesai hari ini.',
                        'Tap ikon 🌱 untuk trigger "Celebrate" — selesaikan semua ritual sekaligus.',
                        'Tap ikon 📊 atau 📜 di kanan atas untuk lihat Statistics & History.',
                      ],
                    ),

                    // 🔹 Section 6: Menyelesaikan Ritual
                    _GuideSection(
                      number: '6',
                      emoji: '🌿',
                      title: 'Cara Menyelesaikan Ritual',
                      description:
                          'Di Home, kamu melihat daftar Daily Rituals. Ada 2 cara menyelesaikan ritual:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _numberedBullet('1',
                              'Tap card ritual → buka halaman detail → kerjakan sesuai instruksi → tandai selesai.'),
                          _numberedBullet('2',
                              'Tap tombol bulat di kanan card ritual → langsung tandai selesai dengan animasi burst.'),
                          const SizedBox(height: 8),
                          Text(
                            'Untuk ritual dengan counter (misal: minum air 8 gelas), kamu perlu increment sampai target tercapai. Setelah selesai, ritual akan tampil dengan efek coretan dan teks "Completed with love!".',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      tips: [
                        'Bisa juga tulis catatan (note) di setiap ritual — tap ikon 💬.',
                        'Ritual hidrasi punya counter gelas — minum 1 gelas = tap +1.',
                      ],
                    ),

                    // 🔹 Section 7: Celebrate & Full Bloom
                    _GuideSection(
                      number: '7',
                      emoji: '🎉',
                      title: 'Celebrate & Full Bloom',
                      description:
                          'Ketika semua ritual hari ini selesai (baik dengan centang manual satu-per-satu ATAU tap tombol Celebrate 🌱), kamu akan mendapat:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _emojiBullet('🎊', 'Confetti animation'),
                          _emojiBullet('🎐', 'Kawaii Chime sound'),
                          _emojiBullet(
                              '📢', 'Banner "All Bloomed!" di atas layar'),
                          _emojiBullet('✨',
                              'Pop-up "You are Glowing" dengan +50 Bloom Petals'),
                          _emojiBullet('📢', 'Banner "All Bloomed!" di atas layar'),
                          _emojiBullet('✨', 'Pop-up "You are Glowing" dengan +50 Bloom Petals'),
                          _emojiBullet('🔥', 'Streak +1 untuk hari sempurna'),
                        ],
                      ),
                      tips: [
                        'Pop-up hanya muncul SEKALI per hari — tidak dobel.',
                        'Kalau un-centang 1 ritual, status full bloom batal.',
                        'Tap "Reset Rituals" untuk mengulang hari.',
                      ],
                    ),

                    // 🔹 Section 8: Mood Tracker
                    _GuideSection(
                      number: '8',
                      emoji: '💖',
                      title: 'Mood Tracker',
                      description:
                          'Di Home, ada bagian "How do you feel today?" dengan 5 pilihan mood: Sad 🥺, Mellow ☁️, Okay 🌸, Happy ☀️, Radiant ✨. Tap salah satu untuk mencatat perasaanmu hari ini. Mood pilihan akan di-highlight.',
                      tips: [
                        'Mood dicatat per hari — reset setiap hari baru.',
                        'Tap mood akan memicu confetti kecil di posisi tap.',
                        'Gunakan untuk refleksi mingguan di Stats.',
                      ],
                    ),

                    // 🔹 Section 9: Statistics
                    _GuideSection(
                      number: '9',
                      emoji: '📊',
                      title: 'Lihat Statistics (Stats)',
                      description:
                          'Tap ikon 📊 di Home atau tab "Stats" di bottom nav. Di sini kamu bisa melihat:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _emojiBullet('📈',
                              'Grafik 7 hari terakhir — pola konsistensimu'),
                          _emojiBullet('📊',
                              'Grafik 4 minggu — pertumbuhan jangka panjang'),
                          _emojiBullet(
                              '🌸', 'Petals Bloomed — persentase per ritual'),
                          _emojiBullet('🔥',
                              'Current Streak — berapa hari berturut-turut'),
                          _emojiBullet('💖',
                              'Faithful Ritual — ritual paling konsisten'),
                          _emojiBullet('📈', 'Grafik 7 hari terakhir — pola konsistensimu'),
                          _emojiBullet('📊', 'Grafik 4 minggu — pertumbuhan jangka panjang'),
                          _emojiBullet('🌸', 'Petals Bloomed — persentase per ritual'),
                          _emojiBullet('🔥', 'Current Streak — berapa hari berturut-turut'),
                          _emojiBullet('💖', 'Faithful Ritual — ritual paling konsisten'),
>>>>>>> b7791a24b14e674c1922f5f39647bf83bd5b8dd6
                        ],
                      ),
                      tips: [
                        'Filter di kanan atas: This Week / This Month / All Time.',
                        'Tap "Petals Bloomed" untuk lihat semua ritual dengan progress.',
                        'Data kosong = belum ada history, wajar untuk pemula.',
                      ],
                    ),

                    // 🔹 Section 10: History
                    _GuideSection(
                      number: '10',
                      emoji: '📜',
                      title: 'Lihat History',
                      description:
                          'Tap ikon 📜 di Home atau tab "History" di bottom nav. Di sini tersimpan semua jejak ritualmu per hari, termasuk catatan yang kamu tulis. Ada mini calendar di atas yang menunjukkan minggu ini, dan timeline di bawah untuk setiap hari.',
                      tips: [
                        'Filter: All History / This Week / Favorites 💖.',
                        'Tap "Export Ritual Journey" untuk download PDF + share.',
                        'Data tersimpan offline — aman & privat.',
                      ],
                    ),

                    // 🔹 Section 11: Edit Companion
                    _GuideSection(
                      number: '11',
                      emoji: '📸',
                      title: 'Edit Companion (Nama & Avatar)',
                      description:
                          'Di Settings, kamu bisa edit Companion Card:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _emojiBullet('📷',
                              'Tap tombol kamera di avatar → pilih foto dari galeri'),
                          _emojiBullet('✍️',
                              'Ketik nama baru di "Display Name" → tap Save'),
                          _emojiBullet('✨',
                              'Nama & avatar langsung tersimpan & muncul di Home'),
                        ],
                      ),
                      tips: [
                        'Avatar optimal: foto square, minimal 512×512 px.',
                        'Nama akan muncul di greeting "Hi, [nama]!" di Home.',
                        'Bisa diubah kapan saja tanpa batasan.',
                      ],
                    ),

                    // 🔹 Section 12: Settings & Personalisasi
                    _GuideSection(
                      number: '12',
                      emoji: '⚙️',
                      title: 'Settings & Personalisasi',
                      description: 'Di halaman Settings, kamu bisa mengatur:',
                      description:
                          'Di halaman Settings, kamu bisa mengatur:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _emojiBullet('🔔',
                              'Kawaii Chimes — on/off suara lonceng ritual'),
                          _emojiBullet(
                              '📳', 'Gentle Haptics — on/off getaran halus'),
                          _emojiBullet('🛡️',
                              'Privacy & Offline Storage — info keamanan data'),
                          _emojiBullet(
                              '🌸', 'About Bloom Ritual — versi & credit'),
                          _emojiBullet('📳',
                              'Gentle Haptics — on/off getaran halus'),
                          _emojiBullet('🛡️',
                              'Privacy & Offline Storage — info keamanan data'),
                          _emojiBullet('🌸',
                              'About Bloom Ritual — versi & credit'),
>>>>>>> b7791a24b14e674c1922f5f39647bf83bd5b8dd6
                        ],
                      ),
                      tips: [
                        'Chimes: aktifkan untuk feedback suara setiap ritual selesai.',
                        'Haptics: getaran halus di setiap tap & selesai ritual.',
                        'Semua pengaturan tersimpan otomatis.',
                      ],
                    ),

                    // 🔹 Section 13: Tips & Trik
                    _GuideSection(
                      number: '13',
                      emoji: '🌟',
                      title: 'Tips & Trik',
                      description:
                          'Beberapa tips untuk memaksimalkan pengalamanmu:',
                      customContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _emojiBullet('⏰',
                              'Set reminder time di setiap ritual agar tidak lupa'),
                          _emojiBullet('📝',
                              'Tulis catatan setelah menyelesaikan ritual — refleksi kecil'),
                          _emojiBullet('🎯',
                              'Mulai dengan 2-3 ritual saja, tambah perlahan'),
                          _emojiBullet('💖',
                              'Favoritkan ritual yang paling bermakna (tap ikon hati)'),
                          _emojiBullet('📤',
                              'Export history sebagai PDF di akhir minggu untuk refleksi'),
                          _emojiBullet('🌱',
                              'Jangan kejar "full bloom" setiap hari — yang penting konsisten'),
                        ],
                      ),
                    ),

                    // ===== FOOTER =====
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Dibuat dengan 💖 oleh Tania & Blossom\nBloom Ritual v1.0.0',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunitoSans(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==============================================================
// GUIDE SECTION WIDGET
// ==============================================================
class _GuideSection extends StatelessWidget {
  final String number;
  final String emoji;
  final String title;
  final String description;
  final List<String>? tips;
  final Widget? customContent;

  const _GuideSection({
    required this.number,
    required this.emoji,
    required this.title,
    required this.description,
    this.tips,
    this.customContent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryFixed.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D88CA).withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: emoji + number + title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP $number',
                      style: GoogleFonts.nunitoSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      title,
                      style: GoogleFonts.quicksand(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description
          Text(
            description,
            style: GoogleFonts.nunitoSans(
              fontSize: 12.5,
              color: AppColors.onSurfaceVariant,
              height: 1.55,
            ),
          ),

          // Custom content (jika ada)
          if (customContent != null) ...[
            const SizedBox(height: 10),
            customContent!,
          ],

          // Tips (jika ada)
          if (tips != null && tips!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryFixed.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Tips',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...tips!.map((tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                tip,
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 11.5,
                                  color: AppColors.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Helper: numbered bullet
Widget _numberedBullet(String number, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.only(top: 1, right: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.nunitoSans(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

// Helper: emoji bullet
Widget _emojiBullet(String emoji, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.nunitoSans(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

// ==============================================================
// COMPANION CARD (EDITABLE: Avatar + Display Name)
// ==============================================================
class _CompanionCard extends StatefulWidget {
  final BloomProvider provider;
  const _CompanionCard({required this.provider});

  @override
  State<_CompanionCard> createState() => _CompanionCardState();
}

class _CompanionCardState extends State<_CompanionCard> {
  late TextEditingController _nameController;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    _nameController = TextEditingController(text: widget.provider.displayName);
=======
    _nameController =
        TextEditingController(text: widget.provider.displayName);
>>>>>>> b7791a24b14e674c1922f5f39647bf83bd5b8dd6
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      setState(() => _isUploading = true);
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null) {
        widget.provider.setAvatarPath(picked.path);
      }
    } catch (e) {
      debugPrint('Gagal ambil gambar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar 😔',
                style: GoogleFonts.nunitoSans()),
            backgroundColor: AppColors.secondary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _saveName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nama tidak boleh kosong 🌸',
              style: GoogleFonts.nunitoSans()),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    widget.provider.setDisplayName(name);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nama berhasil disimpan ✨',
            style: GoogleFonts.nunitoSans()),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildAvatar(BloomProvider provider) {
    if (provider.avatarPath != null) {
      final file = File(provider.avatarPath!);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => _defaultAvatar(),
          ),
        );
      }
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: Image.asset(
        'assets/images/settings_avatar.png',
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => _defaultAvatar(),
      ),
    );
  }

  Widget _defaultAvatar() {
    return const Center(
      child: Text('🌸', style: TextStyle(fontSize: 32)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;

    return ClayCard(
      padding: const EdgeInsets.all(18),
      color: Colors.white.withOpacity(0.92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF9D88CA).withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _buildAvatar(provider),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: GestureDetector(
                      onTap: _isUploading ? null : _pickAvatar,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary
                                  .withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: _isUploading
                            ? const Padding(
                                padding: EdgeInsets.all(6),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'COMPANION',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.favorite_rounded,
                            size: 12, color: AppColors.secondary),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${provider.displayName} & Blossom',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.quicksand(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Caring since Oct 2026 · ${provider.totalBloomsEarned} Blooms',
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

          const SizedBox(height: 16),

          // ===== DISPLAY NAME INPUT =====
          Text(
            'Display Name',
            style: GoogleFonts.nunitoSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryFixed.withOpacity(0.5),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_rounded,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: GoogleFonts.quicksand(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Nama kamu...',
                      hintStyle: GoogleFonts.nunitoSans(
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _saveName,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Save',
                          style: GoogleFonts.quicksand(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_left_rounded,
                            size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==============================================================
// ACTION ROW
// ==============================================================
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