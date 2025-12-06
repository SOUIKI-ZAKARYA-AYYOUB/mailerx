import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  static const supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  static const _prefsKey = 'preferred_language_code';

  Locale _locale = _deviceLocale();
  bool _hasLoadedStored = false;

  LocaleProvider() {
    _loadStoredLocale();
  }

  Locale get locale => _locale;

  String get currentLanguageName {
    switch (_locale.languageCode) {
      case 'fr':
        return 'French';
      case 'ar':
        return 'Arabic';
      default:
        return 'English';
    }
  }

  Future<void> _loadStoredLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      if (code != null && code.isNotEmpty) {
        final supportedCodes =
            supportedLocales.map((l) => l.languageCode).toSet();
        if (supportedCodes.contains(code)) {
          _locale = Locale(code);
        }
      }
    } catch (_) {
      // Ignore and fall back to device locale.
    } finally {
      _hasLoadedStored = true;
      notifyListeners();
    }
  }

  static Locale _deviceLocale() {
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final supportedCodes =
        supportedLocales.map((l) => l.languageCode).toSet();
    if (supportedCodes.contains(device.languageCode)) {
      return Locale(device.languageCode);
    }
    return supportedLocales.first;
  }

  Future<void> setLanguage(String languageName) async {
    switch (languageName.toLowerCase()) {
      case 'french':
      case 'français':
        _locale = const Locale('fr');
        break;
      case 'arabic':
      case 'عربي':
        _locale = const Locale('ar');
        break;
      default:
        _locale = const Locale('en');
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, _locale.languageCode);
    } catch (_) {
      // Ignore persistence issues.
    }
    notifyListeners();
  }
}
