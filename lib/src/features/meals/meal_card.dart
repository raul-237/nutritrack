import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/l10n/tr.dart';
import '../../core/models/meal_model.dart';
import '../../core/theme.dart';

class MealCard extends StatelessWidget {
  final MealModel meal;
  final VoidCallback? onDelete;

  const MealCard({super.key, required this.meal, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final t           = Tr.of(context);
    final healthColor = AppColors.healthColor(meal.healthScore);
    final mealLabel   = t.mealTypeLabels[meal.mealType] ?? meal.mealType;
    final mealIcon    = _mealIcon(meal.mealType);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.of(context).divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showDetail(context, t),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              // Meal type icon with health-tinted background
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: healthColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(mealIcon, color: healthColor, size: 24),
              ),

              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(mealLabel,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(width: 8),
                      _HealthBadge(score: meal.healthScore),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                      '${meal.items.length} aliment${meal.items.length > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      _MacroChip('P ${meal.totalProteins.toStringAsFixed(0)}g',
                          const Color(0xFF4A90D9)),
                      const SizedBox(width: 5),
                      _MacroChip('G ${meal.totalCarbs.toStringAsFixed(0)}g',
                          AppColors.primary),
                      const SizedBox(width: 5),
                      _MacroChip('L ${meal.totalFats.toStringAsFixed(0)}g',
                          AppColors.orange),
                    ]),
                  ],
                ),
              ),

              // Calories + delete
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    meal.totalCalories.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.of(context).textPrimary,
                    ),
                  ),
                  Text('kcal',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.of(context).textSecondary)),
                  if (onDelete != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _confirmDelete(context, t),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
                        child: Icon(Icons.delete_outline_rounded,
                            color: Colors.grey.shade400, size: 22),
                      ),
                    ),
                ],
              ),
            ]),
          ),
        ),
      ),
    );
  }

  IconData _mealIcon(String type) {
    switch (type) {
      case 'breakfast': return Icons.wb_sunny_outlined;
      case 'lunch':     return Icons.lunch_dining_outlined;
      case 'dinner':    return Icons.nights_stay_outlined;
      default:          return Icons.cookie_outlined;
    }
  }

  void _confirmDelete(BuildContext context, Tr t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.deleteMealQ),
        content: Text(t.irreversible),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t.cancel)),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                minimumSize: const Size(80, 44)),
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, Tr t) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.of(context).surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        builder: (context, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(children: [
                Text(t.mealTypeLabels[meal.mealType] ?? meal.mealType,
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                _HealthBadge(score: meal.healthScore, large: true),
              ]),
              const SizedBox(height: 4),
              Text(
                '${meal.totalCalories.toStringAsFixed(0)} kcal',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15),
              ),
              const Divider(height: 24),
              ...meal.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primary
                              .withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(item.foodName,
                            style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      Text('${item.quantityG.toStringAsFixed(0)}g',
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(width: 10),
                      Text('${item.calories.toStringAsFixed(0)} kcal',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ]),
                  )),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                const Text('Total',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                Text('${meal.totalCalories.toStringAsFixed(0)} kcal',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.primary)),
              ]),
            ],
          ).animate().fade(duration: 300.ms).slideY(begin: 0.05, end: 0),
        ),
      ),
    );
  }
}

class _HealthBadge extends StatelessWidget {
  final String score;
  final bool large;

  const _HealthBadge({required this.score, this.large = false});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(score);
    const labels = {
      'green':  'Équilibré',
      'orange': 'À surveiller',
      'red':    'Déséquilibré',
    };
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 10 : 8, vertical: large ? 5 : 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        labels[score] ?? score,
        style: TextStyle(
          color: color,
          fontSize: large ? 13 : 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MacroChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }
}
