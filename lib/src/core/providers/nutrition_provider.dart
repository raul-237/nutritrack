import 'dart:async';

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
      _searchResults = [
        ...snap.docs.map((d) => FoodModel.fromFirestore(d.id, d.data())),
        ...await _fetchCustomFoods(),
      ];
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
      _searchResults = [
        ...snap.docs
            .where((d) =>
                (d.data()['name'] as String? ?? '').toLowerCase().contains(q))
            .map((d) => FoodModel.fromFirestore(d.id, d.data())),
        ...(await _fetchCustomFoods())
            .where((f) => f.name.toLowerCase().contains(q)),
      ];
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

  /// Fetches the current user's personal custom foods (created when nothing
  /// matched in the shared catalog). Returns an empty list when logged out.
  Future<List<FoodModel>> _fetchCustomFoods() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];
    final snap = await _db
        .collection('users').doc(uid)
        .collection('custom_foods')
        .orderBy('name')
        .get();
    return snap.docs
        .map((d) => FoodModel.fromFirestore(d.id, d.data(), isCustom: true))
        .toList();
  }

  /// Creates a personal food entry for foods missing from the shared catalog.
  /// Stored under the user's own `custom_foods` subcollection so it shows up
  /// in their search results without polluting the global catalog.
  Future<FoodModel?> createCustomFood(FoodModel food) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    try {
      final ref = await _db
          .collection('users').doc(uid)
          .collection('custom_foods')
          .add(food.toFirestoreMap());
      final created = FoodModel.fromFirestore(
          ref.id, food.toFirestoreMap(), isCustom: true);
      _searchResults = [..._searchResults, created];
      notifyListeners();
      return created;
    } catch (e) {
      _searchError = 'Impossible d\'ajouter l\'aliment : $e';
      notifyListeners();
      return null;
    }
  }

  // ── Today's summary (real-time stream) ───────────────────────────────────

  DaySummary? _todaySummary;
  bool        _todayLoading = false;
  String?     _todayError;
  MealModel?  _lastSavedMeal;
  double      _cachedTarget = 2000.0;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _todayStreamSub;

  DaySummary? get todaySummary  => _todaySummary;
  bool        get todayLoading  => _todayLoading;
  String?     get todayError    => _todayError;
  MealModel?  get lastSavedMeal => _lastSavedMeal;

  /// Starts (or restarts) a real-time Firestore listener for today's meals.
  /// Any write to the meals collection (save, delete) triggers an instant
  /// dashboard refresh without needing to call this again.
  Future<void> loadToday([String? dateStr]) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Cancel any previous stream before opening a new one
    await _todayStreamSub?.cancel();
    _todayStreamSub = null;

    _todayLoading = true;
    _todayError   = null;
    notifyListeners();

    // Refresh the calorie target (may have changed in profile)
    try {
      _cachedTarget = await _dailyTarget(uid);
    } catch (_) {
      // keep last cached value
    }

    final date = dateStr ?? _today();

    _todayStreamSub = _db
        .collection('users')
        .doc(uid)
        .collection('meals')
        .where('date', isEqualTo: date)
        .orderBy('created_at')
        .snapshots()
        .listen(
          (snap) {
            final meals = snap.docs
                .map((d) => MealModel.fromFirestore(d.id, d.data()))
                .toList();
            _todaySummary = DaySummary.fromMeals(
                date: date, meals: meals, target: _cachedTarget);
            _todayLoading = false;
            _todayError   = null;
            notifyListeners();
          },
          onError: (e) {
            _todayError   = 'Impossible de charger le journal : $e';
            _todayLoading = false;
            notifyListeners();
          },
        );
  }

  // ── Save meal ─────────────────────────────────────────────────────────────

  Future<MealModel?> saveMeal({
    required String mealType,
    required String date,
    required List<Map<String, dynamic>> items,
    String notes = '',
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    try {
      final totals      = NutritionService.calculateMealTotals(items);
      final healthScore = NutritionService.computeHealthScore(
        calories:    totals['calories']!,
        dailyTarget: _cachedTarget,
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

      // The real-time stream picks up the new doc automatically.
      // We only set _lastSavedMeal here so MealSummaryPage can read it.
      _lastSavedMeal = MealModel.fromFirestore(ref.id, mealData);
      notifyListeners();
      return _lastSavedMeal;
    } catch (e) {
      _todayError = 'Erreur lors de l\'enregistrement : $e';
      notifyListeners();
      return null;
    }
  }

  // ── Delete meal ───────────────────────────────────────────────────────────

  Future<bool> deleteMeal(String mealId, String date) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      await _db
          .collection('users').doc(uid)
          .collection('meals').doc(mealId)
          .delete();
      return true;
    } catch (e) {
      _todayError = 'Impossible de supprimer le repas : $e';
      notifyListeners();
      return false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<double> _dailyTarget(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return (doc.data()?['daily_calories'] as num?)?.toDouble() ?? 2000.0;
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void dispose() {
    _todayStreamSub?.cancel();
    super.dispose();
  }
}
