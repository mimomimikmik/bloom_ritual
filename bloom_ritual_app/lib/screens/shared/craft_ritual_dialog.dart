import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/ritual.dart';
import '../../providers/bloom_provider.dart';
import '../../theme/app_colors.dart';

class CraftRitualDialog extends StatefulWidget {
  const CraftRitualDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CraftRitualDialog(),
    );
  }

  @override
  State<CraftRitualDialog> createState() => _CraftRitualDialogState();
}

class _CraftRitualDialogState extends State<CraftRitualDialog> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController(text: '5');
  final _targetController = TextEditingController(text: '1');

  String _selectedEmoji = '🌸';
  String _selectedCategory = 'Mindfulness';
  String _selectedTimeBlock = 'Morning';
  Color _selectedColor = const Color(0xFF9D88CA);

  final List<String> _emojis = [
    '🌸',
    '🌿',
    '✨',
    '💧',
    '📖',
    '🧘',
    '☀️',
    '📚',
    '🌬️',
    '🕯️',
    '🍵',
    '🌙',
    '🧴',
    '💆',
    '🚶',
    '🌺',
  ];

  final List<String> _categories = [
    'Mindfulness',
    'Wellness',
    'Movement',
    'Self-Care',
    'Morning',
    'Custom',
  ];

  final List<String> _timeBlocks = ['Morning', 'Afternoon', 'Evening'];

  final Map<String, Color> _colorOptions = {
    'Lavender': const Color(0xFF9D88CA),
    'Peach': const Color(0xFFFF9E71),
    'Mint': const Color(0xFF5D9F88),
    'Rose': const Color(0xFFF7A8B8),
    'Sky': const Color(0xFF7EB6E0),
    'Sage': const Color(0xFF9DC5A0),
  };

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _saveRitual() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please give your ritual a name 🌸',
            style: GoogleFonts.nunitoSans(),
          ),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final provider = context.read<BloomProvider>();
    final newId = DateTime.now().millisecondsSinceEpoch.toString();

    final newRitual = Ritual(
      id: newId,
      name: name,
      emoji: _selectedEmoji,
      color: _selectedColor,
      duration: int.tryParse(_durationController.text) ?? 5,
      category: _selectedCategory,
      description: _descriptionController.text.trim().isEmpty
          ? 'A custom ritual crafted with love 💖'
          : _descriptionController.text.trim(),
      targetCount: int.tryParse(_targetController.text) ?? 1,
      counterEmoji: _selectedEmoji,
      counterUnit: 'time',
      isHydrationRitual: false,
      timeBlock: _selectedTimeBlock,
      specialTag: 'Custom',
    );

    provider.addCustomRitual(newRitual);
    provider.addBlooms(20);
    provider
        .triggerChimes(); // ⬅️ TAMBAH: bunyi lonceng + getaran saat ritual dibuat

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🌸 "$name" crafted! +20 Blooms ✨',
          style: GoogleFonts.nunitoSans(),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33675492),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF675492), Color(0xFF9D88CA)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🪄', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Craft New Ritual',
                        style: GoogleFonts.quicksand(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Design your own gentle ritual 🌸',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Emoji picker
            _buildLabel('Choose an emoji'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((emoji) {
                final isSel = emoji == _selectedEmoji;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEmoji = emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.primaryFixed
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: isSel
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Name
            _buildLabel('Ritual name'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
              decoration: _inputDecoration(
                hint: 'e.g., Evening Tea Ritual',
                icon: Icons.edit_outlined,
              ),
            ),

            const SizedBox(height: 14),

            // Description
            _buildLabel('Gentle description (optional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              style: GoogleFonts.nunitoSans(
                fontSize: 14,
                color: AppColors.onSurface,
              ),
              decoration: _inputDecoration(
                hint: 'Describe your ritual with kindness...',
                icon: Icons.notes_rounded,
              ),
            ),

            const SizedBox(height: 14),

            // Duration & Target
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Duration (min)'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        decoration: _inputDecoration(
                          hint: '5',
                          icon: Icons.timer_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Daily target'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _targetController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        decoration: _inputDecoration(
                          hint: '1',
                          icon: Icons.flag_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Category
            _buildLabel('Category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final isSel = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.primary
                          : Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSel
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                    ),
                    child: Text(
                      cat,
                      style: GoogleFonts.nunitoSans(
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                        color:
                            isSel ? Colors.white : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Time block
            _buildLabel('When?'),
            const SizedBox(height: 8),
            Row(
              children: _timeBlocks.map((tb) {
                final isSel = tb == _selectedTimeBlock;
                final icon = tb == 'Morning'
                    ? Icons.wb_sunny_outlined
                    : tb == 'Afternoon'
                        ? Icons.wb_cloudy_outlined
                        : Icons.nightlight_outlined;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTimeBlock = tb),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSel
                              ? AppColors.primary
                              : AppColors.outlineVariant,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            size: 16,
                            color: isSel
                                ? Colors.white
                                : AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tb,
                            style: GoogleFonts.nunitoSans(
                              fontSize: 12,
                              fontWeight:
                                  isSel ? FontWeight.w700 : FontWeight.w600,
                              color: isSel
                                  ? Colors.white
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Color picker
            _buildLabel('Ritual color'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _colorOptions.entries.map((entry) {
                final isSel = entry.value == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = entry.value),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: isSel
                          ? Border.all(color: AppColors.onSurface, width: 2.5)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: entry.value.withOpacity(0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isSel
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _saveRitual,
                icon: const Text('🌸', style: TextStyle(fontSize: 20)),
                label: Text(
                  'Craft My Ritual (+20 Blooms)',
                  style: GoogleFonts.quicksand(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  shadowColor: AppColors.primary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.nunitoSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.nunitoSans(
        fontSize: 13,
        color: AppColors.outline,
      ),
      prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
      filled: true,
      fillColor: Colors.white.withOpacity(0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.outlineVariant.withOpacity(0.5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.outlineVariant.withOpacity(0.5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
