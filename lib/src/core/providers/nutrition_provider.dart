import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/food_model.dart';
import '../models/meal_model.dart';

class NutritionProvider extends ChangeNotifier {
  // ── Food search ─────────────────────────────────────────────────────────
  List<FoodModel> _searchResults = [];
  bool _searchLoading = false;
  String? _searchError;

  List<FoodModel> get searchResults => _searchResults;
  bool get searchLoading => _searchLoading;
  String? get searchError => _searchError;

  Future<void> searchFoods(String query) async {
    _searchLoading = true;
    _searchError = null;
    notifyListeners();
    try {
      final data = await ApiService.get('/foods?q=${Uri.encodeComponent(query)}');
      _searchResults = (data['foods'] as List)
          .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _searchError = e.message;
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllFoods() async {
    _searchLoading = true;
    _searchError = null;
    notifyListeners();
    try {
      final data = await ApiService.get('/foods');
      _searchResults = (data['foods'] as List)
          .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _searchError = e.message;
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _searchError = null;
    notifyListeners();
  }

  // ── Today's meals ────────────────────────────────────────────────────────
  DaySummary? _todaySummary;
  bool _todayLoading = false;
  String? _todayError;
  MealModel? _lastSavedMeal;

  DaySummary? get todaySummary => _todaySummary;
  bool get todayLoading => _todayLoading;
  String? get todayError => _todayError;
  MealModel? get lastSavedMeal => _lastSavedMeal;

  Future<void> loadToday([String? dateStr]) async {
    _todayLoading = true;
    _todayError = null;
    notifyListeners();
    try {
      final date = dateStr ?? DateTime.now().toIso8601String().substring(0, 10);
      final data = await ApiService.get('/journal/daily?date=$date');
      _todaySummary = DaySummary.fromJson(data);
    } on ApiException catch (e) {
      _todayError = e.message;
    } finally {
      _todayLoading = false;
      notifyListeners();
    }
  }

  Future<MealModel?> saveMeal({
    required String mealType,
    required String date,
    required List<Map<String, dynamic>> items,
    String notes = '',
  }) async {
    try {
      final data = await ApiService.post('/meals', {
        'meal_type': mealType,
        'date': date,
        'items': items,
        'notes': notes,
      });
      _lastSavedMeal = MealModel.fromJson(data['meal'] as Map<String, dynamic>);
      await loadToday(date);
      return _lastSavedMeal;
    } on ApiException catch (e) {
      _todayError = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<void> deleteMeal(int mealId, String date) async {
    try {
      await ApiService.delete('/meals/$mealId');
      await loadToday(date);
    } on ApiException catch (e) {
      _todayError = e.message;
      notifyListeners();
    }
  }
}
