import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/inbox_notif.dart';

class InboxProvider extends ChangeNotifier {
  static const _kKey    = 'inbox_notifications';
  static const _maxSize = 60;

  final List<InAppNotif> _notifs = [];

  List<InAppNotif> get all         => List.unmodifiable(_notifs);
  int              get unreadCount => _notifs.where((n) => !n.isRead).length;

  // ── Load from SharedPreferences ──────────────────────────────────────────

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_kKey);
    if (raw != null) {
      try {
        _notifs
          ..clear()
          ..addAll(InAppNotif.decodeList(raw));
        _notifs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        _notifs.clear();
      }
    }
    notifyListeners();
  }

  // ── Add ──────────────────────────────────────────────────────────────────

  Future<void> add(InAppNotif notif) async {
    // Avoid exact duplicate within last 10 minutes
    final cutoff = DateTime.now().subtract(const Duration(minutes: 10));
    final isDup = _notifs.any(
      (n) => n.title == notif.title && n.createdAt.isAfter(cutoff),
    );
    if (isDup) return;

    _notifs.insert(0, notif);
    if (_notifs.length > _maxSize) _notifs.removeLast();
    notifyListeners();
    await _persist();
  }

  // ── Mark read ─────────────────────────────────────────────────────────────

  Future<void> markAllRead() async {
    for (final n in _notifs) {
      n.isRead = true;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> markRead(String id) async {
    final idx = _notifs.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifs[idx].isRead = true;
    notifyListeners();
    await _persist();
  }

  // ── Clear ─────────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    _notifs.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kKey);
  }

  // ── Convenience adders ────────────────────────────────────────────────────

  Future<void> addMealSaved(String mealType, double calories) async {
    final label = _mealTypeLabel(mealType);
    await add(InAppNotif(
      id:        '${DateTime.now().millisecondsSinceEpoch}',
      title:     'Repas enregistré ✅',
      body:      '$label enregistré — ${calories.toStringAsFixed(0)} kcal ajoutées à votre journal.',
      createdAt: DateTime.now(),
      type:      NotifType.meal,
      route:     '/journal',
    ));
  }

  Future<void> addHealthRisk(String diseaseName, String reason) async {
    await add(InAppNotif(
      id:        'risk_${DateTime.now().millisecondsSinceEpoch}',
      title:     'Alerte santé ⚠️',
      body:      '$diseaseName — $reason',
      createdAt: DateTime.now(),
      type:      NotifType.health,
      route:     '/dashboard',
    ));
  }

  Future<void> addTip(String tip) async {
    await add(InAppNotif(
      id:        'tip_${DateTime.now().millisecondsSinceEpoch}',
      title:     'Conseil nutritionnel 🌿',
      body:      tip,
      createdAt: DateTime.now(),
      type:      NotifType.tip,
      route:     '/plan',
    ));
  }

  // ── Private ───────────────────────────────────────────────────────────────

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kKey, InAppNotif.encodeList(_notifs));
  }

  static String _mealTypeLabel(String type) => switch (type) {
    'breakfast' => 'Petit-déjeuner',
    'lunch'     => 'Déjeuner',
    'dinner'    => 'Dîner',
    _           => 'Collation',
  };
}
