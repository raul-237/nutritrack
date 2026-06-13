class NutritionService {
  // ── Daily targets (Harris-Benedict + TDEE) ────────────────────────────────

  static Map<String, double> calculateDailyTargets({
    required String sex,
    required double weight,
    required double height,
    required int age,
    required String activityLevel,
    required String goal,
  }) {
    final bmr = sex == 'male'
        ? 88.362 + 13.397 * weight + 4.799 * height - 5.677 * age
        : 447.593 + 9.247 * weight + 3.098 * height - 4.330 * age;

    const multipliers = {
      'sedentary':  1.2,
      'light':      1.375,
      'moderate':   1.55,
      'active':     1.725,
      'very_active': 1.9,
    };
    final tdee = bmr * (multipliers[activityLevel] ?? 1.55);

    const goalAdj = {
      'weight_loss':  -500.0,
      'maintenance':     0.0,
      'muscle_gain':   300.0,
      'rebalancing':  -200.0,
    };
    final dailyCalories = tdee + (goalAdj[goal] ?? 0);

    final proteinTarget = weight * 1.6;
    final fatTarget     = dailyCalories * 0.25 / 9;
    final carbsTarget   = (dailyCalories - proteinTarget * 4 - fatTarget * 9) / 4;

    return {
      'daily_calories': dailyCalories.roundToDouble(),
      'protein_target': proteinTarget.roundToDouble(),
      'fat_target':     fatTarget.roundToDouble(),
      'carbs_target':   carbsTarget.roundToDouble(),
    };
  }

  // ── Meal totals ───────────────────────────────────────────────────────────

  static Map<String, double> calculateMealTotals(
      List<Map<String, dynamic>> items) {
    double cal = 0, prot = 0, carb = 0, fat = 0;
    for (final item in items) {
      final qty = (item['quantity_g'] as num).toDouble();
      cal  += (item['calories_per_100g']  as num).toDouble() * qty / 100;
      prot += (item['proteins_per_100g']  as num).toDouble() * qty / 100;
      carb += (item['carbs_per_100g']     as num).toDouble() * qty / 100;
      fat  += (item['fats_per_100g']      as num).toDouble() * qty / 100;
    }
    return {
      'calories': _r(cal),
      'proteins': _r(prot),
      'carbs':    _r(carb),
      'fats':     _r(fat),
    };
  }

  // ── Health score ──────────────────────────────────────────────────────────

  static String computeHealthScore({
    required double calories,
    required double dailyTarget,
    required double proteins,
    required double carbs,
    required double fats,
  }) {
    if (dailyTarget <= 0) return 'green';
    final ratio = calories / dailyTarget;
    if (ratio > 1.3 || proteins < 10) return 'red';
    if (ratio > 1.1 || fats > carbs)  return 'orange';
    return 'green';
  }

  static double _r(double v) => double.parse(v.toStringAsFixed(1));
}
