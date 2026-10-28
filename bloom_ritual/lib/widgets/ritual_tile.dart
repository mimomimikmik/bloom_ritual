import 'package:flutter/material.dart';

import '../theme.dart';
import '../models/ritual.dart';

class RitualTile extends StatelessWidget {
  final Ritual ritual;
  final VoidCallback onToggle;

  const RitualTile({super.key, required this.ritual, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isDone = ritual.isDone;

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDone
              ? BloomColors.primaryLight.withOpacity(0.5)
              : BloomColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDone ? BloomColors.primary : Colors.transparent,
            width: 1.5,
          ),
          // Efek bayangan tipis hanya jika belum selesai
          boxShadow: isDone
              ? []
              : [
                  BoxShadow(
                    color: BloomColors.primary.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Emoji
            Text(
              ritual.emoji,
              style: TextStyle(
                fontSize: 28,
                // Redupkan sedikit jika sudah selesai
                color: isDone ? Colors.black38 : null,
              ),
            ),
            const SizedBox(width: 16),

            // Nama Ritual
            Expanded(
              child: Text(
                ritual.name,
                style: BloomText.bodyBold.copyWith(
                  fontSize: 15,
                  color: isDone
                      ? BloomColors.primaryDark
                      : BloomColors.textDark,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                  decorationColor: BloomColors.primaryDark,
                  decorationThickness: 2,
                ),
              ),
            ),

            // Tombol Checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDone ? BloomColors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone ? BloomColors.primary : BloomColors.textLight,
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
