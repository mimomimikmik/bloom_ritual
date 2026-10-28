import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 1-3: intro, Step 4: pilih ritual, Step 5: input nama
  static const int _totalIntroPages = 3;
  static const int _ritualPage = 3;
  static const int _namePage = 4;

  final TextEditingController _nameController = TextEditingController();
  final Set<int> _selectedRituals = {};

  // Daftar ritual yang bisa dipilih
  static const List<Map<String, String>> _availableRituals = [
    {'name': 'Minum air 2L', 'emoji': '💧'},
    {'name': 'Journaling', 'emoji': '📖'},
    {'name': 'Skincare', 'emoji': '✨'},
    {'name': 'Stretching 5 menit', 'emoji': '🧘‍♀️'},
    {'name': 'Baca 10 halaman', 'emoji': '📚'},
    {'name': 'Jalan pagi', 'emoji': '🌿'},
    {'name': 'Meditasi', 'emoji': '🌸'},
    {'name': 'No social media 1 jam', 'emoji': '📵'},
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == _ritualPage) {
      if (_selectedRituals.length < 1) {
        _showSnack('Pilih minimal 1 ritual ya 🌸');
        return;
      }
    }

    if (_currentPage == _namePage) {
      _finishOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finishOnboarding() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Isi nama panggilanmu dulu ya 🌸');
      return;
    }

    // Simpan nama
    await StorageService.setUserName(name);

    // Simpan ritual pilihan
    final choices = _selectedRituals.map((i) => _availableRituals[i]).toList();
    await StorageService.saveRitualChoices(choices);

    // Tandai onboarding selesai
    await StorageService.setOnboardingDone();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()), // Langsung ke Home
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: BloomColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ═══ PROGRESS INDICATOR ═══
            if (_currentPage < _totalIntroPages)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: List.generate(_totalIntroPages, (i) {
                    final active = i == _currentPage;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(
                          right: i < _totalIntroPages - 1 ? 6 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? BloomColors.primary
                              : BloomColors.primaryLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

            // ═══ PAGE VIEW ═══
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildIntroPage(
                    emoji: '🌸',
                    title: 'Selamat datang,\nCantik.',
                    subtitle: 'Aku di sini untuk menemanimu\nmenjaga ritual kecil setiap hari.',
                  ),
                  _buildIntroPage(
                    emoji: '🌿',
                    title: 'Bukan tugas.\nIni me-time.',
                    subtitle: 'Luangkan 5 menit untuk dirimu sendiri—\nbukan untuk orang lain.',
                  ),
                  _buildIntroPage(
                    emoji: '✨',
                    title: 'Mulai besok pagi.\nAku temani ya.',
                    subtitle: 'Pilih ritual yang paling kamu butuhkan,\ndan lihat dirimu mekar perlahan.',
                  ),
                  _buildRitualSelectionPage(),
                  _buildNamePage(),
                ],
              ),
            ),

            // ═══ BOTTOM BUTTON ═══
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _currentPage == _namePage
                        ? 'Mulai Ritualku 🌸'
                        : _currentPage == _ritualPage
                        ? 'Lanjut'
                        : 'Selanjutnya',
                    style: BloomText.heading3.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 📄 INTRO PAGE (3 halaman awal)
  // ═══════════════════════════════════════════════════════════
  Widget _buildIntroPage({
    required String emoji,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji dengan circle lembut
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: BloomColors.primaryLight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: BloomText.heading1.copyWith(fontSize: 30, height: 1.3),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: BloomText.body.copyWith(
              fontSize: 15,
              height: 1.6,
              color: BloomColors.textMedium,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🌿 RITUAL SELECTION PAGE
  // ═══════════════════════════════════════════════════════════
  Widget _buildRitualSelectionPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih ritualmu 🌿',
            style: BloomText.heading1.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih 1-5 ritual yang paling kamu butuhkan.\nKamu bisa ubah nanti.',
            style: BloomText.body.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          ..._availableRituals.asMap().entries.map((entry) {
            final i = entry.key;
            final ritual = entry.value;
            final selected = _selectedRituals.contains(i);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedRituals.remove(i);
                    } else {
                      _selectedRituals.add(i);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selected
                        ? BloomColors.primaryLight
                        : BloomColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? BloomColors.primary
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        ritual['emoji']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          ritual['name']!,
                          style: BloomText.bodyBold.copyWith(
                            color: selected
                                ? BloomColors.primaryDark
                                : BloomColors.textDark,
                          ),
                        ),
                      ),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected
                            ? BloomColors.primary
                            : BloomColors.textLight,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ✍️ NAME PAGE
  // ═══════════════════════════════════════════════════════════
  Widget _buildNamePage() {
    return SingleChildScrollView(
      // ⬅️ UBAH DARI PADDING KE SINGLECHILDSCROLLVIEW
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40), // Beri jarak dari atas
          const Center(child: Text('✨', style: TextStyle(fontSize: 64))),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Siapa nama panggilanmu?',
              textAlign: TextAlign.center,
              style: BloomText.heading1.copyWith(fontSize: 24),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Aku akan memanggilmu dengan nama ini',
              textAlign: TextAlign.center,
              style: BloomText.body,
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _nameController,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            style: BloomText.heading3,
            decoration: InputDecoration(
              hintText: 'Misal: Cantik, Sayang, Dinda',
              hintStyle: BloomText.body.copyWith(color: BloomColors.textLight),
              filled: true,
              fillColor: BloomColors.bgCard,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            maxLength: 20,
            onSubmitted: (_) => _finishOnboarding(),
          ),
        ],
      ),
    );
  }
}
