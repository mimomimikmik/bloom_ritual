import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';
import '../../models/ritual_bundle.dart';
import '../shared/create_bundle_dialog.dart';

class AllBundlesScreen extends StatelessWidget {
  const AllBundlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();
    final bundles = provider.bundles;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('All Bundles',
            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => CreateBundleDialog.show(context),
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: bundles.length,
        itemBuilder: (context, index) {
          final bundle = bundles[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(bundle.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(bundle.title,
                            style: GoogleFonts.quicksand(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: () => CreateBundleDialog.show(context,
                            bundleToEdit: bundle),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 18, color: Colors.red),
                        onPressed: () => provider.deleteBundle(bundle.id),
                      ),
                    ],
                  ),
                  Text(bundle.description,
                      style: GoogleFonts.nunitoSans(fontSize: 12)),
                  const SizedBox(height: 8),
                  Text('${bundle.rituals.length} rituals included',
                      style: GoogleFonts.nunitoSans(
                          fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
