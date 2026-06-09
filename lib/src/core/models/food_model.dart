class FoodModel {
  final int id;
  final String name;
  final String category;
  final double caloriesPer100g;
  final double proteinsPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final bool isLocal;
  final String description;

  const FoodModel({
    required this.id,
    required this.name,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinsPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    required this.fiberPer100g,
    required this.isLocal,
    required this.description,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) => FoodModel(
        id: json['id'] as int,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Autre',
        caloriesPer100g: (json['calories_per_100g'] as num).toDouble(),
        proteinsPer100g: (json['proteins_per_100g'] as num?)?.toDouble() ?? 0,
        carbsPer100g: (json['carbs_per_100g'] as num?)?.toDouble() ?? 0,
        fatsPer100g: (json['fats_per_100g'] as num?)?.toDouble() ?? 0,
        fiberPer100g: (json['fiber_per_100g'] as num?)?.toDouble() ?? 0,
        isLocal: json['is_local'] as bool? ?? false,
        description: json['description'] as String? ?? '',
      );

  // Compute nutrients for a given quantity
  double caloriesForQty(double grams) => caloriesPer100g * grams / 100;
  double proteinsForQty(double grams) => proteinsPer100g * grams / 100;
  double carbsForQty(double grams) => carbsPer100g * grams / 100;
  double fatsForQty(double grams) => fatsPer100g * grams / 100;
}
