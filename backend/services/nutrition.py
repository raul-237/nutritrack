"""
Nutritional calculations: BMR (Mifflin-St Jeor), TDEE, macro targets,
meal health-impact scoring.
"""

ACTIVITY_MULTIPLIERS = {
    'sedentary': 1.2,
    'light': 1.375,
    'moderate': 1.55,
    'active': 1.725,
    'very_active': 1.9,
}

# Calorie adjustments relative to TDEE
GOAL_ADJUSTMENTS = {
    'weight_loss': -500,
    'maintenance': 0,
    'muscle_gain': 300,
    'rebalancing': 0,
}

# Macro % of total calories per goal
MACRO_RATIOS = {
    'weight_loss':   {'protein': 0.30, 'carbs': 0.40, 'fat': 0.30},
    'maintenance':   {'protein': 0.25, 'carbs': 0.50, 'fat': 0.25},
    'muscle_gain':   {'protein': 0.30, 'carbs': 0.45, 'fat': 0.25},
    'rebalancing':   {'protein': 0.25, 'carbs': 0.50, 'fat': 0.25},
}


def calculate_bmr(sex: str, weight_kg: float, height_cm: float, age: int) -> float:
    """Mifflin-St Jeor formula."""
    if sex == 'male':
        return 10 * weight_kg + 6.25 * height_cm - 5 * age + 5
    return 10 * weight_kg + 6.25 * height_cm - 5 * age - 161


def calculate_tdee(sex: str, weight_kg: float, height_cm: float, age: int,
                   activity_level: str) -> float:
    bmr = calculate_bmr(sex, weight_kg, height_cm, age)
    multiplier = ACTIVITY_MULTIPLIERS.get(activity_level, 1.2)
    return round(bmr * multiplier, 1)


def calculate_daily_targets(sex: str, weight_kg: float, height_cm: float,
                             age: int, activity_level: str, goal: str) -> dict:
    tdee = calculate_tdee(sex, weight_kg, height_cm, age, activity_level)
    adj = GOAL_ADJUSTMENTS.get(goal, 0)
    daily_calories = max(1200, tdee + adj)

    ratios = MACRO_RATIOS.get(goal, MACRO_RATIOS['maintenance'])
    # 1g protein = 4 kcal, 1g carb = 4 kcal, 1g fat = 9 kcal
    protein_g = round((daily_calories * ratios['protein']) / 4, 1)
    carbs_g = round((daily_calories * ratios['carbs']) / 4, 1)
    fat_g = round((daily_calories * ratios['fat']) / 9, 1)

    return {
        'daily_calories': round(daily_calories, 1),
        'protein_target': protein_g,
        'carbs_target': carbs_g,
        'fat_target': fat_g,
        'bmr': round(calculate_bmr(sex, weight_kg, height_cm, age), 1),
        'tdee': round(tdee, 1),
    }


def calculate_meal_totals(items: list) -> dict:
    """items: list of {'calories_per_100g', 'proteins_per_100g', 'carbs_per_100g',
                        'fats_per_100g', 'quantity_g'}"""
    totals = {'calories': 0.0, 'proteins': 0.0, 'carbs': 0.0, 'fats': 0.0}
    for item in items:
        qty = item['quantity_g'] / 100
        totals['calories'] += item['calories_per_100g'] * qty
        totals['proteins'] += item['proteins_per_100g'] * qty
        totals['carbs'] += item['carbs_per_100g'] * qty
        totals['fats'] += item['fats_per_100g'] * qty
    return {k: round(v, 1) for k, v in totals.items()}


def compute_health_score(meal_calories: float, daily_target: float,
                          proteins: float, carbs: float, fats: float) -> str:
    """
    Returns 'green', 'orange', or 'red' based on:
    - Caloric proportion of daily target
    - Macro balance within the meal
    """
    if daily_target <= 0:
        return 'green'

    ratio = meal_calories / daily_target

    # Check macro balance (% of meal calories)
    total_macro_cal = proteins * 4 + carbs * 4 + fats * 9
    macro_issues = 0
    if total_macro_cal > 0:
        p_pct = (proteins * 4) / total_macro_cal
        c_pct = (carbs * 4) / total_macro_cal
        f_pct = (fats * 9) / total_macro_cal
        if not (0.15 <= p_pct <= 0.40):
            macro_issues += 1
        if not (0.35 <= c_pct <= 0.70):
            macro_issues += 1
        if not (0.15 <= f_pct <= 0.45):
            macro_issues += 1

    if ratio > 0.50 or macro_issues >= 2:
        return 'red'
    if ratio > 0.35 or macro_issues == 1:
        return 'orange'
    return 'green'
