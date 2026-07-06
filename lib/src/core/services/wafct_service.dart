import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/wafct_ingredient.dart';

class WafctService {
  static final WafctService instance = WafctService._();
  WafctService._();

  List<WafctIngredient> _data = [];
  bool _loaded = false;

  Future<void> loadIfNeeded() async {
    if (_loaded) return;
    final raw = await rootBundle
        .loadString('assets/data/wafct_2019_ingredients.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _data = list
        .map((e) => WafctIngredient.fromJson(e as Map<String, dynamic>))
        .toList();
    _loaded = true;
  }

  List<WafctIngredient> search(String query, {int limit = 12}) {
    if (query.trim().isEmpty) return [];
    final q = _normalize(query.toLowerCase());
    return _data
        .where((w) =>
            _normalize(w.displayName.toLowerCase()).contains(q) ||
            _normalize(w.nameEn.toLowerCase()).contains(q))
        .take(limit)
        .toList();
  }

  static String _normalize(String s) => s
      .replaceAll(RegExp('[àáâãäå]'), 'a')
      .replaceAll(RegExp('[èéêë]'), 'e')
      .replaceAll(RegExp('[ìíîï]'), 'i')
      .replaceAll(RegExp('[òóôõö]'), 'o')
      .replaceAll(RegExp('[ùúûü]'), 'u')
      .replaceAll(RegExp('[ç]'), 'c')
      .replaceAll(RegExp('[ñ]'), 'n');
}
