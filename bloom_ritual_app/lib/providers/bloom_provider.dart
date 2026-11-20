import 'package:flutter/material.dart';
import '../models/ritual.dart';
import '../data/ritual_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/ritual_bundle.dart';

class BloomProvider extends ChangeNotifier {
  late List<Ritual> _rituals;
  final int _streakDays = 1;
  // final String _userName = 'Tania';
  String _displayName = 'Tania';
  String? _avatarPath; // Path file gambar (dari image_picker)

  String get displayName => _displayName;
  String? get avatarPath => _avatarPath;

  final Set<String> _selectedRitualIds = {'1', '2', '3', '4', '5', '6'};
  final Map<String, List<String>> _ritualNotes = {
    '1': [
      'Felt so peaceful in the morning sunlight.',
      'Focused on deep gratitude.'
    ],
    '2': ['Drank 4 glasses by noon! Feeling refreshed.'],
  };

  int _hydrationGlasses = 0;
  final int _hydrationGoal = 8;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _notificationsEnabled = true;
  bool _chimesActive = false;

  // 🔽 Flag persisten agar dialog "All Rituals Bloomed" cuma muncul sekali per hari
  bool _hasShownFullBloomToday = false;

  String _selectedMood = '';
  String get selectedMood => _selectedMood;

  void setMood(String mood) {
    if (_selectedMood == mood) return;
    _selectedMood = mood;
    notifyListeners();
    _saveToPrefs();
  }

  void setDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _displayName = trimmed;
    _saveToPrefs();
    notifyListeners();
  }

  void setAvatarPath(String? path) {
    _avatarPath = path;
    _saveToPrefs();
    notifyListeners();
  }

  int _totalBloomsEarned = 14;
  List<int> _weeklyCompleted = List.generate(7, (index) => 0);

  final Map<DateTime, Map<String, bool>> _dailyHistory = {};
  final Map<DateTime, Map<String, List<String>>> _dailyNotes = {};

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static const String _keyDailyHistory = 'bloom_daily_history';
  static const String _keyDailyNotes = 'bloom_daily_notes';
  static const String _keyCompletedRituals = 'bloom_completed_rituals';
  static const String _keyTotalBlooms = 'bloom_total_blooms';
  static const String _keyRitualNotes = 'bloom_ritual_notes';
  static const String _keyCustomRituals = 'bloom_custom_rituals';
  static const String _keySelectedRituals = 'bloom_selected_rituals';
  static const String _keyRitualCharm = 'bloom_ritual_charm';
  static const String _keyRitualCadence = 'bloom_ritual_cadence';
  static const String _keyRitualTargetCount = 'bloom_ritual_target_count';
  static const String _keyRitualReminderTime = 'bloom_ritual_reminder_time';
  static const String _keyRitualCompletedCount = 'bloom_ritual_completed_count';
  static const String _keyFavoriteRituals = 'bloom_favorite_rituals';
  static const String _keySelectedMood = 'bloom_selected_mood';
  static const String _keyLastCompletedDate = 'bloom_last_completed_date';
  static const String _keyNotificationsEnabled = 'bloom_notifications_enabled';
  static const String _keySelectedTheme = 'bloom_selected_theme';
  static const String _keySelectedFeel = 'bloom_selected_feel';
  static const String _keyHydrationGlasses = 'bloom_hydration_glasses';
  static const String _keyHasShownFullBloomToday =
      'bloom_has_shown_full_bloom_today';

  final Map<String, String> _ritualCadence = {};
  final Map<String, String> _ritualCharm = {};
  final Map<String, String> _ritualReminderTime = {};
  final Map<String, int> _ritualTargetCount = {};
  final Map<String, int> _ritualCompletedCount = {};

  BloomProvider() {
    _rituals = RitualData.getRituals();
    for (var r in _rituals) {
      r.isSelected = _selectedRitualIds.contains(r.id);
    }
    _weeklyCompleted = [3, 4, 5, 4, 5, 6, 0];

    _startDate = _dateOnly(DateTime.now().subtract(const Duration(days: 30)));
  }

  Future<void> init() async {
    await _loadFromPrefs();
    await _loadBundles(); // 👈 Tambahkan ini
    await initNotifications();
    await scheduleAllReminders();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final historyStr = prefs.getString(_keyDailyHistory);
      if (historyStr != null && historyStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(historyStr);
          _dailyHistory.clear();
          decoded.forEach((dateKey, value) {
            final date = DateTime.parse(dateKey);
            _dailyHistory[_dateOnly(date)] = Map<String, bool>.from(value);
          });
        } catch (e) {
          debugPrint("Gagal load history: $e");
        }
      }

      final notesStr = prefs.getString(_keyDailyNotes);
      if (notesStr != null && notesStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(notesStr);
          _dailyNotes.clear();
          decoded.forEach((dateKey, value) {
            final date = DateTime.parse(dateKey);
            final Map<String, List<String>> dayNotes = {};
            (value as Map<String, dynamic>).forEach((ritualId, noteList) {
              dayNotes[ritualId] = List<String>.from(noteList);
            });
            _dailyNotes[_dateOnly(date)] = dayNotes;
          });
        } catch (_) {}
      }

      final selectedStr = prefs.getString(_keySelectedRituals);
      if (selectedStr != null && selectedStr.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(selectedStr);
          _selectedRitualIds.clear();
          _selectedRitualIds.addAll(List<String>.from(decoded));
        } catch (_) {}
      }

      final customRitualsStr = prefs.getString(_keyCustomRituals);
      if (customRitualsStr != null && customRitualsStr.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(customRitualsStr);
          for (final item in decoded) {
            final customRitual = _ritualFromMap(item as Map<String, dynamic>);
            if (!_rituals.any((r) => r.id == customRitual.id)) {
              _rituals.add(customRitual);
              if (!customRitual.isArchived) {
                _selectedRitualIds.add(customRitual.id);
              }
            }
          }
        } catch (_) {}
      }

      final lastDateStr = prefs.getString(_keyLastCompletedDate);
      final todayStr = _dateOnly(DateTime.now()).toIso8601String();

      // 🔽 SELALU load display name & avatar, di luar kondisi tanggal
      _displayName = prefs.getString('bloom_display_name') ?? 'Tania';
      _avatarPath = prefs.getString('bloom_avatar_path');

      if (lastDateStr == todayStr) {
        final completedStr = prefs.getString(_keyCompletedRituals);
        if (completedStr != null && completedStr.isNotEmpty) {
          try {
            final List<dynamic> completedList = jsonDecode(completedStr);
            final Set<String> completedIds = Set<String>.from(completedList);
            for (var r in _rituals) {
              r.isCompleted = completedIds.contains(r.id);
            }
          } catch (_) {}
        }
        _hydrationGlasses = prefs.getInt(_keyHydrationGlasses) ?? 0;
      } else {
        for (var r in _rituals) {
          r.isCompleted = false;
        }
        _selectedMood = '';
        _ritualCompletedCount.clear();
        _hydrationGlasses = 0;

        await prefs.setString(_keyLastCompletedDate, todayStr);
        await prefs.setString(_keyCompletedRituals, jsonEncode([]));
        await prefs.setString(_keyRitualCompletedCount, jsonEncode({}));
        await prefs.setInt(_keyTotalBlooms, _totalBloomsEarned);
        await prefs.setString(_keySelectedMood, _selectedMood);
        await prefs.setInt(_keyHydrationGlasses, 0);
      }

      final blooms = prefs.getInt(_keyTotalBlooms);
      if (blooms != null) _totalBloomsEarned = blooms;

      final ritualNotesStr = prefs.getString(_keyRitualNotes);
      if (ritualNotesStr != null && ritualNotesStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(ritualNotesStr);
          _ritualNotes.clear();
          decoded.forEach((ritualId, noteList) {
            _ritualNotes[ritualId] = List<String>.from(noteList);
          });
        } catch (_) {}
      }

      final charmStr = prefs.getString(_keyRitualCharm);
      if (charmStr != null && charmStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(charmStr);
          _ritualCharm.clear();
          decoded.forEach((k, v) => _ritualCharm[k] = v as String);
        } catch (_) {}
      }

      final cadenceStr = prefs.getString(_keyRitualCadence);
      if (cadenceStr != null && cadenceStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(cadenceStr);
          _ritualCadence.clear();
          decoded.forEach((k, v) => _ritualCadence[k] = v as String);
        } catch (_) {}
      }

      final targetStr = prefs.getString(_keyRitualTargetCount);
      if (targetStr != null && targetStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(targetStr);
          _ritualTargetCount.clear();
          decoded.forEach((k, v) => _ritualTargetCount[k] = v as int);
        } catch (_) {}
      }

      final reminderStr = prefs.getString(_keyRitualReminderTime);
      if (reminderStr != null && reminderStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(reminderStr);
          _ritualReminderTime.clear();
          decoded.forEach((k, v) => _ritualReminderTime[k] = v as String);
        } catch (_) {}
      }

      final completedCountStr = prefs.getString(_keyRitualCompletedCount);
      if (completedCountStr != null && completedCountStr.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(completedCountStr);
          _ritualCompletedCount.clear();
          decoded.forEach((k, v) => _ritualCompletedCount[k] = v as int);
        } catch (_) {}
      }

      final favoriteStr = prefs.getString(_keyFavoriteRituals);
      if (favoriteStr != null && favoriteStr.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(favoriteStr);
          final Set<String> favoriteIds = Set<String>.from(decoded);
          for (var r in _rituals) {
            r.isFavorite = favoriteIds.contains(r.id);
          }
        } catch (_) {}
      }

      final moodStr = prefs.getString(_keySelectedMood);
      if (moodStr != null && moodStr.isNotEmpty) {
        _selectedMood = moodStr;
      }

      _notificationsEnabled = prefs.getBool(_keyNotificationsEnabled) ?? true;
      _selectedTheme = prefs.getString(_keySelectedTheme) ?? 'Lavender Bloom';
      _selectedFeel = prefs.getString(_keySelectedFeel) ?? 'Pill';
      _activeTab = prefs.getString(_keyActiveTab) ?? 'Active';

      // 🔽 Load flag full bloom persisten (cek tanggal)
      final lastShownDate =
          prefs.getString('${_keyHasShownFullBloomToday}_date');
      final todayStrForBloom = _dateOnly(DateTime.now()).toIso8601String();
      if (lastShownDate == todayStrForBloom) {
        _hasShownFullBloomToday =
            prefs.getBool(_keyHasShownFullBloomToday) ?? false;
      } else {
        _hasShownFullBloomToday = false;
      }

      for (var r in _rituals) {
        _ritualTargetCount.putIfAbsent(r.id, () => r.targetCount ?? 5);
        _ritualCadence.putIfAbsent(r.id, () => 'Everyday');
        _ritualCharm.putIfAbsent(r.id, () => 'Water Drop');
        _ritualReminderTime.putIfAbsent(
            r.id, () => r.reminderTime ?? '07:30 AM');
        _ritualCompletedCount.putIfAbsent(r.id, () => 0);
      }

      if (_weeklyCompleted.length >= 7) {
        _weeklyCompleted[6] = completedCount;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error load prefs: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final historyMap = <String, dynamic>{};
      _dailyHistory.forEach((date, map) {
        historyMap[date.toIso8601String()] = map;
      });
      await prefs.setString(_keyDailyHistory, jsonEncode(historyMap));

      final notesMap = <String, dynamic>{};
      _dailyNotes.forEach((date, map) {
        notesMap[date.toIso8601String()] = map;
      });
      await prefs.setString(_keyDailyNotes, jsonEncode(notesMap));

      final completedIds =
          _rituals.where((r) => r.isCompleted).map((r) => r.id).toList();
      await prefs.setString(_keyCompletedRituals, jsonEncode(completedIds));

      await prefs.setInt(_keyTotalBlooms, _totalBloomsEarned);
      await prefs.setString(_keyRitualNotes, jsonEncode(_ritualNotes));

      final defaultRituals = RitualData.getRituals();
      final defaultIds = defaultRituals.map((r) => r.id).toSet();
      final customRituals = _rituals
          .where((r) => !defaultIds.contains(r.id))
          .map((r) => _ritualToMap(r))
          .toList();
      await prefs.setString(_keyCustomRituals, jsonEncode(customRituals));

      final selectedList = _selectedRitualIds.toList();
      await prefs.setString(_keySelectedRituals, jsonEncode(selectedList));

      await prefs.setString(_keyRitualCharm, jsonEncode(_ritualCharm));
      await prefs.setString(_keyRitualCadence, jsonEncode(_ritualCadence));
      await prefs.setString(
          _keyRitualTargetCount, jsonEncode(_ritualTargetCount));
      await prefs.setString(
          _keyRitualReminderTime, jsonEncode(_ritualReminderTime));
      await prefs.setString(
          _keyRitualCompletedCount, jsonEncode(_ritualCompletedCount));

      final favoriteIds =
          _rituals.where((r) => r.isFavorite).map((r) => r.id).toList();
      await prefs.setString(_keyFavoriteRituals, jsonEncode(favoriteIds));

      await prefs.setString(_keySelectedMood, _selectedMood);
      await prefs.setBool(_keyNotificationsEnabled, _notificationsEnabled);
      await prefs.setString(_keySelectedTheme, _selectedTheme);
      await prefs.setString(_keySelectedFeel, _selectedFeel);
      await prefs.setString(
          _keyLastCompletedDate, _dateOnly(DateTime.now()).toIso8601String());

      await prefs.setInt(_keyHydrationGlasses, _hydrationGlasses);
      await prefs.setString(_keyActiveTab, _activeTab);

      // 🔽 Save flag full bloom persisten + tanggal
      await prefs.setBool(_keyHasShownFullBloomToday, _hasShownFullBloomToday);
      await prefs.setString('${_keyHasShownFullBloomToday}_date',
          _dateOnly(DateTime.now()).toIso8601String());

      await prefs.setString('bloom_display_name', _displayName);
      if (_avatarPath != null) {
        await prefs.setString('bloom_avatar_path', _avatarPath!);
      } else {
        await prefs.remove('bloom_avatar_path');
      }
    } catch (e) {
      debugPrint('Error save prefs: $e');
    }
  }

  // ===== GETTER =====
  List<Ritual> get rituals => _rituals;
  List<Ritual> get activeRituals => _rituals
      .where((r) => _selectedRitualIds.contains(r.id) && !r.isArchived)
      .toList();
  List<Ritual> get allRituals => _rituals.where((r) => !r.isArchived).toList();
  List<Ritual> get completedRituals =>
      _rituals.where((r) => r.isCompleted && !r.isArchived).toList();

  int get streakDays => _streakDays;
  // String get userName => _userName;
  Set<String> get selectedRitualIds => _selectedRitualIds;
  Map<String, List<String>> get ritualNotes => _ritualNotes;
  int get hydrationGlasses => _hydrationGlasses;
  int get hydrationGoal => _hydrationGoal;
  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get chimesActive => _chimesActive;

  int get completedCount => activeRituals.where((r) => r.isCompleted).length;
  int get totalCount => activeRituals.length;
  bool get isFullBloom => totalCount > 0 && completedCount == totalCount;

  // 🔽 Getter + setter untuk flag full bloom persisten
  bool get hasShownFullBloomToday => _hasShownFullBloomToday;

  void markFullBloomDialogShown() {
    if (_hasShownFullBloomToday) return;
    _hasShownFullBloomToday = true;
    _saveToPrefs();
    notifyListeners();
  }

  void resetFullBloomDialogFlag() {
    if (!_hasShownFullBloomToday) return;
    _hasShownFullBloomToday = false;
    _saveToPrefs();
    notifyListeners();
  }

  int get totalBloomsEarned => _totalBloomsEarned;
  List<int> get weeklyCompleted => List.unmodifiable(_weeklyCompleted);

  double get consistencyRate =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  int get totalMindfulnessMinutes {
    return activeRituals
        .where((r) => r.isCompleted)
        .fold(0, (sum, r) => sum + r.duration);
  }

  Map<String, double> get categoryBreakdown {
    final Map<String, int> counts = {};
    int total = 0;
    for (var r in activeRituals) {
      if (r.isCompleted) {
        counts[r.category] = (counts[r.category] ?? 0) + 1;
        total++;
      }
    }
    if (total == 0) return {};
    return counts.map((k, v) => MapEntry(k, v / total));
  }

  void _recordHistory(String ritualId, bool isCompleted) {
    final today = _dateOnly(DateTime.now());
    _dailyHistory.putIfAbsent(today, () => {});
    _dailyHistory[today]![ritualId] = isCompleted;

    if (_dailyHistory[today]!.values.every((v) => v == false)) {
      _dailyHistory.remove(today);
    }
    _saveToPrefs();
  }

  void _recordDailyNote(String ritualId, String note) {
    final today = _dateOnly(DateTime.now());
    _dailyNotes.putIfAbsent(today, () => {});
    _dailyNotes[today]!.putIfAbsent(ritualId, () => []);
    _dailyNotes[today]![ritualId]!.insert(0, note);
    _saveToPrefs();
  }

  List<DateTime> get historyDates {
    final dates = _dailyHistory.keys.toList()..sort((a, b) => b.compareTo(a));
    return dates;
  }

  List<Ritual> getCompletedRitualsOn(DateTime date) {
    final day = _dateOnly(date);
    final map = _dailyHistory[day];
    if (map == null) return [];
    return _rituals.where((r) => map[r.id] == true).toList();
  }

  List<MapEntry<Ritual, bool>> getRitualsWithStatusOn(DateTime date) {
    final day = _dateOnly(date);
    final map = _dailyHistory[day];
    if (map == null) return [];

    final result = <MapEntry<Ritual, bool>>[];
    map.forEach((ritualId, isCompleted) {
      final ritual = getRitualById(ritualId);
      if (ritual != null) {
        result.add(MapEntry(ritual, isCompleted));
      }
    });
    return result;
  }

  List<String> getDailyNotesFor(DateTime date, String ritualId) {
    final day = _dateOnly(date);
    return _dailyNotes[day]?[ritualId] ?? [];
  }

  List<DateTime> getFilteredHistoryDates(String filter) {
    final all = historyDates;
    final now = _dateOnly(DateTime.now());
    switch (filter) {
      case 'This Week':
        final weekAgo = now.subtract(const Duration(days: 6));
        return all.where((d) => !d.isBefore(weekAgo)).toList();
      case 'Favorites 💖':
        return all.where((d) {
          final map = _dailyHistory[d] ?? {};
          return map.entries.any((e) {
            final r = getRitualById(e.key);
            return r != null && r.isFavorite && e.value == true;
          });
        }).toList();
      default:
        return all;
    }
  }

  List<MapEntry<Ritual, bool>> getFavoriteRitualsOn(DateTime date) {
    final day = _dateOnly(date);
    final map = _dailyHistory[day];
    if (map == null) return [];
    final result = <MapEntry<Ritual, bool>>[];
    for (final r in _rituals) {
      if (map.containsKey(r.id) && r.isFavorite) {
        result.add(MapEntry(r, map[r.id]!));
      }
    }
    return result;
  }

  void toggleRitualComplete(String id) {
    final index = _rituals.indexWhere((r) => r.id == id);
    if (index != -1) {
      final wasCompleted = _rituals[index].isCompleted;
      _rituals[index].isCompleted = !wasCompleted;

      if (!wasCompleted) {
        _totalBloomsEarned += 5;
      } else {
        _totalBloomsEarned = (_totalBloomsEarned - 5).clamp(0, 99999);
        // 🔽 Un-complete = full bloom batal, reset flag
        _hasShownFullBloomToday = false;
      }

      if (_hapticsEnabled) HapticFeedback.selectionClick();
      _recordHistory(id, _rituals[index].isCompleted);

      if (_weeklyCompleted.length >= 7) {
        _weeklyCompleted[6] = completedCount;
      }
      _saveToPrefs();
      notifyListeners();
    }
  }

  void completeAllForFullBloomDemo() {
    for (var r in _rituals) {
      if (_selectedRitualIds.contains(r.id) && !r.isCompleted) {
        r.isCompleted = true;
        _totalBloomsEarned += 5;
        _recordHistory(r.id, true);
      }
    }
    _weeklyCompleted[6] = completedCount;
    _saveToPrefs();
    notifyListeners();
  }

  void resetAllRituals() {
    for (var r in _rituals) {
      if (_selectedRitualIds.contains(r.id)) {
        r.isCompleted = false;
        _recordHistory(r.id, false);
      }
    }
    _weeklyCompleted[6] = 0;
    // 🔽 Reset flag
    _hasShownFullBloomToday = false;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleRitualSelection(String id) {
    if (_selectedRitualIds.contains(id)) {
      if (_selectedRitualIds.length > 1) {
        _selectedRitualIds.remove(id);
      }
    } else {
      _selectedRitualIds.add(id);
    }
    final index = _rituals.indexWhere((r) => r.id == id);
    if (index != -1) {
      _rituals[index].isSelected = _selectedRitualIds.contains(id);
    }
    notifyListeners();
  }

  int _generateNotificationId() {
    return (DateTime.now().millisecondsSinceEpoch % 100000) + 1000;
  }

  void addCustomRitual(Ritual ritual) {
    final int uniqueNotifId = _generateNotificationId();
    final newRitual = Ritual(
      id: ritual.id,
      notificationId: uniqueNotifId,
      name: ritual.name,
      emoji: ritual.emoji,
      color: ritual.color,
      duration: ritual.duration,
      category: ritual.category,
      description: ritual.description,
      benefits: ritual.benefits,
      instructions: ritual.instructions,
      isCompleted: ritual.isCompleted,
      isSelected: true,
      isFavorite: ritual.isFavorite,
      reminderTime: ritual.reminderTime,
      quote: ritual.quote,
      quoteAuthor: ritual.quoteAuthor,
      targetCount: ritual.targetCount,
      counterEmoji: ritual.counterEmoji,
      counterUnit: ritual.counterUnit,
      isHydrationRitual: ritual.isHydrationRitual,
      timeBlock: ritual.timeBlock,
      specialTag: ritual.specialTag,
      isArchived: ritual.isArchived,
    );

    _rituals.add(newRitual);
    _selectedRitualIds.add(newRitual.id);

    _ritualTargetCount.putIfAbsent(
        newRitual.id, () => newRitual.targetCount ?? 5);
    _ritualCadence.putIfAbsent(newRitual.id, () => 'Everyday');
    _ritualCharm.putIfAbsent(newRitual.id, () => 'Water Drop');
    _ritualReminderTime.putIfAbsent(
        newRitual.id, () => newRitual.reminderTime ?? '07:30 AM');
    _ritualCompletedCount.putIfAbsent(newRitual.id, () => 0);

    _saveToPrefs();
    notifyListeners();
  }

  void adoptRitualPack(String packName, List<Ritual> packRituals) {
    for (var ritual in packRituals) {
      final exists = _rituals.any((r) => r.name == ritual.name);
      if (!exists) {
        final uniqueNotifId = _generateNotificationId() + _rituals.length;
        final newRitual = Ritual(
          id: ritual.id,
          notificationId: uniqueNotifId,
          name: ritual.name,
          emoji: ritual.emoji,
          color: ritual.color,
          duration: ritual.duration,
          category: ritual.category,
          description: ritual.description,
          benefits: ritual.benefits,
          instructions: ritual.instructions,
          isCompleted: false,
          isSelected: true,
          isFavorite: ritual.isFavorite,
          reminderTime: ritual.reminderTime,
          quote: ritual.quote,
          quoteAuthor: ritual.quoteAuthor,
          targetCount: ritual.targetCount,
          counterEmoji: ritual.counterEmoji,
          counterUnit: ritual.counterUnit,
          isHydrationRitual: ritual.isHydrationRitual,
          timeBlock: ritual.timeBlock,
          specialTag: ritual.specialTag,
          isArchived: false,
        );
        _rituals.add(newRitual);
        _selectedRitualIds.add(newRitual.id);
        _ritualTargetCount.putIfAbsent(
            newRitual.id, () => newRitual.targetCount ?? 5);
        _ritualCadence.putIfAbsent(newRitual.id, () => 'Everyday');
        _ritualCharm.putIfAbsent(newRitual.id, () => 'Water Drop');
        _ritualReminderTime.putIfAbsent(
            newRitual.id, () => newRitual.reminderTime ?? '07:30 AM');
        _ritualCompletedCount.putIfAbsent(newRitual.id, () => 0);
      }
    }
    _totalBloomsEarned += 30;
    _saveToPrefs();
    notifyListeners();
  }

  String _selectedTheme = 'Lavender Bloom';
  String get selectedTheme => _selectedTheme;
  void setTheme(String theme) {
    _selectedTheme = theme;
    _saveToPrefs();
    notifyListeners();
  }

  String _selectedFeel = 'Pill';
  String get selectedFeel => _selectedFeel;
  void setFeel(String feel) {
    _selectedFeel = feel;
    _saveToPrefs();
    notifyListeners();
  }

  String _activeTab = 'Active';
  String get activeTab => _activeTab;
  static const String _keyActiveTab = 'bloom_active_tab';
  void setActiveTab(String tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  void toggleFavorite(String ritualId) {
    final index = _rituals.indexWhere((r) => r.id == ritualId);
    if (index != -1) {
      _rituals[index].isFavorite = !_rituals[index].isFavorite;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void toggleArchiveRitual(String ritualId) {
    final index = _rituals.indexWhere((r) => r.id == ritualId);
    if (index != -1) {
      _rituals[index].isArchived = !_rituals[index].isArchived;
      if (_rituals[index].isArchived) {
        _selectedRitualIds.remove(ritualId);
      } else {
        _selectedRitualIds.add(ritualId);
      }
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteRitual(String ritualId) {
    // Hapus dari daftar ritual
    _rituals.removeWhere((r) => r.id == ritualId);

    // Hapus dari daftar ritual yang dipilih (Active)
    _selectedRitualIds.remove(ritualId);

    // Hapus catatan, jadwal, dan state terkait ritual tersebut
    _ritualNotes.remove(ritualId);
    _ritualCadence.remove(ritualId);
    _ritualCharm.remove(ritualId);
    _ritualTargetCount.remove(ritualId);
    _ritualReminderTime.remove(ritualId);
    _ritualCompletedCount.remove(ritualId);

    // Simpan perubahan ke SharedPreferences
    _saveToPrefs();
    notifyListeners();
  }

  void removeExploreRitual(Ritual ritual) {
    // Cari ritual di daftar user yang namanya sama dengan ritual explore
    final index = _rituals
        .indexWhere((r) => r.name.toLowerCase() == ritual.name.toLowerCase());
    if (index != -1) {
      final existingId = _rituals[index].id;
      // Hapus dari daftar ritual dan daftar selected
      _rituals.removeAt(index);
      _selectedRitualIds.remove(existingId);

      _saveToPrefs();
      notifyListeners();
    }
  }

  List<Ritual> get archivedRituals =>
      _rituals.where((r) => r.isArchived).toList();

  List<Ritual> getRitualsByTimeBlock(String timeBlock) {
    return _rituals
        .where((r) =>
            _selectedRitualIds.contains(r.id) && r.timeBlock == timeBlock)
        .toList();
  }

  Map<String, List<Ritual>> get groupedActiveRituals {
    return {
      'Morning': getRitualsByTimeBlock('Morning'),
      'Afternoon': getRitualsByTimeBlock('Afternoon'),
      'Evening': getRitualsByTimeBlock('Evening'),
    };
  }

  void addBlooms(int amount) {
    _totalBloomsEarned += amount;
    _saveToPrefs();
    notifyListeners();
  }

  void addNote(String ritualId, String note) {
    if (note.trim().isEmpty) return;
    _ritualNotes.putIfAbsent(ritualId, () => []);
    _ritualNotes[ritualId]!.insert(0, note.trim());
    _recordDailyNote(ritualId, note.trim());
    _saveToPrefs();
    notifyListeners();
  }

  void incrementHydration() {
    if (_hydrationGlasses < _hydrationGoal) {
      _hydrationGlasses++;
      if (_hydrationGlasses == _hydrationGoal) {
        final index = _rituals.indexWhere((r) => r.id == '1');
        if (index != -1) _rituals[index].isCompleted = true;
      }
      _saveToPrefs();
      notifyListeners();
    }
  }

  void setHydration(int count) {
    _hydrationGlasses = count.clamp(0, _hydrationGoal);
    _saveToPrefs();
    notifyListeners();
  }

  void toggleSound(bool val) {
    _soundEnabled = val;
    notifyListeners();
  }

  void toggleHaptics(bool val) {
    _hapticsEnabled = val;
    if (val) HapticFeedback.mediumImpact();
    _saveToPrefs();
    notifyListeners();
  }

  // ===== NOTIFIKASI =====
  Future<void> initNotifications() async {
    if (_notifInitialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const android = AndroidInitializationSettings('@mipmap/launcher_icon');
      const ios = DarwinInitializationSettings();
      const settings = InitializationSettings(android: android, iOS: ios);
      await _notifications.initialize(settings: settings);

      final androidPlugin =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      try {
        await androidPlugin?.requestNotificationsPermission();
      } on PlatformException catch (e) {
        debugPrint('Gagal meminta izin notifikasi: ${e.code}');
      }
      _notifInitialized = true;
    } catch (e) {
      debugPrint('Init notifications error: $e');
    }
  }

  Future<void> scheduleAllReminders() async {
    try {
      await initNotifications();
      await _notifications.cancelAll();

      if (!_notificationsEnabled) return;

      final androidPlugin =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      bool canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      if (!canExact) {
        await androidPlugin?.requestExactAlarmsPermission();
        canExact =
            await androidPlugin?.canScheduleExactNotifications() ?? false;
      }

      for (final r in activeRituals) {
        final timeStr = getReminderTime(r.id);
        final parts = timeStr.split(' ');
        final hm = parts[0].split(':');
        int hour = int.tryParse(hm[0]) ?? 7;
        final minute = int.tryParse(hm[1]) ?? 30;
        final isPm = parts.length > 1 && parts[1] == 'PM';
        if (isPm && hour != 12) hour += 12;
        if (!isPm && hour == 12) hour = 0;

        final now = tz.TZDateTime.now(tz.local);
        var scheduled =
            tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }

        await _notifications.zonedSchedule(
          id: r.notificationId,
          title: '🌸 ${r.name}',
          body: 'It\'s time for your gentle ${r.name} ritual.',
          scheduledDate: scheduled,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'ritual_reminders',
              'Ritual Reminders',
              channelDescription: 'Gentle reminders for your rituals',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: canExact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      debugPrint('Schedule reminders error: $e');
    }
  }

  void toggleNotifications(bool val) async {
    _notificationsEnabled = val;
    _saveToPrefs();
    notifyListeners();
    if (val) {
      await scheduleAllReminders();
    } else {
      await _notifications.cancelAll();
    }
  }

  void triggerChimes() async {
    _chimesActive = true;
    notifyListeners();

    if (_soundEnabled) {
      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('audio/chime.mp3'));
      } catch (_) {}
    }

    if (_hapticsEnabled) HapticFeedback.lightImpact();

    Future.delayed(const Duration(milliseconds: 2500), () {
      _chimesActive = false;
      notifyListeners();
    });
  }

  // ===== STATE DINAMIS PER RITUAL =====
  String getCadence(String ritualId) => _ritualCadence[ritualId] ?? 'Everyday';
  void setCadence(String ritualId, String cadence) {
    _ritualCadence[ritualId] = cadence;
    _saveToPrefs();
    notifyListeners();
  }

  String getCharm(String ritualId) => _ritualCharm[ritualId] ?? 'Water Drop';
  void setCharm(String ritualId, String charm) {
    _ritualCharm[ritualId] = charm;
    _saveToPrefs();
    notifyListeners();
  }

  String getReminderTime(String ritualId) {
    if (_ritualReminderTime.containsKey(ritualId)) {
      return _ritualReminderTime[ritualId]!;
    }
    final ritual = getRitualById(ritualId);
    return ritual?.reminderTime ?? '07:30 AM';
  }

  void setReminderTime(String ritualId, String time) {
    _ritualReminderTime[ritualId] = time;
    _saveToPrefs();
    notifyListeners();
  }

  int getTargetCount(String ritualId) {
    if (_ritualTargetCount.containsKey(ritualId)) {
      return _ritualTargetCount[ritualId]!;
    }
    final ritual = getRitualById(ritualId);
    final defaultValue = ritual?.targetCount ?? 5;
    _ritualTargetCount[ritualId] = defaultValue;
    return defaultValue;
  }

  void setTargetCount(String ritualId, int count) {
    _ritualTargetCount[ritualId] = count.clamp(1, 50);

    final ritual = getRitualById(ritualId);
    if (ritual?.isHydrationRitual == true) {
      _hydrationGlasses = _hydrationGlasses.clamp(0, count);
    } else {
      if (_ritualCompletedCount.containsKey(ritualId)) {
        _ritualCompletedCount[ritualId] =
            _ritualCompletedCount[ritualId]!.clamp(0, count);
      }
    }

    _saveToPrefs();
    notifyListeners();
  }

  int getCompletedCount(String ritualId) {
    final ritual = getRitualById(ritualId);
    if (ritual?.isHydrationRitual == true) {
      return _hydrationGlasses;
    }
    return _ritualCompletedCount[ritualId] ?? 0;
  }

  void setCompletedCount(String ritualId, int count) {
    final ritual = getRitualById(ritualId);
    final target = getTargetCount(ritualId);
    final clamped = count.clamp(0, target);

    if (ritual?.isHydrationRitual == true) {
      _hydrationGlasses = clamped;
    } else {
      _ritualCompletedCount[ritualId] = clamped;
    }

    final index = _rituals.indexWhere((r) => r.id == ritualId);
    if (index != -1) {
      final wasCompleted = _rituals[index].isCompleted;
      final nowCompleted = clamped >= target;
      if (wasCompleted != nowCompleted) {
        _rituals[index].isCompleted = nowCompleted;
        if (nowCompleted) {
          _totalBloomsEarned += 5;
        } else {
          _totalBloomsEarned = (_totalBloomsEarned - 5).clamp(0, 99999);
          // 🔽 Reset flag saat turun dari complete
          _hasShownFullBloomToday = false;
        }
        _weeklyCompleted[6] = completedCount;
        _recordHistory(ritualId, nowCompleted);
      }
    }

    if (_weeklyCompleted.length >= 7) {
      _weeklyCompleted[6] = completedCount;
    }
    _saveToPrefs();
    notifyListeners();
  }

  void incrementCompletedCount(String ritualId) {
    final current = getCompletedCount(ritualId);
    setCompletedCount(ritualId, current + 1);
  }

  // ============================================================
  // ============== EXPLORE & BUNDLES STATE =====================
  // ============================================================

  // Data untuk tab Explore (Template Bawaan Aplikasi)
  final List<Ritual> _exploreRituals = RitualData.getExploreRituals();

  List<Ritual> get exploreRituals => _exploreRituals;

  void adoptExploreRitual(Ritual ritual) {
    // Cek apakah sudah ada (berdasarkan nama) agar tidak duplikat
    if (_rituals
        .any((r) => r.name.toLowerCase() == ritual.name.toLowerCase())) {
      return;
    }
    addCustomRitual(ritual);
  }

  // Data untuk Bundles
  List<RitualBundle> _bundles = [];
  List<RitualBundle> get bundles => _bundles;

  static const String _keyCustomBundles = 'bloom_custom_bundles';

  void createBundle(RitualBundle bundle) {
    _bundles.add(bundle);
    _saveBundles();
    notifyListeners();
  }

  void updateBundle(RitualBundle updatedBundle) {
    final index = _bundles.indexWhere((b) => b.id == updatedBundle.id);
    if (index != -1) {
      _bundles[index] = updatedBundle;
      _saveBundles();
      notifyListeners();
    }
  }

  void deleteBundle(String bundleId) {
    _bundles.removeWhere((b) => b.id == bundleId);
    _saveBundles();
    notifyListeners();
  }

  Future<void> _saveBundles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listMap = _bundles.map((b) => b.toMap()).toList();
      await prefs.setString(_keyCustomBundles, jsonEncode(listMap));
    } catch (e) {
      debugPrint('Error save bundles: $e');
    }
  }

  Future<void> _loadBundles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_keyCustomBundles);
      if (str != null && str.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(str);
        _bundles = decoded.map((e) => RitualBundle.fromMap(e)).toList();
      }

      // Tambahkan default bundles jika kosong (untuk demo)
      if (_bundles.isEmpty) {
        _bundles.addAll(RitualData.getDefaultBundles());
      }
    } catch (e) {
      debugPrint('Error load bundles: $e');
    }
  }

  Ritual? getRitualById(String id) {
    try {
      return _rituals.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _notifInitialized = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // ============================================================
  // ============== STATISTIK DINAMIS (PERBAIKAN) ===============
  // ============================================================

  // Filter Tanggal
  late DateTime _startDate;
  DateTime get startDate => _startDate;
  String _filterLabel = 'This Month';
  String get filterLabel => _filterLabel;

  void setDateFilter(DateTime start, String label) {
    _startDate = _dateOnly(start);
    _filterLabel = label;
    notifyListeners();
  }

  // Data Grafik Last 7 Days
  List<int> get last7DaysCompleted {
    final today = _dateOnly(DateTime.now());
    return List.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      final history = _dailyHistory[date] ?? {};
      return history.values.where((isDone) => isDone).length;
    });
  }

  // Data Grafik Last 4 Weeks
  List<int> get last4WeeksCompleted {
    final today = _dateOnly(DateTime.now());
    return List.generate(4, (weekIndex) {
      int total = 0;
      for (int day = 0; day < 7; day++) {
        final daysAgo = (3 - weekIndex) * 7 + day;
        final date = today.subtract(Duration(days: daysAgo));
        final history = _dailyHistory[date] ?? {};
        total += history.values.where((isDone) => isDone).length;
      }
      return total;
    });
  }

  // Petals Bloomed (Persentase per Ritual)
  List<Map<String, dynamic>> get ritualBreakdown {
    final today = _dateOnly(DateTime.now());
    final active = allRituals;

    DateTime effectiveStart;
    if (_filterLabel == 'All Time') {
      if (_dailyHistory.isNotEmpty) {
        effectiveStart =
            _dailyHistory.keys.reduce((a, b) => a.isBefore(b) ? a : b);
      } else {
        effectiveStart = today;
      }
    } else {
      effectiveStart = _startDate;
    }

    int totalDays = today.difference(effectiveStart).inDays + 1;
    if (totalDays < 1) totalDays = 1;

    return active.map((ritual) {
      int completedDays = 0;
      for (int i = 0; i < totalDays; i++) {
        final date = _dateOnly(effectiveStart.add(Duration(days: i)));
        if (_dailyHistory[date]?[ritual.id] == true) {
          completedDays++;
        }
      }

      final todayKey = _dateOnly(today);
      if (completedDays == 0 &&
          ritual.isCompleted &&
          _dailyHistory[todayKey]?[ritual.id] != true) {
        completedDays = 1;
      }

      final percent = (completedDays / totalDays).clamp(0.0, 1.0);

      return {
        'name': ritual.name,
        'emoji': ritual.emoji,
        'color': ritual.color,
        'percent': percent,
      };
    }).toList()
      ..sort(
          (a, b) => (b['percent'] as double).compareTo(a['percent'] as double));
  }

  // Total Ritual Selesai sesuai Filter
  int get filteredCompletedCount {
    final today = _dateOnly(DateTime.now());

    DateTime effectiveStart;
    if (_filterLabel == 'All Time') {
      if (_dailyHistory.isNotEmpty) {
        effectiveStart =
            _dailyHistory.keys.reduce((a, b) => a.isBefore(b) ? a : b);
      } else {
        effectiveStart = today;
      }
    } else {
      effectiveStart = _startDate;
    }

    int total = 0;
    int days = today.difference(effectiveStart).inDays + 1;
    if (days < 1) days = 1;

    for (int i = 0; i < days; i++) {
      final date = _dateOnly(effectiveStart.add(Duration(days: i)));
      final history = _dailyHistory[date] ?? {};
      total += history.values.where((isDone) => isDone).length;
    }
    return total;
  }
}

// ===== Helper: Serialize & Deserialize Ritual =====
Map<String, dynamic> _ritualToMap(Ritual r) {
  return {
    'id': r.id,
    'name': r.name,
    'emoji': r.emoji,
    'color': r.color.value,
    'duration': r.duration,
    'category': r.category,
    'description': r.description,
    'benefits': r.benefits,
    'instructions': r.instructions,
    'isCompleted': r.isCompleted,
    'isSelected': r.isSelected,
    'isFavorite': r.isFavorite,
    'reminderTime': r.reminderTime,
    'quote': r.quote,
    'quoteAuthor': r.quoteAuthor,
    'targetCount': r.targetCount,
    'counterEmoji': r.counterEmoji,
    'counterUnit': r.counterUnit,
    'isHydrationRitual': r.isHydrationRitual,
    'timeBlock': r.timeBlock,
    'specialTag': r.specialTag,
    'isArchived': r.isArchived,
  };
}

Ritual _ritualFromMap(Map<String, dynamic> m) {
  return Ritual(
    id: m['id'] as String,
    name: m['name'] as String,
    emoji: m['emoji'] as String,
    color: Color(m['color'] as int),
    duration: m['duration'] as int,
    category: m['category'] as String,
    description: (m['description'] as String?) ?? '',
    benefits: List<String>.from(m['benefits'] ?? []),
    instructions: List<String>.from(m['instructions'] ?? []),
    isCompleted: (m['isCompleted'] as bool?) ?? false,
    isSelected: (m['isSelected'] as bool?) ?? false,
    isFavorite: (m['isFavorite'] as bool?) ?? false,
    reminderTime: m['reminderTime'] as String?,
    quote: m['quote'] as String?,
    quoteAuthor: m['quoteAuthor'] as String?,
    targetCount: m['targetCount'] as int?,
    counterEmoji: m['counterEmoji'] as String?,
    counterUnit: m['counterUnit'] as String?,
    isHydrationRitual: (m['isHydrationRitual'] as bool?) ?? false,
    timeBlock: (m['timeBlock'] as String?) ?? 'Morning',
    specialTag: m['specialTag'] as String?,
    isArchived: (m['isArchived'] as bool?) ?? false,
  );
}
