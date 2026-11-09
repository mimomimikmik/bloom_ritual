import 'package:flutter/material.dart';

class Ritual {
  final String id;
  final int notificationId;
  final String name;
  final String emoji;
  final Color color;
  final int duration; // minutes
  final String category;
  final String description;
  final List<String> benefits;
  final List<String> instructions;
  bool isCompleted;
  bool isSelected;
  bool isFavorite; // BARU: Untuk tombol Hati
  bool isArchived; // ← TAMBAHKAN INI

  // ===== FIELD BARU UNTUK DETAILS SCREEN =====
  final String? reminderTime; // ex: '07:30 AM'
  final String? quote; // quote khusus ritual
  final String? quoteAuthor; // ex: 'Bloom Companion'
  final int? targetCount; // target counter (gelas, halaman, dll)
  final String? counterEmoji; // emoji counter (🥤, 📖, 🧘)
  final String? counterUnit; // satuan (glass, page, min)
  final bool isHydrationRitual; // flag khusus ritual hidrasi

  // ===== FIELD BARU UNTUK SANCTUARY UI =====
  final String timeBlock; // ← TAMBAHKAN INI
  final String? specialTag; // ← TAMBAHKAN INI

  Ritual({
    required this.id,
    this.notificationId = 0,
    required this.name,
    required this.emoji,
    required this.color,
    required this.duration,
    required this.category,
    this.description = '',
    this.benefits = const [],
    this.instructions = const [],
    this.isCompleted = false,
    this.isSelected = false,
    this.isFavorite = false, // Default false
    // Field baru
    this.reminderTime,
    this.quote,
    this.quoteAuthor,
    this.targetCount,
    this.counterEmoji,
    this.counterUnit,
    this.isHydrationRitual = false,
    this.timeBlock = 'Morning', // Default value
    this.specialTag,
    this.isArchived = false, // ← TAMBAHKAN INI
  });
}
