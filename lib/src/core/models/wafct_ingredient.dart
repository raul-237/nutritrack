import 'dart:convert';

import '../services/nutrition_lookup_service.dart';

class WafctIngredient {
  final String id;
  final String nameFr;
  final String nameEn;
  final String foodGroupFr;
  final double energyKcal;
  final double proteinG;
  final double fatG;
  final double carbG;
  final double fiberG;

  const WafctIngredient({
    required this.id,
    required this.nameFr,
    required this.nameEn,
    required this.foodGroupFr,
    required this.energyKcal,
    required this.proteinG,
    required this.fatG,
    required this.carbG,
    required this.fiberG,
  });

  factory WafctIngredient.fromJson(Map<String, dynamic> j) => WafctIngredient(
        id:          j['id'] as String? ?? '',
        nameFr:      _fix(j['name_fr'] as String? ?? ''),
        nameEn:      _fix(j['name_en'] as String? ?? ''),
        foodGroupFr: _fix(j['food_group_fr'] as String? ?? ''),
        energyKcal:  (j['energy_kcal_per_100g'] as num?)?.toDouble() ?? 0,
        proteinG:    (j['protein_g_per_100g']     as num?)?.toDouble() ?? 0,
        fatG:        (j['fat_g_per_100g']          as num?)?.toDouble() ?? 0,
        carbG:       (j['carb_available_g_per_100g'] as num?)?.toDouble() ?? 0,
        fiberG:      (j['fiber_g_per_100g']        as num?)?.toDouble() ?? 0,
      );

  // Fix UTF-8 mojibake common in WAFCT exports: 'Ã©' → 'é', etc.
  static String _fix(String s) {
    try {
      return utf8.decode(latin1.encode(s));
    } catch (_) {
      return s;
    }
  }

  String get displayName => nameFr.isNotEmpty ? nameFr : nameEn;

  NutritionResult toNutritionResult() => NutritionResult(
        name:            displayName,
        caloriesPer100g: energyKcal,
        proteinsPer100g: proteinG,
        carbsPer100g:    carbG,
        fatsPer100g:     fatG,
        fiberPer100g:    fiberG,
      );
}
