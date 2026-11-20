import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';

class ExploreRitualsScreen extends StatelessWidget {
  const ExploreRitualsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final explore = provider.exploreRituals;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Explore Rituals',
            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: explore.length,
        itemBuilder: (context, index) {
          final ritual = explore[index];

          // Cek apakah ritual ini sudah diadopsi (dicari berdasarkan nama)
          final bool isAdopted = provider.rituals
              .any((r) => r.name.toLowerCase() == ritual.name.toLowerCase());

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: ritual.color.withOpacity(0.2),
                child: Text(ritual.emoji, style: const TextStyle(fontSize: 20)),
              ),
              title: Text(ritual.name,
                  style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${ritual.description}\n⏱️ ${ritual.duration} mins',
                  style: GoogleFonts.nunitoSans(fontSize: 12)),
              isThreeLine: true,
              trailing: isAdopted
                  // 👇 Jika sudah diadopsi, tampilkan tombol Remove (merah)
                  ? OutlinedButton(
                      onPressed: () {
                        provider.removeExploreRitual(ritual);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  '🗑️ ${ritual.name} removed from your sanctuary')),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child:
                          const Text('Remove', style: TextStyle(fontSize: 11)),
                    )
                  // 👇 Jika belum diadopsi, tampilkan tombol Add (ungu)
                  : ElevatedButton(
                      onPressed: () {
                        provider.adoptExploreRitual(ritual);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('🌸 ${ritual.name} adopted!')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child:
                          const Text('+ Add', style: TextStyle(fontSize: 11)),
                    ),
            ),
          );
        },
      ),
    );
  }
}
