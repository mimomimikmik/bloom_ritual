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
              'assets/images/bg_image.png',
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
                          // Chimes toggle (on/off)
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
    _nameController = TextEditingController(text: widget.provider.displayName);
  }

  // 👇 TAMBAHKAN DI SINI
  @override
  void didUpdateWidget(covariant _CompanionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sinkronkan controller kalau displayName berubah dari luar
    // (misal diubah dari Welcome Screen, atau dari provider lain)
    if (oldWidget.provider.displayName != widget.provider.displayName &&
        _nameController.text != widget.provider.displayName) {
      _nameController.text = widget.provider.displayName;
    }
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
        content:
            Text('Nama berhasil disimpan ✨', style: GoogleFonts.nunitoSans()),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildAvatar(BloomProvider provider) {
    // Kalau user upload avatar custom, pakai file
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
    // Fallback: gambar default dari assets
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
          // ===== HEADER: Avatar + Info =====
          Row(
            children: [
              // Avatar dengan tombol kamera overlay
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
                          color: const Color(0xFF9D88CA).withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _buildAvatar(provider),
                  ),
                  // Tombol kamera overlay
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
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary.withOpacity(0.3),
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _saveName,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
