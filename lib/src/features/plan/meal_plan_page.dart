import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/meal_plan_service.dart';
import '../../core/services/notification_service.dart';

class MealPlanPage extends StatefulWidget {
  const MealPlanPage({super.key});

  @override
  State<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage> {
  DayPlan? _plan;
  bool _notificationsEnabled = false;
  bool _scheduling = false;
  int _expandedSlot = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _buildPlan());
  }

  void _buildPlan() {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _plan = MealPlanService.generatePlan(user));
  }

  Future<void> _toggleNotifications(bool enabled) async {
    setState(() => _scheduling = true);
    try {
      if (enabled && _plan != null) {
        await NotificationService.scheduleMealNotifications(_plan!.slots);
      } else {
        await NotificationService.cancelAll();
      }
      setState(() => _notificationsEnabled = enabled);
    } finally {
      setState(() => _scheduling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ───────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Mon plan nutritionnel'),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.headerGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
                    child: plan == null
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                plan.personalMessage,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              _CalorieBadge(plan.dailyCalories),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),

          if (plan == null)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            // ── Notifications toggle ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _NotificationCard(
                  enabled: _notificationsEnabled,
                  scheduling: _scheduling,
                  onToggle: _toggleNotifications,
                ),
              ).animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0),
            ),

            // ── Meal slots timeline ───────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final slot = plan.slots[i];
                    final isLast = i == plan.slots.length - 1;
                    return _SlotCard(
                      slot: slot,
                      index: i,
                      isLast: isLast,
                      expanded: _expandedSlot == i,
                      onTap: () =>
                          setState(() => _expandedSlot = _expandedSlot == i ? -1 : i),
                    ).animate(delay: Duration(milliseconds: 80 * i))
                        .fade(duration: 350.ms)
                        .slideY(begin: 0.12, end: 0);
                  },
                  childCount: plan.slots.length,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── CalorieBadge ──────────────────────────────────────────────────────────────

class _CalorieBadge extends StatelessWidget {
  final int calories;
  const _CalorieBadge(this.calories);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_fire_department_rounded,
            color: Colors.white, size: 14),
        const SizedBox(width: 4),
        Text(
          '$calories kcal/jour',
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ]),
    );
  }
}

// ── NotificationCard ──────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  final bool enabled;
  final bool scheduling;
  final ValueChanged<bool> onToggle;

  const _NotificationCard({
    required this.enabled,
    required this.scheduling,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.divider,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: enabled
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : AppColors.divider.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              enabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
              color: enabled ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rappels de repas',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
                Text(
                  enabled
                      ? 'Notifications actives — 15 min avant chaque repas'
                      : 'Activez pour être notifié avant chaque repas',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          scheduling
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Switch(
                  value: enabled,
                  onChanged: onToggle,
                  activeThumbColor: AppColors.primary,
                ),
        ],
      ),
    );
  }
}

// ── SlotCard (timeline item) ──────────────────────────────────────────────────

class _SlotCard extends StatelessWidget {
  final MealSlot slot;
  final int index;
  final bool isLast;
  final bool expanded;
  final VoidCallback onTap;

  const _SlotCard({
    required this.slot,
    required this.index,
    required this.isLast,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${slot.defaultTime.hour.toString().padLeft(2, '0')}h${slot.defaultTime.minute.toString().padLeft(2, '0')}';
    final isSnack = slot.id.contains('snack');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline column
          SizedBox(
            width: 48,
            child: Column(
              children: [
                // Dot
                Container(
                  width: isSnack ? 10 : 14,
                  height: isSnack ? 10 : 14,
                  margin: EdgeInsets.only(top: isSnack ? 18 : 16),
                  decoration: BoxDecoration(
                    color: isSnack
                        ? AppColors.primaryLight
                        : AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: isSnack
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 6,
                            ),
                          ],
                  ),
                ),
                // Connector line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.primary.withValues(alpha: 0.4),
                            AppColors.primaryLight.withValues(alpha: 0.2),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: expanded
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : AppColors.divider,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Text(slot.emoji,
                                style: TextStyle(fontSize: isSnack ? 18 : 22)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slot.name,
                                    style: TextStyle(
                                      fontSize: isSnack ? 13 : 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    timeStr,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '~${slot.calorieTarget} kcal',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Icon(
                                  expanded
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Expanded: tip + meal options
                      if (expanded) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.lightbulb_outline_rounded,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    slot.tip,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                        height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                          child: Text(
                            'Suggestions de repas',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...slot.options.asMap().entries.map((entry) {
                          final opt = entry.value;
                          return _MealOptionTile(
                              option: opt,
                              isFirst: entry.key == 0);
                        }),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── MealOptionTile ────────────────────────────────────────────────────────────

class _MealOptionTile extends StatelessWidget {
  final MealOption option;
  final bool isFirst;

  const _MealOptionTile({required this.option, required this.isFirst});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isFirst
            ? AppColors.primary.withValues(alpha: 0.05)
            : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFirst
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isFirst)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Recommandé',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              if (isFirst) const SizedBox(width: 6),
              Expanded(
                child: Text(
                  option.title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
              ),
              Text(
                '${option.totalKcal} kcal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...option.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(right: 8, top: 1),
                    decoration: BoxDecoration(
                      color: AppColors.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textPrimary),
                    ),
                  ),
                  Text(
                    '${item.quantityG}g • ${item.approxKcal} kcal',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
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
