import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/ritual.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';

class NoteDialog extends StatefulWidget {
  final Ritual ritual;

  const NoteDialog({super.key, required this.ritual});

  static void show(BuildContext context, Ritual ritual) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteDialog(ritual: ritual),
    );
  }

  @override
  State<NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<NoteDialog> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _feelingController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _attachedImage;

  // 👇 TAMBAHKAN INI: State untuk melacak feeling yang dipilih
  String? _selectedFeeling;

  final List<String> _feelings = [
    '✨ Refreshed',
    '🌿 Calm & Light',
    '💧 Met 8/8 cups',
    '🌸 Midday boost',
    '☀️ Energized',
    '🧘‍♀️ Peaceful',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    _feelingController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _attachedImage = File(image.path);
      });
    }
  }

  // void _saveNote() {
  //   final note = _noteController.text.trim();
  //   final feeling = _feelingController.text.trim();

  //   if (note.isEmpty && feeling.isEmpty && _attachedImage == null) {
  //     Navigator.of(context).pop();
  //     return;
  //   }

  //   // Di sini kamu bisa menyimpan data ke provider (note, feeling, dan path gambar)
  //   // Contoh: context.read<BloomProvider>().addRitualNote(widget.ritual.id, note);

  //   // Untuk sementara kita simpan teks saja ke provider yang sudah ada
  //   context.read<BloomProvider>().addNote(
  //       widget.ritual.id, note.isNotEmpty ? note : '📸 Photo attached');

  //   Navigator.of(context).pop();
  // }

  void _saveNote() {
    final note = _noteController.text.trim();

    // Gabungkan feeling dan note
    String finalNote = "";
    if (_selectedFeeling != null) {
      finalNote += "$_selectedFeeling\n";
    }
    if (note.isNotEmpty) {
      finalNote += note;
    }

    if (finalNote.isEmpty && _attachedImage == null) {
      Navigator.of(context).pop();
      return;
    }

    // Simpan ke provider (menggunakan logika yang sudah ada)
    context.read<BloomProvider>().addNote(widget.ritual.id,
        finalNote.isNotEmpty ? finalNote : '📸 Photo attached');

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFCFAFE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- DRAG HANDLE ---
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- HEADER ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EBF5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.spa,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Gentle Reflection',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child:
                          const Icon(Icons.close, size: 18, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- JUDUL RITUAL ---
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.ritual.color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        widget.ritual.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.ritual.name,
                          style: GoogleFonts.quicksand(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          'How did this ritual make your body and heart feel today?',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- GENTLE FEELINGS (TAG CHIPS) ---
              Text(
                'GENTLE FEELINGS',
                style: GoogleFonts.nunitoSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: const Color(0xFFA093B8),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _feelings.map((feeling) {
                  // 👇 Cek apakah chip ini sedang dipilih
                  final isSelected = _selectedFeeling == feeling;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        // Jika diklik lagi, batalkan pilihan. Jika baru, pilih.
                        if (_selectedFeeling == feeling) {
                          _selectedFeeling = null;
                        } else {
                          _selectedFeeling = feeling;
                        }
                      });
                    },
                    child: _buildFeelingChip(feeling, isSelected),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // --- YOUR MINDFUL THOUGHT (TEXT FIELD) ---
              Text(
                'YOUR MINDFUL THOUGHT',
                style: GoogleFonts.nunitoSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: const Color(0xFFA093B8),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5DFEE)),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    TextField(
                      controller: _noteController,
                      maxLines: 4,
                      style: GoogleFonts.nunitoSans(fontSize: 14),
                      decoration: InputDecoration(
                        hintText:
                            'e.g., added lemon slices & mint leaves from the garden, felt so energized!',
                        hintStyle: GoogleFonts.nunitoSans(
                          fontSize: 13,
                          color: const Color(0xFFA093B8),
                          height: 1.4,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bookmark,
                                size: 12, color: Color(0xFF5D9F88)),
                            const SizedBox(width: 4),
                            Text(
                              'Saved to your petal diary',
                              style: GoogleFonts.nunitoSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF5D9F88),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '0/240',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 10,
                            color: const Color(0xFFA093B8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- ATTACH PHOTO BUTTON ---
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5DFEE)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_attachedImage == null) ...[
                        const Icon(Icons.camera_alt_outlined,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Attach photo of your moment',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ] else ...[
                        const Icon(Icons.check_circle,
                            size: 16, color: Color(0xFF5D9F88)),
                        const SizedBox(width: 8),
                        Text(
                          '1 photo attached 🌿',
                          style: GoogleFonts.nunitoSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5D9F88),
                          ),
                        ),
                        const Spacer(),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(_attachedImage!,
                              width: 30, height: 30, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // --- QUOTE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EBF5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('💖', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '"A single glass of water is self-love in liquid form."',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF5D4F7A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- TOMBOL AKSI (SKIP & SAVE) ---
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFFE5DFEE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: Text(
                        'Skip',
                        style: GoogleFonts.quicksand(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7E6BB5), Color(0xFFF2A385)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7E6BB5).withOpacity(0.3),
                            offset: const Offset(0, 4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _saveNote,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Save to Petals',
                              style: GoogleFonts.quicksand(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text('🌸', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildFeelingChip(String label, bool isSelected) {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //     decoration: BoxDecoration(
  //       color: isSelected ? const Color(0xFF246A55) : Colors.white,
  //       borderRadius: BorderRadius.circular(20),
  //       border: isSelected ? null : Border.all(color: const Color(0xFFE5DFEE)),
  //     ),
  //     child: Text(
  //       label,
  //       style: GoogleFonts.nunitoSans(
  //         fontSize: 12,
  //         fontWeight: FontWeight.w700,
  //         color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildFeelingChip(String label, bool isSelected) {
    return AnimatedContainer(
      // Gunakan AnimatedContainer untuk transisi warna
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF246A55) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? null : Border.all(color: const Color(0xFFE5DFEE)),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF246A55).withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ]
            : [],
      ),
      child: Text(
        label,
        style: GoogleFonts.nunitoSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
