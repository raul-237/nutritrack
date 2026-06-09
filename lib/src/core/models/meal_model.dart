class MealItemModel {
  final int id;
  final int foodId;
  final String foodName;
  final double quantityG;
  final double calories;
  final double proteins;
  final double carbs;
  final double fats;

  const MealItemModel({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.quantityG,
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
  });

  factory MealItemModel.fromJson(Map<String, dynamic> json) => MealItemModel(
        id: json['id'] as int,
        foodId: json['food_id'] as int,
        foodName: json['food_name'] as String? ?? '',
        quantityG: (json['quantity_g'] as num).toDouble(),
        calories: (json['calories'] as num?)?.toDouble() ?? 0,
        proteins: (json['proteins'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fats: (json['fats'] as num?)?.toDouble() ?? 0,
      );
}

class MealModel {
  final int id;
  final int userId;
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
    required this.userId,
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

  factory MealModel.fromJson(Map<String, dynamic> json) => MealModel(
        id: json['id'] as int,
        userId: json['user_id'] as int,
        date: json['date'] as String,
        mealType: json['meal_type'] as String,
        notes: json['notes'] as String? ?? '',
        totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
        totalProteins: (json['total_proteins'] as num?)?.toDouble() ?? 0,
        totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
        totalFats: (json['total_fats'] as num?)?.toDouble() ?? 0,
        healthScore: json['health_score'] as String? ?? 'green',
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => MealItemModel.fromJson(e as Map<String, dynamic>))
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

  factory DaySummary.fromJson(Map<String, dynamic> json) => DaySummary(
        date: json['date'] as String,
        totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
        totalProteins: (json['total_proteins'] as num?)?.toDouble() ?? 0,
        totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
        totalFats: (json['total_fats'] as num?)?.toDouble() ?? 0,
        targetCalories: (json['target_calories'] as num?)?.toDouble() ?? 2000,
        progressPct: (json['progress_pct'] as num?)?.toDouble() ?? 0,
        mealCount: json['meal_count'] as int? ?? 0,
        meals: (json['meals'] as List<dynamic>? ?? [])
            .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
