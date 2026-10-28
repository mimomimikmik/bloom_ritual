import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';

class ThemeProvider extends ChangeNotifier {
  static const _keyThemeName = 'theme_name';

  BloomColorTheme _currentTheme = BloomColorTheme.lavender;
  BloomColorTheme get currentTheme => _currentTheme;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyThemeName);
    _currentTheme = BloomColorTheme.fromName(saved);
    notifyListeners();
  }

  Future<void> changeTheme(BloomColorTheme newTheme) async {
    if (_currentTheme.name == newTheme.name) return;
    _currentTheme = newTheme;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeName, newTheme.name);
  }
}
