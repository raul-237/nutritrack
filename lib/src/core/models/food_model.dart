class FoodModel {
  final String id;
  final String name;
  final String category;
  final double caloriesPer100g;
  final double proteinsPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final bool isLocal;
  final String description;
  /// Realistic portion size for this food in grams (used as dialog default).
  final double typicalServingG;
  /// True when this food was created by the user instead of coming from the seeded catalog.
  final bool isCustom;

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
    this.typicalServingG = 100,
    this.isCustom = false,
  });

  factory FoodModel.fromFirestore(String id, Map<String, dynamic> data,
          {bool isCustom = false}) =>
      FoodModel(
        id:               id,
        name:             data['name']              as String? ?? '',
        category:         data['category']          as String? ?? 'Autre',
        caloriesPer100g:  (data['calories_per_100g']  as num).toDouble(),
        proteinsPer100g:  (data['proteins_per_100g']  as num?)?.toDouble() ?? 0,
        carbsPer100g:     (data['carbs_per_100g']      as num?)?.toDouble() ?? 0,
        fatsPer100g:      (data['fats_per_100g']       as num?)?.toDouble() ?? 0,
        fiberPer100g:     (data['fiber_per_100g']      as num?)?.toDouble() ?? 0,
        isLocal:          data['is_local']             as bool? ?? false,
        description:      data['description']          as String? ?? '',
        typicalServingG:  (data['typical_serving_g']   as num?)?.toDouble() ?? 100,
        isCustom:         isCustom,
      );

  Map<String, dynamic> toFirestoreMap() => {
    'name':               name,
    'category':           category,
    'calories_per_100g':  caloriesPer100g,
    'proteins_per_100g':  proteinsPer100g,
    'carbs_per_100g':     carbsPer100g,
    'fats_per_100g':      fatsPer100g,
    'fiber_per_100g':     fiberPer100g,
    'is_local':           isLocal,
    'description':        description,
    'typical_serving_g':  typicalServingG,
  };

  double caloriesForQty(double grams) => caloriesPer100g * grams / 100;
  double proteinsForQty(double grams) => proteinsPer100g * grams / 100;
  double carbsForQty(double grams)    => carbsPer100g    * grams / 100;
  double fatsForQty(double grams)     => fatsPer100g     * grams / 100;
}
