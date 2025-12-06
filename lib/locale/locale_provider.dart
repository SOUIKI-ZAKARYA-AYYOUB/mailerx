import 'package:flutter/material.dart';

class LocaleProvider with ChangeNotifier {
  static const supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  Locale _locale = supportedLocales.first;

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

  void setLanguage(String languageName) {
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
    notifyListeners();
  }
}
