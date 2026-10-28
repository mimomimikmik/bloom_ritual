import 'package:flutter/material.dart';

import '../theme.dart';
import '../models/ritual.dart';

class RitualTile extends StatelessWidget {
  final Ritual ritual;
  final VoidCallback onToggle;

  const RitualTile({super.key, required this.ritual, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final bloom = context.bloomTheme;
    final text = context.bloomText;
    final isDone = ritual.isDone;

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDone ? bloom.primaryLight.withOpacity(0.5) : bloom.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDone ? bloom.primary : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isDone
              ? []
              : [
                  BoxShadow(
                    color: bloom.primary.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            Text(
              ritual.emoji,
              style: TextStyle(
                fontSize: 28,
                color: isDone ? Colors.black38 : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ritual.name,
                    style: text.bodyBold.copyWith(
                      fontSize: 15,
                      color: isDone ? bloom.primaryDark : bloom.textDark,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: bloom.primaryDark,
                      decorationThickness: 2,
                    ),
                  ),
                  if (ritual.note != null && ritual.note!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      ritual.note!,
                      style: text.caption.copyWith(
                        fontStyle: FontStyle.italic,
                        color: bloom.textMedium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDone ? bloom.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone ? bloom.primary : bloom.textLight,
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
