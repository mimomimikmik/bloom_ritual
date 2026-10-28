import 'package:flutter/material.dart';

import '../theme.dart';

class StreakCard extends StatelessWidget {
  final int streakCount;
  final int completedToday;
  final int totalRituals;

  const StreakCard({
    super.key,
    required this.streakCount,
    required this.completedToday,
    required this.totalRituals,
  });

  @override
  Widget build(BuildContext context) {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    final progress = totalRituals == 0 ? 0.0 : completedToday / totalRituals;
    final isAllDone = totalRituals > 0 && completedToday == totalRituals;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: isAllDone ? bloom.successGradient : bloom.primaryGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: (isAllDone ? bloom.success : bloom.primary).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$streakCount Hari Streak',
                        style: text.heading3.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAllDone
                            ? 'Luar biasa! Semua ritual selesai.'
                            : 'Ayo selesaikan ritualmu hari ini!',
                        style: text.caption.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (isAllDone)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ritual Hari Ini',
                style: text.bodyBold.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
              Text(
                '$completedToday / $totalRituals selesai',
                style: text.bodyBold.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
