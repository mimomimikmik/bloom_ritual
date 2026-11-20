import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/ritual.dart';
import '../../models/ritual_bundle.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../shared/craft_ritual_dialog.dart';
import 'explore_rituals_screen.dart';
import 'all_bundles_screen.dart';
import '../shared/create_bundle_dialog.dart';

class MyRitualsScreen extends StatelessWidget {
  const MyRitualsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final activeTab = provider.activeTab;
    final activeCount = provider.selectedRitualIds.length;

    return Scaffold(
      backgroundColor: AppColors.background,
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

          // 🔽 2. OVERLAY GRADIENT biar teks & card tetap terbaca
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withOpacity(0.70),
                    AppColors.background.withOpacity(0.40),
                    AppColors.background.withOpacity(0.75),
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
                _buildHeader(context, provider),
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey('rituals_content_$activeTab'),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      children: [
                        _buildSanctuaryHeroCard(
                            context, activeCount, activeTab, provider),
                        const SizedBox(height: 16),
                        _buildCraftButton(context),
                        const SizedBox(height: 24),
                        if (activeTab == 'Active')
                          _buildActiveTabContent(context, provider)
                        else if (activeTab == 'Explore')
                          _buildExploreTabContent(context)
                        else if (activeTab == 'Bundles')
                          _buildBundlesTabContent(context, provider)
                        else if (activeTab == 'Archive')
                          _buildArchiveTabContent(context, provider)
                        else
                          _buildActiveTabContent(context, provider),
                        const SizedBox(height: 24),
                        _buildCuratedPacksSection(context, provider),
                        const SizedBox(height: 16),
                        _buildChimeToggle(provider),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                const BottomNavBar(currentIndex: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BloomProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                    BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Center(
                  child: Text('🌸', style: TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bloom Ritual',
                      style: GoogleFonts.quicksand(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                  Row(children: [
                    Text('Full Bloom ',
                        style: GoogleFonts.nunitoSans(
                            fontSize: 11, color: AppColors.onSurfaceVariant)),
                    const Text('✨', style: TextStyle(fontSize: 10)),
                  ]),
                ],
              ),
            ],
          ),
          Row(children: [
            _headerPill('🔔', 'Chimes', provider.chimesActive,
                () => provider.triggerChimes()),
            const SizedBox(width: 6),
            _headerPill('📳', 'Haptics', provider.hapticsEnabled,
                () => provider.toggleHaptics(!provider.hapticsEnabled)),
          ]),
        ],
      ),
    );
  }

  Widget _headerPill(
      String emoji, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Text(emoji,
              style: TextStyle(
                  fontSize: 12, color: isActive ? null : Colors.grey)),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.nunitoSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppColors.primary : Colors.grey)),
        ]),
      ),
    );
  }

  Widget _buildSanctuaryHeroCard(BuildContext context, int activeCount,
      String activeTab, BloomProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EBFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: Text('Sanctuary',
                  style: GoogleFonts.nunitoSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: AppColors.secondaryFixed,
                  borderRadius: BorderRadius.circular(8)),
              child: Text('$activeCount Active Routines',
                  style: GoogleFonts.nunitoSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary)),
            ),
          ]),
          const Row(children: [Text('🪄'), SizedBox(width: 4), Text('🌸')]),
        ]),
        const SizedBox(height: 16),
        Text('Ritual Sanctuary',
            style: GoogleFonts.quicksand(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text(
            'Cultivate intentional rhythm, soft habits, and warm personal care.',
            style: GoogleFonts.nunitoSans(
                fontSize: 13, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTabButton(
                  'Active ($activeCount)', 'Active', activeTab, provider),
              _buildTabButton('Explore 🔍', 'Explore', activeTab, provider),
              _buildTabButton('Bundles 🎁', 'Bundles', activeTab, provider),
              _buildTabButton('Archive 📦', 'Archive', activeTab, provider),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildTabButton(
      String label, String tabName, String activeTab, BloomProvider provider) {
    final isSel = tabName == activeTab;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setActiveTab(tabName),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSel ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSel
                ? [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ]
                : null,
          ),
          child: Center(
            child: Text(label,
                style: GoogleFonts.quicksand(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSel
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant)),
          ),
        ),
      ),
    );
  }

  Widget _buildCraftButton(BuildContext context) {
    return GestureDetector(
      onTap: () => CraftRitualDialog.show(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF675492), Color(0xFF9D88CA)]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
                color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Craft New Ritual Recipe',
                style: GoogleFonts.quicksand(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Text('🌸', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 4),
              Text('+20\nBloom',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunitoSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildActiveTabContent(BuildContext context, BloomProvider provider) {
    final grouped = provider.groupedActiveRituals;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (grouped['Morning']!.isNotEmpty) ...[
        _buildTimeBlockHeader(
            'Morning Radiance',
            '07:00 - 10:00',
            '${grouped['Morning']!.length} rituals ready',
            'Awakening',
            const Color(0xFFFFB695)),
        ...grouped['Morning']!
            .map((r) => _buildRitualCard(context, r, provider)),
        const SizedBox(height: 16),
      ],
      if (grouped['Afternoon']!.isNotEmpty) ...[
        _buildTimeBlockHeader(
            'Afternoon Balance',
            '12:00 - 17:00',
            '${grouped['Afternoon']!.length} ritual ready',
            'Mindfulness',
            const Color(0xFFACF1D7)),
        ...grouped['Afternoon']!
            .map((r) => _buildRitualCard(context, r, provider)),
        const SizedBox(height: 16),
      ],
      if (grouped['Evening']!.isNotEmpty) ...[
        _buildTimeBlockHeader(
            'Evening Wind-Down',
            '20:00 - 23:00',
            '${grouped['Evening']!.length} rituals ready',
            'Serenity',
            const Color(0xFFEADDFF)),
        ...grouped['Evening']!
            .map((r) => _buildRitualCard(context, r, provider)),
      ],
    ]);
  }

  Widget _buildTimeBlockHeader(String title, String timeRange, String subtitle,
      String tag, Color tagColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: tagColor.withOpacity(0.3), shape: BoxShape.circle),
            child: Icon(
                title.contains('Morning')
                    ? Icons.wb_sunny_outlined
                    : title.contains('Afternoon')
                        ? Icons.wb_cloudy_outlined
                        : Icons.nightlight_outlined,
                size: 18,
                color: AppColors.onSurface),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface)),
            Text('$timeRange • $subtitle',
                style: GoogleFonts.nunitoSans(
                    fontSize: 11, color: AppColors.onSurfaceVariant)),
          ]),
        ]),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: tagColor, borderRadius: BorderRadius.circular(12)),
          child: Text(tag,
              style: GoogleFonts.nunitoSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface)),
        ),
      ]),
    );
  }

  Widget _buildRitualCard(
      BuildContext context, Ritual ritual, BloomProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => context.push('/ritual/${ritual.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: AppColors.primary.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: ritual.color.withOpacity(0.2), shape: BoxShape.circle),
              child: Center(
                  child:
                      Text(ritual.emoji, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                          child: Text(ritual.name,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface))),
                      if (ritual.specialTag != null) ...[
                        const SizedBox(width: 6),
                        Text(ritual.specialTag!,
                            style: GoogleFonts.nunitoSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.tertiary)),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Row(children: [
                      if (ritual.isHydrationRitual) ...[
                        const Text('💧 ', style: TextStyle(fontSize: 10)),
                        Text('${ritual.targetCount} cups • ',
                            style: GoogleFonts.nunitoSans(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant)),
                      ] else ...[
                        const Text('⏱️ ', style: TextStyle(fontSize: 10)),
                        Text('${ritual.duration} mins • ',
                            style: GoogleFonts.nunitoSans(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant)),
                      ],
                      Text(provider.getReminderTime(ritual.id),
                          style: GoogleFonts.nunitoSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant)),
                    ]),
                  ]),
            ),
            GestureDetector(
              onTap: () => provider.toggleRitualComplete(ritual.id),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: ritual.isCompleted
                        ? AppColors.tertiaryFixed
                        : AppColors.surfaceContainerLow,
                    shape: BoxShape.circle),
                child: Icon(Icons.check,
                    size: 16,
                    color: ritual.isCompleted
                        ? AppColors.tertiary
                        : AppColors.outline),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.more_vert,
                  size: 20, color: AppColors.outline),
              onPressed: () => context.push('/ritual/${ritual.id}'),
            ),
          ]),
        ),
      ),
    );
  }

  // ==========================================
  // TAB EXPLORE (Sekarang bisa diklik)
  // ==========================================
  Widget _buildExploreTabContent(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ExploreRitualsScreen())),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Explore New Rituals',
              style: GoogleFonts.quicksand(
                  fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Find new habits to plant in your sanctuary.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(
                  fontSize: 13, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ExploreRitualsScreen())),
            icon: const Icon(Icons.explore, size: 16),
            label: const Text('Browse Catalog'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          )
        ]),
      ),
    );
  }

  // ==========================================
  // TAB BUNDLES (Sekarang ada Create & View All)
  // ==========================================
  Widget _buildBundlesTabContent(BuildContext context, BloomProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        const Text('🎁', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 16),
        Text('Ritual Bundles',
            style: GoogleFonts.quicksand(
                fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('Adopt curated ritual packs or create your own.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunitoSans(
                fontSize: 13, color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => CreateBundleDialog.show(context),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Create Bundle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AllBundlesScreen())),
              icon: const Icon(Icons.list, size: 16),
              label: const Text('View All'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        )
      ]),
    );
  }

  Widget _buildArchiveTabContent(BuildContext context, BloomProvider provider) {
    final archived = provider.archivedRituals;
    if (archived.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('📦', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('No Archived Rituals',
              style: GoogleFonts.quicksand(
                  fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Rituals you archive will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(
                  fontSize: 13, color: AppColors.onSurfaceVariant)),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          const Icon(Icons.inventory_2_outlined,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('${archived.length} Archived Rituals',
              style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface)),
        ]),
      ),
      ...archived.map((ritual) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.outlineVariant.withOpacity(0.5))),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: ritual.color.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: Center(
                    child: Text(ritual.emoji,
                        style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ritual.name,
                          style: GoogleFonts.quicksand(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface)),
                      Text('Archived',
                          style: GoogleFonts.nunitoSans(
                              fontSize: 11, color: AppColors.onSurfaceVariant)),
                    ]),
              ),
              TextButton(
                onPressed: () {
                  provider.toggleArchiveRitual(ritual.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('🌸 "${ritual.name}" restored!',
                          style: GoogleFonts.nunitoSans()),
                      backgroundColor: AppColors.tertiary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                    backgroundColor: AppColors.tertiaryFixed,
                    foregroundColor: AppColors.tertiary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text('Restore',
                    style: GoogleFonts.quicksand(
                        fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              // 👇 Tombol Delete Baru
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                onPressed: () {
                  // Munculkan konfirmasi dulu sebelum hapus permanen
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Permanen?'),
                      content: Text(
                          'Ritual "${ritual.name}" akan dihapus selamanya dan tidak bisa dikembalikan.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            provider.deleteRitual(ritual.id);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      '🗑️ Ritual berhasil dihapus permanen')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          child: const Text('Hapus',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),
          ),
        );
      }).toList(),
    ]);
  }

  // ==========================================
  // CURATED PACKS & SEE ALL
  // ==========================================
  Widget _buildCuratedPacksSection(
      BuildContext context, BloomProvider provider) {
    // Mengambil bundel dari provider (maksimal 3 untuk preview)
    final bundles = provider.bundles.take(3).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Curated Ritual Packs ',
                style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface)),
            const Text('🪄', style: TextStyle(fontSize: 16)),
          ]),
          Text('Tap to adopt cozy bundled recipes into your sanctuary',
              style: GoogleFonts.nunitoSans(
                  fontSize: 11, color: AppColors.onSurfaceVariant)),
        ]),
        GestureDetector(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AllBundlesScreen())),
          child: Text('See All',
              style: GoogleFonts.nunitoSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 180,
        child: bundles.isEmpty
            ? Center(
                child: Text('No bundles yet. Create one!',
                    style: GoogleFonts.nunitoSans(color: Colors.grey)),
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: bundles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final bundle = bundles[index];
                  // 👇 Variasi warna tombol berdasarkan index bundle
                  final colors = [
                    const Color(0xFFFFB695), // Peach
                    const Color(0xFF9D88CA), // Purple
                    const Color(0xFFACF1D7), // Mint
                    const Color(0xFF5D9F88), // Green
                    const Color(0xFFFFDBCC), // Light Orange
                  ];
                  final btnColor = colors[index % colors.length];

                  return _buildPackCard(context, bundle, btnColor);
                },
              ),
      ),
    ]);
  }

  Widget _buildPackCard(
      BuildContext context, RitualBundle bundle, Color btnColor) {
    // 👇 LOGIKA BARU: Gunakan Image.asset berdasarkan judul bundle
    String imgPath = 'assets/images/cozy_morning_glow.png'; // Default image
    if (bundle.title.contains('Deep Sleep')) {
      imgPath = 'assets/images/deep_sleep.png';
    } else if (bundle.title.contains('Productive Start')) {
      imgPath = 'assets/images/productive_start.png';
    } else if (bundle.title.contains('Stress Relief')) {
      imgPath = 'assets/images/stress_relief.png';
    } else if (bundle.title.contains('Weekend Reset')) {
      imgPath = 'assets/images/weekend_reset.png';
    }

    return Container(
      width: 240,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            // 👇 UBAH KE Image.asset
            child: Image.asset(
              imgPath,
              height: 90,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 90,
                color: AppColors.primaryFixed,
                child: Center(
                    child: Text(bundle.emoji,
                        style: const TextStyle(fontSize: 32))),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(6)),
              child: Text('${bundle.rituals.length} Rituals',
                  style: GoogleFonts.nunitoSans(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bundle.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.quicksand(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface)),
            const SizedBox(height: 2),
            Text(bundle.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunitoSans(
                    fontSize: 11, color: AppColors.onSurfaceVariant)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: () {
                final now = DateTime.now().millisecondsSinceEpoch.toString();
                // Copy bundle rituals ke ritual baru agar tidak merujuk ke objek yang sama
                List<Ritual> packRituals = bundle.rituals
                    .map((r) => Ritual(
                          id: '${now}_${r.id}',
                          name: r.name,
                          emoji: r.emoji,
                          color: r.color,
                          duration: r.duration,
                          category: r.category,
                          targetCount: r.targetCount,
                          counterUnit: r.counterUnit,
                          timeBlock: r.timeBlock,
                        ))
                    .toList();

                context
                    .read<BloomProvider>()
                    .adoptRitualPack(bundle.title, packRituals);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🌸 "${bundle.title}" adopted! +30 Blooms ✨',
                        style: GoogleFonts.nunitoSans()),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: btnColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: Text('+ Adopt Pack 🌸',
                  style: GoogleFonts.quicksand(
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildChimeToggle(BloomProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.5))),
      child: Row(children: [
        const Icon(Icons.notifications_active_outlined,
            size: 24, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Chime Prompts Active',
                style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface)),
            Text('Soft harp bells for ${provider.activeRituals.length} rituals',
                style: GoogleFonts.nunitoSans(
                    fontSize: 11, color: AppColors.onSurfaceVariant)),
          ]),
        ),
        Switch(
          value: provider.soundEnabled,
          onChanged: (v) {
            provider.toggleSound(v);
            if (v) provider.triggerChimes();
          },
          activeColor: AppColors.primary,
        ),
      ]),
    );
  }
}
