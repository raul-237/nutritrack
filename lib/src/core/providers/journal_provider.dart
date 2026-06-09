import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/meal_model.dart';

class JournalProvider extends ChangeNotifier {
  List<DaySummary> _weeklyData = [];
  List<DaySummary> _historyData = [];
  bool _loading = false;
  String? _error;

  List<DaySummary> get weeklyData => _weeklyData;
  List<DaySummary> get historyData => _historyData;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadWeekly() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get('/journal/weekly');
      _weeklyData = (data['days'] as List)
          .map((e) => DaySummary.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadHistory({int days = 30}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.get('/journal/history?days=$days');
      _historyData = (data['days'] as List)
          .map((e) => DaySummary.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
