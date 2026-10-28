import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:collection/collection.dart';

import '../models/ritual.dart';

class StorageService {
  static const _keyRituals = 'rituals';
  static const _keyUserName = 'user_name';
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyRitualNames = 'ritual_names'; // ritual pilihan user
  // Tambahkan key baru
  static const _keyMoodHistory = 'mood_history';

  // ── Simpan semua ritual (termasuk hari lalu) ──
  static Future<void> saveRituals(List<Ritual> rituals) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = rituals.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_keyRituals, jsonList);
  }

  // ── Ambil semua ritual ──
  static Future<List<Ritual>> getAllRituals() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyRituals) ?? [];
    return jsonList.map((s) => Ritual.fromJson(jsonDecode(s))).toList();
  }

  // ── Ambil ritual hari ini ──
  static Future<List<Ritual>> getTodayRituals() async {
    final all = await getAllRituals();
    final today = DateTime.now();
    return all
        .where(
          (r) =>
              r.date.year == today.year &&
              r.date.month == today.month &&
              r.date.day == today.day,
        )
        .toList();
  }

  // ── Simpan ritual pilihan user (nama + emoji) ──
  static Future<void> saveRitualChoices(
    List<Map<String, String>> choices,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = choices
        .map((c) => jsonEncode({'name': c['name'], 'emoji': c['emoji']}))
        .toList();
    await prefs.setStringList(_keyRitualNames, jsonList);
  }

  static Future<List<Map<String, String>>> getRitualChoices() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyRitualNames) ?? [];
    return jsonList.map((s) {
      final m = jsonDecode(s);
      return {'name': m['name'].toString(), 'emoji': m['emoji'].toString()};
    }).toList();
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? 'Cantik';
  }

  static Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingDone, true);
  }

  static Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingDone) ?? false;
  }

  // ── Reset semua data ──
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<SharedPreferences> getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  // Fitur 5: Simpan Mood Harian
  static Future<void> saveMoodToday(String moodEmoji) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD
    final moodData = prefs.getStringList(_keyMoodHistory) ?? [];

    // Hapus mood hari ini jika sudah ada, lalu tambahkan yang baru
    moodData.removeWhere((m) => m.startsWith(today));
    moodData.add('$today|$moodEmoji');
    await prefs.setStringList(_keyMoodHistory, moodData);
  }

  static Future<String?> getTodayMood() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final moodData = prefs.getStringList(_keyMoodHistory) ?? [];
    final todayData = moodData.where((m) => m.startsWith(today)).firstOrNull;
    return todayData?.split('|')[1];
  }

  // Fitur 7: Ambil Histori (Bukan hanya hari ini)
  static Future<Map<String, List<Ritual>>> getHistory() async {
    final all = await getAllRituals();
    Map<String, List<Ritual>> grouped = {};
    for (var r in all) {
      final dateStr = r.date.toIso8601String().split('T')[0];
      grouped.putIfAbsent(dateStr, () => []).add(r);
    }
    return grouped;
  }
}
