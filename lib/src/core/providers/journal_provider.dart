import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/meal_model.dart';

class JournalProvider extends ChangeNotifier {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<DaySummary> _weeklyData  = [];
  List<DaySummary> _historyData = [];
  bool   _loading = false;
  String? _error;

  List<DaySummary> get weeklyData  => _weeklyData;
  List<DaySummary> get historyData => _historyData;
  bool             get loading     => _loading;
  String?          get error       => _error;

  // ── Weekly (last 7 days) ──────────────────────────────────────────────────

  Future<void> loadWeekly() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      final today    = DateTime.now();
      final startDay = today.subtract(const Duration(days: 6));
      final target   = await _dailyTarget(uid);

      final mealsSnap = await _db
          .collection('users').doc(uid)
          .collection('meals')
          .where('date', isGreaterThanOrEqualTo: _fmt(startDay))
          .where('date', isLessThanOrEqualTo:    _fmt(today))
          .get();

      final byDate = _groupByDate(mealsSnap.docs);

      _weeklyData = List.generate(7, (i) {
        final day = startDay.add(Duration(days: i));
        final ds  = _fmt(day);
        return DaySummary.fromMeals(
            date: ds, meals: byDate[ds] ?? [], target: target);
      });
    } catch (e) {
      _error = 'Impossible de charger les données hebdomadaires : $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── History (last N days, max 90) ─────────────────────────────────────────

  Future<void> loadHistory({int days = 30}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final capped = days.clamp(1, 90);
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      final today    = DateTime.now();
      final startDay = today.subtract(Duration(days: capped - 1));
      final target   = await _dailyTarget(uid);

      final mealsSnap = await _db
          .collection('users').doc(uid)
          .collection('meals')
          .where('date', isGreaterThanOrEqualTo: _fmt(startDay))
          .where('date', isLessThanOrEqualTo:    _fmt(today))
          .get();

      final byDate = _groupByDate(mealsSnap.docs);

      _historyData = byDate.entries
          .map((e) => DaySummary.fromMeals(
              date: e.key, meals: e.value, target: target))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      _error = 'Impossible de charger l\'historique : $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<double> _dailyTarget(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return (doc.data()?['daily_calories'] as num?)?.toDouble() ?? 2000.0;
  }

  Map<String, List<MealModel>> _groupByDate(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final map = <String, List<MealModel>>{};
    for (final d in docs) {
      final meal = MealModel.fromFirestore(d.id, d.data());
      map.putIfAbsent(meal.date, () => []).add(meal);
    }
    return map;
  }

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 10);
}
