import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light) {
    _loadSavedTheme();
  }

  static const _prefsKey = 'preferred_theme_mode';

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_prefsKey);
      if (stored == 'dark') {
        emit(ThemeMode.dark);
      } else if (stored == 'light') {
        emit(ThemeMode.light);
      }
    } catch (_) {
      // Ignore persistence issues and keep default.
    }
  }

  Future<void> toggleTheme() async {
    final newMode =
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(newMode);
    await _persistTheme(newMode);
  }

  Future<void> _persistTheme(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = mode == ThemeMode.dark ? 'dark' : 'light';
      await prefs.setString(_prefsKey, value);
    } catch (_) {
      // Ignore persistence issues.
    }
  }
}
