import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  LanguageProvider(String initialLang) {
    _locale = Locale(initialLang);
  }

  Future<void> changeLanguage(Locale type) async {
    final prefs = await SharedPreferences.getInstance();
    if (_locale == type) {
      return;
    }
    if (type == const Locale('fr')) {
      _locale = const Locale('fr');
      await prefs.setString('language_code', 'fr');
    } else if (type == const Locale('en')) {
      _locale = const Locale('en');
      await prefs.setString('language_code', 'en');
    } else if (type == const Locale('de')) {
      _locale = const Locale('de');
      await prefs.setString('language_code', 'de');
    } else {
      _locale = const Locale('fr');
      await prefs.setString('language_code', 'fr');
    }
    notifyListeners();
  }
}
