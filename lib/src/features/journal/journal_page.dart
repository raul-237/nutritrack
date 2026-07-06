import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/tr.dart';
import '../../core/theme.dart';
import '../../core/providers/journal_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/models/meal_model.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final j = context.read<JournalProvider>();
      j.loadWeekly();
      j.loadHistory();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(t.pageJournal),
        flexibleSpace: Container(
          decoration:
              BoxDecoration(gradient: AppColors.of(context).headerGradient),
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: t.last7Days),
            Tab(text: t.history30),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _WeeklyView(),
          _HistoryView(),
        ],
      ),
    );
  }
}

// ── Weekly chart view ─────────────────────────────────────────────────────────

class _WeeklyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    final journal = context.watch<JournalProvider>();
    final user = context.watch<AuthProvider>().user;
    final target = user?.dailyCalories ?? 2000;

    if (journal.loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (journal.error != null) {
      return _ErrorView(
          error: journal.error!,
          onRetry: () => context.read<JournalProvider>().loadWeekly());
    }

    final days = journal.weeklyData;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Chart card
        _JournalCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.bar_chart_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(t.dailyCalorieChart,
                  style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 4),
            Text(
              '${t.goalChart} : ${target.toStringAsFixed(0)} kcal/jour',
              style: TextStyle(
                  fontSize: 12, color: AppColors.of(context).textSecondary),
            ),
            const SizedBox(height: 20),
            SizedBox(
                height: 200,
                child: _WeeklyBarChart(days: days, target: target)),
          ]),
        ).animate().fade(duration: 400.ms).slideY(begin: 0.06, end: 0),

        const SizedBox(height: 14),

        ...days.asMap().entries.map((e) => _DaySummaryTile(
              summary: e.value,
              target: target,
            ).animate(delay: Duration(milliseconds: 60 * e.key))
                .fade(duration: 350.ms)
                .slideY(begin: 0.06, end: 0)),

        const SizedBox(height: 90),
      ]),
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<DaySummary> days;
  final double target;

  const _WeeklyBarChart({required this.days, required this.target});

  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    if (days.isEmpty) {
      return Center(
          child: Text(t.noData,
              style: TextStyle(color: AppColors.of(context).textSecondary)));
    }

    final maxY = days.fold<double>(
        target * 1.2, (m, d) => d.totalCalories > m ? d.totalCalories * 1.1 : m);
    final shortDays = ['L', 'M', 'Me', 'J', 'V', 'S', 'D'];

    return BarChart(BarChartData(
      maxY: maxY,
      minY: 0,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: target / 4,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: AppColors.of(context).divider, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (val, meta) => Text(
              '${(val / 1000).toStringAsFixed(1)}k',
              style: TextStyle(
                  fontSize: 10, color: AppColors.of(context).textSecondary),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (val, meta) {
              final i = val.toInt();
              if (i < 0 || i >= days.length) return const SizedBox.shrink();
              try {
                final dt = DateTime.parse(days[i].date);
                return Text(shortDays[dt.weekday - 1],
                    style: TextStyle(
                        fontSize: 11, color: AppColors.of(context).textSecondary));
              } catch (_) {
                return const SizedBox.shrink();
              }
            },
          ),
        ),
      ),
      extraLinesData: ExtraLinesData(horizontalLines: [
        HorizontalLine(
          y: target,
          color: AppColors.orange,
          strokeWidth: 1.5,
          dashArray: [6, 4],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            labelResolver: (_) => t.goalChart,
            style: TextStyle(color: AppColors.orange, fontSize: 10),
          ),
        ),
      ]),
      barGroups: List.generate(days.length, (i) {
        final cal = days[i].totalCalories;
        Color barColor = AppColors.primary;
        if (cal > target * 1.1) {
          barColor = AppColors.red;
        } else if (cal > target * 0.9) {
          barColor = AppColors.primaryLight;
        } else if (cal < target * 0.5 && cal > 0) {
          barColor = AppColors.orange;
        }
        return BarChartGroupData(x: i, barRods: [
          BarChartRodData(
              toY: cal,
              color: barColor,
              width: 20,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(6))),
        ]);
      }),
    ));
  }
}

class _DaySummaryTile extends StatelessWidget {
  final DaySummary summary;
  final double target;

  const _DaySummaryTile({required this.summary, required this.target});

  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    final progress =
        target > 0 ? (summary.totalCalories / target).clamp(0.0, 1.0) : 0.0;
    Color barColor = AppColors.primary;
    if (summary.totalCalories > target * 1.1) {
      barColor = AppColors.red;
    } else if (summary.totalCalories < target * 0.5 &&
        summary.totalCalories > 0) {
      barColor = AppColors.orange;
    }

    String formattedDate = summary.date;
    try {
      final dt = DateTime.parse(summary.date);
      formattedDate = DateFormat('EEE d MMM', 'fr_FR').format(dt);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.of(context).divider),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(formattedDate,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700)),
          Text('${summary.totalCalories.toStringAsFixed(0)} kcal',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: barColor,
                  fontSize: 14)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.of(context).divider,
            valueColor: AlwaysStoppedAnimation(barColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${summary.mealCount} ${t.mealsCount}',
                style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
          ),
          const Spacer(),
          Text(
            'P:${summary.totalProteins.toStringAsFixed(0)}g  '
            'G:${summary.totalCarbs.toStringAsFixed(0)}g  '
            'L:${summary.totalFats.toStringAsFixed(0)}g',
            style: TextStyle(
                fontSize: 11, color: AppColors.of(context).textSecondary),
          ),
        ]),
      ]),
    );
  }
}

// ── History view ──────────────────────────────────────────────────────────────

class _HistoryView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    final journal = context.watch<JournalProvider>();
    final user = context.watch<AuthProvider>().user;
    final target = user?.dailyCalories ?? 2000;

    if (journal.loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (journal.error != null) {
      return _ErrorView(
          error: journal.error!,
          onRetry: () => context.read<JournalProvider>().loadHistory());
    }

    final days = journal.historyData;
    if (days.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.of(context).divider,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.history_rounded,
                size: 32, color: AppColors.of(context).textSecondary),
          ),
          const SizedBox(height: 16),
          Text(
            t.noMealsHistory,
            style: TextStyle(color: AppColors.of(context).textSecondary),
            textAlign: TextAlign.center,
          ),
        ]),
      );
    }

    final totalCal =
        days.fold<double>(0, (s, d) => s + d.totalCalories);
    final avgCal = totalCal / days.length;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<JournalProvider>().loadHistory(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats card
          _JournalCard(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatBlock(days.length.toString(), t.activeDays,
                      AppColors.primary),
                  _StatDivider(),
                  _StatBlock(avgCal.toStringAsFixed(0), t.avgCalPerDay,
                      AppColors.primaryLight),
                  _StatDivider(),
                  _StatBlock(
                      '${(avgCal / target * 100).toStringAsFixed(0)}%',
                      t.adherence,
                      AppColors.orange),
                ]),
          )
              .animate()
              .fade(duration: 400.ms)
              .slideY(begin: 0.06, end: 0),

          const SizedBox(height: 14),

          ...days.asMap().entries.map((e) => _DaySummaryTile(
                summary: e.value,
                target: target,
              )
                  .animate(delay: Duration(milliseconds: 50 * e.key))
                  .fade(duration: 300.ms)
                  .slideY(begin: 0.05, end: 0)),

          const SizedBox(height: 90),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatBlock(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(value,
          style: TextStyle(
              fontSize: 26, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: TextStyle(
              fontSize: 11, color: AppColors.of(context).textSecondary)),
    ]);
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: AppColors.of(context).divider);
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _JournalCard extends StatelessWidget {
  final Widget child;
  const _JournalCard({required this.child});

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
              offset: const Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.of(context).divider,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(Icons.wifi_off_rounded,
              size: 32, color: AppColors.of(context).textSecondary),
        ),
        const SizedBox(height: 16),
        Text(error,
            style: TextStyle(color: AppColors.of(context).textSecondary)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: Icon(Icons.refresh_rounded),
          label: Text(Tr.of(context).retry),
          style:
              ElevatedButton.styleFrom(minimumSize: const Size(150, 44)),
        ),
      ]),
    );
  }
}
