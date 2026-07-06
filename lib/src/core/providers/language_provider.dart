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
  Locale get locale => Locale(_code);

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      // Language was chosen before → go straight to the app, don't ask again
      _code   = saved;
      _status = LanguageStatus.selected;
    } else {
      // First launch → show language selection page
      _status = LanguageStatus.notSelected;
    }
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _code   = languageCode;
    _status = LanguageStatus.selected;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, languageCode);
    notifyListeners();
  }
}
