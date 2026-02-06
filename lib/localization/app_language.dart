import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage {
  static const String _languageKey = 'selected_language';

  /// Global notifier (used by screens)
  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier(const Locale('en'));

  /// Load saved language from cache (call once per screen)
  static Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_languageKey) ?? 'en';
    localeNotifier.value = Locale(code);
  }

  /// Change language + save to cache
  static Future<void> changeLanguage(Locale locale) async {
    localeNotifier.value = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
  }
}
