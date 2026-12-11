// Job 9: State Management menggunakan Provider
// Job 10: SharedPreferences
//
// Mengelola pengaturan aplikasi KosFinder.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'isDarkMode';

  bool _isDarkMode = false;
  bool _isInitialized = false;

  bool get isDarkMode => _isDarkMode;
  bool get isInitialized => _isInitialized;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // Membaca pengaturan tema dari SharedPreferences.
  Future<void> loadSettings() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      _isDarkMode = preferences.getBool(_themeKey) ?? false;
    } catch (_) {
      _isDarkMode = false;
    }

    _isInitialized = true;
    notifyListeners();
  }

  // Mengubah tema dan menyimpan pengaturan.
  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setBool(_themeKey, value);
    } catch (_) {
      _isDarkMode = !value;
      notifyListeners();
    }
  }
}
