import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LanguageStatus { unknown, selected, notSelected }

class LanguageProvider extends ChangeNotifier {
  static const _key = 'selected_language';

  LanguageStatus _status = LanguageStatus.unknown;
  String _code = 'fr';

  LanguageStatus get status => _status;
  String get code => _code;
  bool get isSelected => _status == LanguageStatus.selected;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    // Restore the previously chosen code (for locale), but always require
    // the user to confirm via the language page on every cold start.
    if (saved != null) _code = saved;
    _status = LanguageStatus.notSelected;
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _code = languageCode;
    _status = LanguageStatus.selected;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, languageCode);
    notifyListeners();
  }
}
