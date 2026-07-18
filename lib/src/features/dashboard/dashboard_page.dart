import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/constants.dart';
import '../../core/l10n/tr.dart';
import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/journal_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/models/meal_model.dart';
import '../meals/meal_card.dart';
import 'health_risk_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Start the real-time Firestore stream for today's meals.
    // Any subsequent save or delete updates the dashboard automatically.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionProvider>().loadToday();
      context.read<JournalProvider>().loadWeekly();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final nutrition = context.watch<NutritionProvider>();
    final journal = context.watch<JournalProvider>();
    final user = auth.user;
    final today = nutrition.todaySummary;
    final target = user?.dailyCalories ?? 2000;
    final behaviorSummaries = _behaviorSummaries(journal.weeklyData, today);

    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            nutrition.loadToday(),
            journal.loadWeekly(),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            // ── Gradient AppBar ───────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 140,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.of(context).background,
              foregroundColor: Colors.white,
              elevation: 0,
              actions: const [],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.of(context).headerGradient,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    user?.name.isNotEmpty == true
                                        ? user!.name[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bonjour, ${user?.name.split(' ').first ?? ''} !',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    _todayLabel(),
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.75,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
                title: Text(
                  'Bonjour, ${user?.name.split(' ').first ?? ''} !',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            if (nutrition.todayLoading && today == null)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else ...[
              // ── Calorie ring card ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: _CalorieSummaryCard(
                  today: today,
                  dailyTarget: target,
                ).animate().fade(duration: 500.ms).slideY(begin: 0.1, end: 0),
              ),

              SliverToBoxAdapter(
                child:
                    _DashboardQuickActions(
                          onAddMeal: () => context.push(kRouteAddMeal),
                          onViewPlan: () => context.go(kRoutePlan),
                          onViewJournal: () => context.go(kRouteJournal),
                        )
                        .animate(delay: 100.ms)
                        .fade(duration: 500.ms)
                        .slideY(begin: 0.08, end: 0),
              ),

              // ── Macro bars card ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: _MacroCard(today: today, user: user)
                    .animate(delay: 100.ms)
                    .fade(duration: 500.ms)
                    .slideY(begin: 0.1, end: 0),
              ),

              // ── Health risk analysis card ─────────────────────────────────
              if (behaviorSummaries.any((day) => day.mealCount > 0))
                SliverToBoxAdapter(
                  child: HealthRiskCard(summaries: behaviorSummaries)
                      .animate(delay: 150.ms)
                      .fade(duration: 500.ms)
                      .slideY(begin: 0.1, end: 0),
                ),

              // ── Meals ─────────────────────────────────────────────────────
              if (today != null && today.meals.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Icon(
                          Icons.restaurant_menu_outlined,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Repas d'aujourd'hui",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ).animate(delay: 200.ms).fade(),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) =>
                        MealCard(
                              meal: today.meals[i],
                              onDelete: () async {
                                final ok = await nutrition.deleteMeal(
                                  today.meals[i].id,
                                  today.date,
                                );
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Impossible de supprimer le repas'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                            )
                            .animate(
                              delay: Duration(milliseconds: 250 + i * 60),
                            )
                            .fade(duration: 400.ms)
                            .slideY(begin: 0.08, end: 0),
                    childCount: today.meals.length,
                  ),
                ),
              ] else
                SliverToBoxAdapter(
                  child: _EmptyMeals()
                      .animate(delay: 200.ms)
                      .fade(duration: 500.ms),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ],
        ),
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];
    return '${days[now.weekday - 1]} ${now.day} ${months[now.month - 1]}';
  }

  List<DaySummary> _behaviorSummaries(
    List<DaySummary> weekly,
    DaySummary? today,
  ) {
    if (today == null) return weekly;
    var replacedToday = false;
    final merged = weekly.map((day) {
      if (day.date == today.date) {
        replacedToday = true;
        return today;
      }
      return day;
    }).toList();

    if (!replacedToday) merged.add(today);
    return merged;
  }
}

// ── Calorie summary card with animated ring + counter ─────────────────────────
class _CalorieSummaryCard extends StatelessWidget {
  final DaySummary? today;
  final double dailyTarget;

  const _CalorieSummaryCard({required this.today, required this.dailyTarget});

  @override
  Widget build(BuildContext context) {
    final consumed = today?.totalCalories ?? 0;
    final remaining = (dailyTarget - consumed).clamp(0.0, dailyTarget);
    final progress = dailyTarget > 0
        ? (consumed / dailyTarget).clamp(0.0, 1.0)
        : 0.0;

    Color ringColor = AppColors.primary;
    if (progress > 1.0) {
      ringColor = AppColors.red;
    } else if (progress > 0.85) {
      ringColor = AppColors.orange;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.of(context).divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Animated ring
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: progress),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return PieChart(
                      PieChartData(
                        startDegreeOffset: -90,
                        sectionsSpace: 0,
                        sections: [
                          PieChartSectionData(
                            value: value * 100,
                            color: ringColor,
                            radius: 22,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: (1 - value) * 100,
                            color: AppColors.of(context).divider,
                            radius: 22,
                            showTitle: false,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                // Animated counter
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: consumed),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Text(
                        value.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'kcal',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.of(context).textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatRow(
                  label: 'Objectif',
                  value: '${dailyTarget.toStringAsFixed(0)} kcal',
                  color: AppColors.of(context).textSecondary,
                  icon: Icons.flag_outlined,
                ),
                const SizedBox(height: 12),
                _StatRow(
                  label: 'Consommé',
                  value: '${consumed.toStringAsFixed(0)} kcal',
                  color: ringColor,
                  icon: Icons.local_fire_department_outlined,
                ),
                const SizedBox(height: 12),
                _StatRow(
                  label: consumed > dailyTarget ? 'Dépassement' : 'Restant',
                  value: '${remaining.toStringAsFixed(0)} kcal',
                  color: consumed > dailyTarget
                      ? AppColors.red
                      : AppColors.primary,
                  icon: consumed > dailyTarget
                      ? Icons.warning_amber_outlined
                      : Icons.battery_charging_full_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.of(context).textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Macro bars card ────────────────────────────────────────────────────────────
class _MacroCard extends StatelessWidget {
  final DaySummary? today;
  final dynamic user;

  const _MacroCard({required this.today, required this.user});

  @override
  Widget build(BuildContext context) {
    final proteins = today?.totalProteins ?? 0.0;
    final carbs = today?.totalCarbs ?? 0.0;
    final fats = today?.totalFats ?? 0.0;

    final proteinTarget = (user?.proteinTarget ?? 0).toDouble();
    final carbsTarget = (user?.carbsTarget ?? 0).toDouble();
    final fatTarget = (user?.fatTarget ?? 0).toDouble();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.of(context).divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Macronutriments',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _AnimatedMacroBar(
            label: 'Protéines',
            value: proteins,
            target: proteinTarget,
            color: const Color(0xFF4A90D9),
          ),
          const SizedBox(height: 12),
          _AnimatedMacroBar(
            label: 'Glucides',
            value: carbs,
            target: carbsTarget,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          _AnimatedMacroBar(
            label: 'Lipides',
            value: fats,
            target: fatTarget,
            color: AppColors.orange,
          ),
        ],
      ),
    );
  }
}

class _DashboardQuickActions extends StatelessWidget {
  final VoidCallback onAddMeal;
  final VoidCallback onViewPlan;
  final VoidCallback onViewJournal;

  const _DashboardQuickActions({
    required this.onAddMeal,
    required this.onViewPlan,
    required this.onViewJournal,
  });

  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.of(context).divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t.quickActions,
                  style: TextStyle(
                    color: AppColors.of(context).textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            t.quickActionsSubtitle,
            style: TextStyle(
              color: AppColors.of(context).textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onAddMeal,
                icon: Icon(Icons.add_rounded),
                label: Text(t.pageAddMeal),
              ),
              OutlinedButton.icon(
                onPressed: onViewPlan,
                icon: Icon(Icons.restaurant_menu_outlined),
                label: Text(t.plan),
              ),
              OutlinedButton.icon(
                onPressed: onViewJournal,
                icon: Icon(Icons.menu_book_outlined),
                label: Text(t.journal),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedMacroBar extends StatelessWidget {
  final String label;
  final double value;
  final double target;
  final Color color;

  const _AnimatedMacroBar({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              '${value.toStringAsFixed(1)}g / ${target.toStringAsFixed(0)}g',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.of(context).textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => LinearProgressIndicator(
              value: v,
              minHeight: 9,
              backgroundColor: AppColors.of(context).divider,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyMeals extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.of(context).divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant_menu_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t.noMealYet,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            t.addFirstMeal,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => context.push(kRouteAddMeal),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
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
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Ajouter un repas',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
