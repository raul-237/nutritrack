class MealItemModel {
  final String foodId;
  final String foodName;
  final double quantityG;
  final double calories;
  final double proteins;
  final double carbs;
  final double fats;

  const MealItemModel({
    required this.foodId,
    required this.foodName,
    required this.quantityG,
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
  });

  factory MealItemModel.fromMap(Map<String, dynamic> m) {
    final qty = (m['quantity_g'] as num).toDouble();
    return MealItemModel(
      foodId:    m['food_id']   as String? ?? '',
      foodName:  m['food_name'] as String? ?? '',
      quantityG: qty,
      calories:  _calc(m['calories_per_100g'],  qty),
      proteins:  _calc(m['proteins_per_100g'],  qty),
      carbs:     _calc(m['carbs_per_100g'],     qty),
      fats:      _calc(m['fats_per_100g'],      qty),
    );
  }

  static double _calc(dynamic per100, double qty) =>
      ((per100 as num?)?.toDouble() ?? 0) * qty / 100;
}

class MealModel {
  final String id; // Firestore document ID
  final String date;
  final String mealType;
  final String notes;
  final double totalCalories;
  final double totalProteins;
  final double totalCarbs;
  final double totalFats;
  final String healthScore; // green | orange | red
  final List<MealItemModel> items;

  const MealModel({
    required this.id,
    required this.date,
    required this.mealType,
    required this.notes,
    required this.totalCalories,
    required this.totalProteins,
    required this.totalCarbs,
    required this.totalFats,
    required this.healthScore,
    required this.items,
  });

  factory MealModel.fromFirestore(String id, Map<String, dynamic> data) =>
      MealModel(
        id:             id,
        date:           data['date']            as String? ?? '',
        mealType:       data['meal_type']        as String? ?? '',
        notes:          data['notes']            as String? ?? '',
        totalCalories:  (data['total_calories']  as num?)?.toDouble() ?? 0,
        totalProteins:  (data['total_proteins']  as num?)?.toDouble() ?? 0,
        totalCarbs:     (data['total_carbs']     as num?)?.toDouble() ?? 0,
        totalFats:      (data['total_fats']      as num?)?.toDouble() ?? 0,
        healthScore:    data['health_score']     as String? ?? 'green',
        items: (data['items'] as List<dynamic>? ?? [])
            .map((e) => MealItemModel.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

class DaySummary {
  final String date;
  final double totalCalories;
  final double totalProteins;
  final double totalCarbs;
  final double totalFats;
  final double targetCalories;
  final double progressPct;
  final int mealCount;
  final List<MealModel> meals;

  const DaySummary({
    required this.date,
    required this.totalCalories,
    required this.totalProteins,
    required this.totalCarbs,
    required this.totalFats,
    required this.targetCalories,
    required this.progressPct,
    required this.mealCount,
    this.meals = const [],
  });

  factory DaySummary.fromMeals({
    required String date,
    required List<MealModel> meals,
    required double target,
  }) {
    final cal  = meals.fold(0.0, (s, m) => s + m.totalCalories);
    final prot = meals.fold(0.0, (s, m) => s + m.totalProteins);
    final carb = meals.fold(0.0, (s, m) => s + m.totalCarbs);
    final fat  = meals.fold(0.0, (s, m) => s + m.totalFats);
    return DaySummary(
      date:           date,
      totalCalories:  cal,
      totalProteins:  prot,
      totalCarbs:     carb,
      totalFats:      fat,
      targetCalories: target,
      progressPct:    target > 0 ? (cal / target * 100).clamp(0, 100) : 0,
      mealCount:      meals.length,
      meals:          meals,
    );
  }
}
