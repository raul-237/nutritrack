import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/constants.dart';
import '../../core/l10n/tr.dart';
import '../../core/theme.dart';
import '../../core/models/meal_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/utils/food_emoji.dart';

class MealSummaryPage extends StatefulWidget {
  final String? mealId;
  const MealSummaryPage({super.key, this.mealId});

  @override
  State<MealSummaryPage> createState() => _MealSummaryPageState();
}

class _MealSummaryPageState extends State<MealSummaryPage> {
  MealModel? _meal;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _meal ??= context.read<NutritionProvider>().lastSavedMeal;
  }

  String _healthLabel(String score) {
    switch (score) {
      case 'red':    return 'Déséquilibré';
      case 'orange': return 'À surveiller';
      default:       return 'Équilibré !';
    }
  }

  String _healthEmoji(String score) {
    switch (score) {
      case 'red':    return '⚠️';
      case 'orange': return '👀';
      default:       return '✅';
    }
  }

  String _healthAdvice(String score, String? goal, double remaining) {
    final rem = remaining.toStringAsFixed(0);
    switch (score) {
      case 'red':
        return 'Ce repas est nutritionnellement déséquilibré. Pensez à '
            'intégrer plus de légumes et à réduire les graisses saturées.';
      case 'orange':
        if (remaining > 0) {
          return "Ce repas est acceptable. Il vous reste $rem kcal "
              "pour la journée — privilégiez légumes et protéines.";
        }
        return "Ce repas dépasse votre budget journalier de "
            "${(-remaining).toStringAsFixed(0)} kcal. "
            "Optez pour des aliments plus légers au prochain repas.";
      default:
        if (goal == 'weight_loss') {
          return remaining > 0
              ? "Excellent équilibre ! Il vous reste $rem kcal — "
                  "maintenez vos efforts de perte de poids."
              : "Bon repas ! Vous avez atteint votre objectif journalier.";
        }
        if (goal == 'muscle_gain') {
          return remaining > 0
              ? "Bon repas ! Pensez à consommer encore $rem kcal "
                  "pour soutenir votre prise de masse."
              : "Objectif calorique atteint — bravo ! "
                  "Assurez-vous d'avoir vos apports en protéines.";
        }
        return remaining > 0
            ? "Excellent ! Ce repas est bien équilibré. "
                "Il vous reste $rem kcal pour la journée."
            : "Excellent ! Ce repas s'inscrit parfaitement dans "
                "votre objectif journalier.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal        = _meal;
    final user        = context.watch<AuthProvider>().user;
    final nutrition   = context.watch<NutritionProvider>();
    final daySummary  = nutrition.todaySummary;
    final dailyTarget = user?.dailyCalories ?? 2000.0;

    final t = Tr.of(context);

    if (meal == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.pageMealSummary)),
        body: Center(child: Text(t.mealNotFound)),
      );
    }

    final healthColor = AppColors.healthColor(meal.healthScore);
    final pct = dailyTarget > 0
        ? (meal.totalCalories / dailyTarget * 100).clamp(0.0, 999.0)
        : 0.0;

    // Day progress values
    final dayTotal     = daySummary?.totalCalories ?? meal.totalCalories;
    final dayPct       = dailyTarget > 0
        ? (dayTotal / dailyTarget).clamp(0.0, 1.0)
        : 0.0;
    final remaining    = dailyTarget - dayTotal;
    final mealCount    = daySummary?.mealCount ?? 1;

    Color dayBarColor() {
      if (dayPct >= 1.05) return AppColors.red;
      if (dayPct >= 0.85) return AppColors.orange;
      return AppColors.primary;
    }

    String dayStatusMsg() {
      if (remaining <= 0) {
        final over = (-remaining).toStringAsFixed(0);
        if (user?.goal == 'weight_loss') {
          return 'Dépassement de $over kcal · Allégez le dîner';
        }
        if (user?.goal == 'muscle_gain') {
          return 'Objectif atteint (+$over kcal) · Excellent pour la masse';
        }
        return 'Objectif journalier dépassé de $over kcal';
      }
      final rem = remaining.toStringAsFixed(0);
      if (user?.goal == 'weight_loss') return 'Il vous reste $rem kcal · Continuez !';
      if (user?.goal == 'muscle_gain') return 'Encore $rem kcal pour atteindre votre objectif';
      return 'Il vous reste $rem kcal pour aujourd\'hui';
    }

    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: CustomScrollView(
        slivers: [
          // ── Health score banner ───────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: healthColor,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: Icon(Icons.close_rounded),
              onPressed: () => context.go(kRouteDashboard),
            ),
            title: Text(t.pageMealSummary),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      healthColor.withValues(alpha: 0.85),
                      healthColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        _healthEmoji(meal.healthScore),
                        style: TextStyle(fontSize: 48),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.3, 0.3),
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          ),
                      const SizedBox(height: 8),
                      Text(
                        _healthLabel(meal.healthScore),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                          .animate(delay: 200.ms)
                          .fade(duration: 400.ms)
                          .slideY(begin: 0.3, end: 0),
                      const SizedBox(height: 6),
                      Text(
                        '${meal.totalCalories.toStringAsFixed(0)} kcal'
                        '  ·  ${pct.toStringAsFixed(0)}% de votre objectif',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate(delay: 300.ms)
                          .fade(duration: 400.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Advice card ─────────────────────────────────────────────
                _SummaryCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          color: healthColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.lightbulb_outline_rounded,
                            color: healthColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _healthAdvice(
                              meal.healthScore, user?.goal, remaining),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate(delay: 100.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.08, end: 0),

                const SizedBox(height: 12),

                // ── Daily progress card ──────────────────────────────────────
                _SummaryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.today_outlined,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Bilan de la journée · $mealCount repas',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ]),
                      const SizedBox(height: 14),
                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: dayPct,
                          minHeight: 10,
                          backgroundColor:
                              AppColors.of(context).divider,
                          valueColor:
                              AlwaysStoppedAnimation(dayBarColor()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${dayTotal.toStringAsFixed(0)} kcal consommés',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: dayBarColor(),
                            ),
                          ),
                          Text(
                            'Objectif : ${dailyTarget.toStringAsFixed(0)} kcal',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.of(context).textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dayStatusMsg(),
                        style: TextStyle(
                          fontSize: 12,
                          color: dayBarColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Mini macro row
                      _DayMacroRow(
                        proteins: daySummary?.totalProteins ?? meal.totalProteins,
                        carbs:    daySummary?.totalCarbs    ?? meal.totalCarbs,
                        fats:     daySummary?.totalFats     ?? meal.totalFats,
                        protTarget: user?.proteinTarget,
                        carbTarget: user?.carbsTarget,
                        fatTarget:  user?.fatTarget,
                      ),
                    ],
                  ),
                )
                    .animate(delay: 160.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.08, end: 0),

                const SizedBox(height: 12),

                // ── Macro pie ────────────────────────────────────────────────
                _SummaryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.pie_chart_outline_rounded,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text('${t.proteins} / ${t.carbs} / ${t.fats}',
                            style: Theme.of(context).textTheme.titleMedium),
                      ]),
                      const SizedBox(height: 16),
                      Row(children: [
                        SizedBox(
                          width: 130,
                          height: 130,
                          child: _MacroPieChart(
                            proteins: meal.totalProteins,
                            carbs: meal.totalCarbs,
                            fats: meal.totalFats,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _MacroLegend(t.proteins,
                                  meal.totalProteins, const Color(0xFF4A90D9)),
                              const SizedBox(height: 12),
                              _MacroLegend(t.carbs,
                                  meal.totalCarbs, AppColors.primary),
                              const SizedBox(height: 12),
                              _MacroLegend(t.fats,
                                  meal.totalFats, AppColors.orange),
                            ],
                          ),
                        ),
                      ]),
                    ],
                  ),
                )
                    .animate(delay: 220.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.08, end: 0),

                const SizedBox(height: 12),

                // ── Food items ───────────────────────────────────────────────
                _SummaryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.restaurant_outlined,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(t.foodsConsumed,
                            style: Theme.of(context).textTheme.titleMedium),
                      ]),
                      const SizedBox(height: 12),
                      ...meal.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(children: [
                              Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    foodEmoji(item.foodName),
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.foodName,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                      '${item.quantityG.toStringAsFixed(0)}g  ·  '
                                      'P:${item.proteins.toStringAsFixed(1)}g  '
                                      'G:${item.carbs.toStringAsFixed(1)}g  '
                                      'L:${item.fats.toStringAsFixed(1)}g',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.of(context).textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${item.calories.toStringAsFixed(0)} kcal',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary),
                              ),
                            ]),
                          )),
                      const Divider(height: 20),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('TOTAL',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                            Text(
                              '${meal.totalCalories.toStringAsFixed(0)} kcal',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.primary),
                            ),
                          ]),
                    ],
                  ),
                )
                    .animate(delay: 300.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.08, end: 0),

                const SizedBox(height: 20),

                // ── Action buttons ───────────────────────────────────────────
                GestureDetector(
                  onTap: () => context.go(kRouteDashboard),
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.home_rounded, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(t.backToDashboard,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            )),
                      ],
                    ),
                  ),
                )
                    .animate(delay: 400.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  onPressed: () => context.push(kRouteAddMeal),
                  icon: Icon(Icons.add_rounded),
                  label: Text(t.addAnotherMeal),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54)),
                )
                    .animate(delay: 460.ms)
                    .fade(duration: 400.ms),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).divider.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'NutriTrack est un outil d\'aide au suivi. '
                    'Consultez un professionnel de santé avant tout régime.',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.of(context).textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ).animate(delay: 500.ms).fade(),

                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Day macro mini-row ────────────────────────────────────────────────────────

class _DayMacroRow extends StatelessWidget {
  final double proteins, carbs, fats;
  final double? protTarget, carbTarget, fatTarget;

  const _DayMacroRow({
    required this.proteins,
    required this.carbs,
    required this.fats,
    this.protTarget,
    this.carbTarget,
    this.fatTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _Mini('Prot.', proteins, protTarget, const Color(0xFF4A90D9)),
      const SizedBox(width: 8),
      _Mini('Gluc.', carbs, carbTarget, AppColors.primary),
      const SizedBox(width: 8),
      _Mini('Lip.', fats, fatTarget, AppColors.orange),
    ]);
  }
}

class _Mini extends StatelessWidget {
  final String label;
  final double value;
  final double? target;
  final Color color;

  const _Mini(this.label, this.value, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    final t = target ?? 0;
    final pct = (t > 0 ? value / t : 0.0).clamp(0.0, 1.0);
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: AppColors.of(context).textSecondary,
                  fontWeight: FontWeight.w500)),
          Text('${value.toStringAsFixed(0)}g',
              style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: t > 0 ? pct : null,
            minHeight: 5,
            backgroundColor: AppColors.of(context).divider,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ]),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final Widget child;
  const _SummaryCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }
}

class _MacroPieChart extends StatelessWidget {
  final double proteins, carbs, fats;
  const _MacroPieChart(
      {required this.proteins, required this.carbs, required this.fats});

  @override
  Widget build(BuildContext context) {
    final total = proteins * 4 + carbs * 4 + fats * 9;
    if (total <= 0) return const Center(child: Text('—'));
    return PieChart(PieChartData(
      sectionsSpace: 3,
      centerSpaceRadius: 32,
      sections: [
        PieChartSectionData(
            value: proteins * 4,
            color: const Color(0xFF4A90D9),
            radius: 28,
            showTitle: false),
        PieChartSectionData(
            value: carbs * 4,
            color: AppColors.primary,
            radius: 28,
            showTitle: false),
        PieChartSectionData(
            value: fats * 9,
            color: AppColors.orange,
            radius: 28,
            showTitle: false),
      ],
    ));
  }
}

class _MacroLegend extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _MacroLegend(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(label, style: TextStyle(fontSize: 13)),
      const Spacer(),
      Text('${value.toStringAsFixed(1)}g',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color)),
    ]);
  }
}
