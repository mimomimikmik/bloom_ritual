import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ritual.dart';
import '../theme/app_colors.dart';
import 'clay_card.dart';

class RitualCard extends StatelessWidget {
  final Ritual ritual;
  final VoidCallback? onTap;
  final bool showCompleted;

  const RitualCard({
    super.key,
    required this.ritual,
    this.onTap,
    this.showCompleted = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClayCard(
        padding: const EdgeInsets.all(14),
        color: ritual.isCompleted
            ? ritual.color.withOpacity(0.12)
            : AppColors.surfaceContainerLowest,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: ritual.color.withOpacity(0.2),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.8),
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                  ),
                  BoxShadow(
                    color: ritual.color.withOpacity(0.3),
                    offset: const Offset(-2, -2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Text(ritual.emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ritual.name,
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${ritual.duration} min · ${ritual.category}',
                    style: GoogleFonts.nunitoSans(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (showCompleted)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: ritual.isCompleted ? ritual.color : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ritual.isCompleted ? ritual.color : AppColors.outlineVariant,
                    width: 2,
                  ),
                ),
                child: ritual.isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
