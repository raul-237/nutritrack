import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/food_model.dart';
import '../models/meal_model.dart';
import '../services/nutrition_service.dart';
import '../services/seed_service.dart';

class NutritionProvider extends ChangeNotifier {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // ── Food search ───────────────────────────────────────────────────────────

  List<FoodModel> _searchResults = [];
  bool   _searchLoading = false;
  String? _searchError;

  List<FoodModel> get searchResults  => _searchResults;
  bool            get searchLoading  => _searchLoading;
  String?         get searchError    => _searchError;

  Future<void> loadAllFoods() async {
    _searchLoading = true;
    _searchError   = null;
    notifyListeners();
    try {
      await SeedService.seedIfEmpty();
      final snap = await _db.collection('foods').orderBy('name').get();
      _searchResults = snap.docs
          .map((d) => FoodModel.fromFirestore(d.id, d.data()))
          .toList();
    } catch (e) {
      _searchError = 'Impossible de charger les aliments : $e';
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchFoods(String query) async {
    _searchLoading = true;
    _searchError   = null;
    notifyListeners();
    try {
      final q = query.toLowerCase();
      final snap = await _db.collection('foods').orderBy('name').get();
      _searchResults = snap.docs
          .where((d) =>
              (d.data()['name'] as String? ?? '').toLowerCase().contains(q))
          .map((d) => FoodModel.fromFirestore(d.id, d.data()))
          .toList();
    } catch (e) {
      _searchError = 'Erreur de recherche : $e';
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _searchError   = null;
    notifyListeners();
  }

  // ── Today's summary ───────────────────────────────────────────────────────

  DaySummary? _todaySummary;
  bool   _todayLoading = false;
  String? _todayError;
  MealModel? _lastSavedMeal;

  DaySummary? get todaySummary  => _todaySummary;
  bool        get todayLoading  => _todayLoading;
  String?     get todayError    => _todayError;
  MealModel?  get lastSavedMeal => _lastSavedMeal;

  Future<void> loadToday([String? dateStr]) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _todayLoading = true;
    _todayError   = null;
    notifyListeners();
    try {
      final date   = dateStr ?? _today();
      final target = await _dailyTarget(uid);
      final meals  = await _mealsForDate(uid, date);

      _todaySummary = DaySummary.fromMeals(
          date: date, meals: meals, target: target);
    } catch (e) {
      _todayError = 'Impossible de charger le journal : $e';
    } finally {
      _todayLoading = false;
      notifyListeners();
    }
  }

  // ── Save meal ─────────────────────────────────────────────────────────────

  Future<MealModel?> saveMeal({
    required String mealType,
    required String date,
    required List<Map<String, dynamic>> items, // full food data + quantity_g
    String notes = '',
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    try {
      final totals      = NutritionService.calculateMealTotals(items);
      final dailyTarget = await _dailyTarget(uid);
      final healthScore = NutritionService.computeHealthScore(
        calories:    totals['calories']!,
        dailyTarget: dailyTarget,
        proteins:    totals['proteins']!,
        carbs:       totals['carbs']!,
        fats:        totals['fats']!,
      );

      final mealData = {
        'date':           date,
        'meal_type':      mealType,
        'notes':          notes,
        'total_calories': totals['calories'],
        'total_proteins': totals['proteins'],
        'total_carbs':    totals['carbs'],
        'total_fats':     totals['fats'],
        'health_score':   healthScore,
        'created_at':     FieldValue.serverTimestamp(),
        'items':          items,
      };

      final ref = await _db
          .collection('users').doc(uid)
          .collection('meals')
          .add(mealData);

      _lastSavedMeal = MealModel.fromFirestore(ref.id, mealData);
      await loadToday(date);
      return _lastSavedMeal;
    } catch (e) {
      _todayError = 'Erreur lors de l\'enregistrement : $e';
      notifyListeners();
      return null;
    }
  }

  // ── Delete meal ───────────────────────────────────────────────────────────

  Future<void> deleteMeal(String mealId, String date) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db
          .collection('users').doc(uid)
          .collection('meals').doc(mealId)
          .delete();
      await loadToday(date);
    } catch (e) {
      _todayError = 'Impossible de supprimer le repas : $e';
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<double> _dailyTarget(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return (doc.data()?['daily_calories'] as num?)?.toDouble() ?? 2000.0;
  }

  Future<List<MealModel>> _mealsForDate(String uid, String date) async {
    final snap = await _db
        .collection('users').doc(uid)
        .collection('meals')
        .where('date', isEqualTo: date)
        .orderBy('created_at')
        .get();
    return snap.docs
        .map((d) => MealModel.fromFirestore(d.id, d.data()))
        .toList();
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);
}
