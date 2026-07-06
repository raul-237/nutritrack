import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/food_model.dart';

/// One nutritional result returned by the Open Food Facts search.
class NutritionResult {
  final String name;
  final double caloriesPer100g;
  final double proteinsPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;

  const NutritionResult({
    required this.name,
    required this.caloriesPer100g,
    required this.proteinsPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    required this.fiberPer100g,
  });

  /// Convert to a FoodModel ready to be stored as a custom food.
  FoodModel toFoodModel() => FoodModel(
    id: '',
    name: name,
    category: 'Autre',
    caloriesPer100g: caloriesPer100g,
    proteinsPer100g: proteinsPer100g,
    carbsPer100g:    carbsPer100g,
    fatsPer100g:     fatsPer100g,
    fiberPer100g:    fiberPer100g,
    isLocal: false,
    description: 'Source : Open Food Facts',
    typicalServingG: 100,
  );
}

/// Looks up nutritional values per 100 g using the Open Food Facts public API.
/// No API key required. Returns an empty list on network errors or timeout.
class NutritionLookupService {
  static const _url =
      'https://world.openfoodfacts.org/cgi/search.pl';

  static Future<List<NutritionResult>> search(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final uri = Uri.parse(_url).replace(queryParameters: {
        'search_terms': query.trim(),
        'action':       'process',
        'json':         '1',
        'page_size':    '8',
        'fields':       'product_name,nutriments',
      });

      final response = await http
          .get(uri, headers: {'User-Agent': 'NutriTrack/1.0'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return [];

      final body    = jsonDecode(response.body) as Map<String, dynamic>;
      final products = (body['products'] as List?) ?? [];

      final results = <NutritionResult>[];
      for (final raw in products) {
        final p = raw as Map<String, dynamic>;

        // Skip products without a usable name
        final name = (p['product_name'] as String? ?? '').trim();
        if (name.isEmpty) continue;

        final n = (p['nutriments'] as Map<String, dynamic>?) ?? {};

        // Skip entries that have no calorie data (unreliable)
        final cal = (n['energy-kcal_100g'] as num?)?.toDouble() ?? 0;
        if (cal <= 0) continue;

        results.add(NutritionResult(
          name:             name,
          caloriesPer100g:  cal,
          proteinsPer100g:  (n['proteins_100g']      as num?)?.toDouble() ?? 0,
          carbsPer100g:     (n['carbohydrates_100g'] as num?)?.toDouble() ?? 0,
          fatsPer100g:      (n['fat_100g']            as num?)?.toDouble() ?? 0,
          fiberPer100g:     (n['fiber_100g']          as num?)?.toDouble() ?? 0,
        ));

        if (results.length >= 6) break; // cap at 6 useful results
      }
      return results;
    } catch (_) {
      // Network error, timeout, JSON parse error → silent fallback
      return [];
    }
  }
}
