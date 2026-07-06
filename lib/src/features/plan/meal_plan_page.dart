import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../core/l10n/tr.dart';
import '../../core/theme.dart';
import '../../core/models/food_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/services/meal_plan_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/food_emoji.dart';

class MealPlanPage extends StatefulWidget {
  const MealPlanPage({super.key});

  @override
  State<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage> {
  static const _kNotifPrefKey = 'meal_notifications_enabled';

  DayPlan? _plan;
  bool _notificationsEnabled = false;
  bool _scheduling = false;
  late Tr _t;
  String _langCode = 'fr';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _langCode = context.read<LanguageProvider>().code;
      _buildPlan();
      context.read<NutritionProvider>().loadAllFoods();
      _loadNotifPref();
    });
  }

  /// Relit uniquement l'état UI du toggle depuis le stockage local.
  /// Pas de re-programmation : les AlarmManager persistent après fermeture de l'app.
  Future<void> _loadNotifPref() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_kNotifPrefKey) ?? false;
    if (!mounted) return;
    setState(() => _notificationsEnabled = enabled);
  }

  void _buildPlan() {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _plan = MealPlanService.generatePlan(user, langCode: _langCode));
  }

  Future<void> _rebuildPlanAndReschedule() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final newPlan = MealPlanService.generatePlan(user, langCode: _langCode);
    if (!mounted) return;
    setState(() => _plan = newPlan);
    if (_notificationsEnabled) {
      await _scheduleAll(newPlan, user.name);
    }
  }

  /// Retourne l'index du prochain repas à venir selon l'heure actuelle.
  /// Si tous les repas sont passés, retourne l'index 0 (petit-déjeuner du lendemain).
  int _nextSlotIndex(DayPlan plan) {
    final now = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    for (int i = 0; i < plan.slots.length; i++) {
      final t = plan.slots[i].defaultTime;
      if (t.hour * 60 + t.minute > nowMin) return i;
    }
    return 0;
  }

  Future<void> _scheduleAll(DayPlan plan, String userName) async {
    // scheduleMealNotifications cancels everything first.
    await NotificationService.scheduleMealNotifications(
      plan.slots,
      langCode: _langCode,
    );
    await NotificationService.scheduleDailyProgramNotification(
      plan,
      userName.isNotEmpty ? userName.split(' ').first : userName,
      langCode: _langCode,
    );
    await NotificationService.scheduleNutritionalTips(langCode: _langCode);
  }

  Future<void> _toggleNotifications(bool enabled) async {
    setState(() => _scheduling = true);
    try {
      if (enabled && _plan != null) {
        final userName = context.read<AuthProvider>().user?.name ?? '';
        await _scheduleAll(_plan!, userName);
      } else {
        await NotificationService.cancelAll();
      }
      if (mounted) setState(() => _notificationsEnabled = enabled);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kNotifPrefKey, enabled);
    } catch (e) {
      debugPrint('Notification toggle error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${_t.notifActivationError} : $e'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _scheduling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _t = Tr.of(context);
    final newLang = context.watch<LanguageProvider>().code;
    if (newLang != _langCode) {
      _langCode = newLang;
      WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildPlanAndReschedule());
    }
    final plan = _plan;

    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: CustomScrollView(
        slivers: [
          // ── Header ───────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: Text(_t.pagePlan),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    BoxDecoration(gradient: AppColors.of(context).headerGradient),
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
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.4),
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
            // ── Notifications card ────────────────────────────────────────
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

            // ── Prochain repas uniquement ─────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: Consumer<NutritionProvider>(
                builder: (context, nutrition, _) {
                  final nextIdx = _nextSlotIndex(plan);
                  final slot = plan.slots[nextIdx];
                  final slotFoods = MealPlanService.suggestFoodsForSlot(
                    nutrition.searchResults,
                    slot.id,
                  );
                  return SliverToBoxAdapter(
                    child: _SlotCard(
                      slot: slot,
                      index: nextIdx,
                      isLast: true,
                      expanded: true,
                      isNext: true,
                      slotFoods: slotFoods,
                      onTap: () {},
                    )
                        .animate()
                        .fade(duration: 400.ms)
                        .slideY(begin: 0.12, end: 0),
                  );
                },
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
        Icon(Icons.local_fire_department_rounded,
            color: Colors.white, size: 14),
        const SizedBox(width: 4),
        Text(
          '$calories kcal/jour',
          style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700),
        ),
      ]),
    );
  }
}

// ── NotificationCard (stateful — checks exact-alarm + battery permissions) ────

class _NotificationCard extends StatefulWidget {
  final bool enabled;
  final bool scheduling;
  final ValueChanged<bool> onToggle;

  const _NotificationCard({
    required this.enabled,
    required this.scheduling,
    required this.onToggle,
  });

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool? _exactOk;      // null = loading
  bool? _batteryOk;    // null = loading

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  @override
  void didUpdateWidget(_NotificationCard old) {
    super.didUpdateWidget(old);
    // Re-check every time the toggle changes
    if (old.enabled != widget.enabled) _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final exact   = await NotificationService.canScheduleExactAlarms();
    final battery = await NotificationService.isBatteryOptimizationExempt();
    if (mounted) setState(() { _exactOk = exact; _batteryOk = battery; });
  }

  @override
  Widget build(BuildContext context) {
    final t          = Tr.of(context);
    final enabled    = widget.enabled;
    final scheduling = widget.scheduling;

    final showExactWarn   = enabled && _exactOk == false;
    final showBatteryWarn = enabled && _batteryOk == false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.of(context).divider,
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
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: enabled
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : AppColors.of(context).divider.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                enabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                color: enabled ? AppColors.primary : AppColors.of(context).textSecondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.mealReminders,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary)),
                  Text(
                    enabled ? t.notifSubtitle : t.notifDisabled,
                    style: TextStyle(
                        fontSize: 11, color: AppColors.of(context).textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            scheduling
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Switch(
                    value: enabled,
                    onChanged: widget.onToggle,
                    activeThumbColor: AppColors.primary,
                  ),
          ]),

          if (enabled) ...[
            const SizedBox(height: 10),

            _InfoBanner(
              icon: Icons.info_outline_rounded,
              color: AppColors.primary,
              text: t.notifInfo,
            ),

            const SizedBox(height: 8),
            _InfoBanner(
              icon: Icons.settings_suggest_outlined,
              color: AppColors.of(context).textSecondary,
              text: t.notifBackgroundWarn,
            ),

            if (showExactWarn) ...[
              const SizedBox(height: 8),
              _InfoBanner(
                icon: Icons.alarm_outlined,
                color: AppColors.orange,
                text: t.exactAlarmWarn,
                action: _BannerButton(
                  label: t.allow,
                  onTap: () async {
                    await NotificationService.requestExactAlarmsPermission();
                    await _checkPermissions();
                  },
                ),
              ),
            ],

            if (showBatteryWarn) ...[
              const SizedBox(height: 8),
              _InfoBanner(
                icon: Icons.battery_alert_rounded,
                color: const Color(0xFFE53E3E),
                text: t.batteryWarn,
                action: _BannerButton(
                  label: t.disable,
                  onTap: () async {
                    await NotificationService.requestBatteryOptimizationExemption();
                    await _checkPermissions();
                  },
                ),
              ),
            ],

            if (_exactOk == true && _batteryOk == true) ...[
              const SizedBox(height: 8),
              _InfoBanner(
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF38A169),
                text: t.notifAllGood,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

// ── Small reusable widgets ────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final Widget? action;

  const _InfoBanner({
    required this.icon,
    required this.color,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: TextStyle(fontSize: 11, color: color, height: 1.4)),
        ),
        if (action != null) ...[const SizedBox(width: 6), action!],
      ]),
    );
  }
}

class _BannerButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BannerButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700)),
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
  final bool isNext;
  final List<FoodModel> slotFoods;
  final VoidCallback onTap;

  const _SlotCard({
    required this.slot,
    required this.index,
    required this.isLast,
    required this.expanded,
    required this.isNext,
    required this.slotFoods,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Tr.of(context);
    final timeStr =
        '${slot.defaultTime.hour.toString().padLeft(2, '0')}h${slot.defaultTime.minute.toString().padLeft(2, '0')}';
    final isSnack = slot.id.contains('snack');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Timeline column ─────────────────────────────────────────────
          SizedBox(
            width: 48,
            child: Column(children: [
              Container(
                width: isSnack ? 10 : 14,
                height: isSnack ? 10 : 14,
                margin: EdgeInsets.only(top: isSnack ? 18 : 16),
                decoration: BoxDecoration(
                  color: isNext
                      ? AppColors.orange
                      : (isSnack ? AppColors.primaryLight : AppColors.primary),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    if (isNext)
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    else if (!isSnack)
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                  ],
                ),
              ),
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
            ]),
          ),

          // ── Card ────────────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isNext && !expanded
                          ? AppColors.orange.withValues(alpha: 0.45)
                          : expanded
                              ? AppColors.primary.withValues(alpha: 0.4)
                              : AppColors.of(context).divider,
                      width: isNext && !expanded ? 1.5 : 1,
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
                      // Header
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Text(slot.emoji,
                              style:
                                  TextStyle(fontSize: isSnack ? 18 : 22)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                children: [
                                  Flexible(
                                    child: Text(slot.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: isSnack ? 13 : 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.of(context).textPrimary,
                                        )),
                                  ),
                                  if (isNext) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.orange
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.orange
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Text(
                                        'Prochain',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.orange,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                                const SizedBox(height: 2),
                                Text(timeStr,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.of(context).textSecondary)),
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
                                  style: TextStyle(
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
                                color: AppColors.of(context).textSecondary,
                              ),
                            ],
                          ),
                        ]),
                      ),

                      // Expanded content
                      if (expanded) ...[
                        // Tip
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_outline_rounded,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(slot.tip,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.primary,
                                          height: 1.4)),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Curated meal options
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(14, 0, 14, 8),
                          child: Text(
                            t.mealSuggestions,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.of(context).textSecondary),
                          ),
                        ),
                        ...slot.options.asMap().entries.map((e) =>
                            _MealOptionTile(
                                option: e.value, isFirst: e.key == 0)),

                        // Firestore food suggestions
                        if (slotFoods.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(14, 0, 14, 8),
                            child: Row(children: [
                              Text(
                                t.availableFoods,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).textSecondary),
                              ),
                              const Spacer(),
                              Text(
                                '${slotFoods.length} ${t.foods.toLowerCase()}',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.of(context).textSecondary),
                              ),
                            ]),
                          ),
                          SizedBox(
                            height: 90,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 0),
                              itemCount: slotFoods.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (ctx, i) =>
                                  _FoodChip(food: slotFoods[i]),
                            ),
                          ),
                        ],

                        const SizedBox(height: 10),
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
    final t = Tr.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isFirst
            ? AppColors.primary.withValues(alpha: 0.05)
            : AppColors.of(context).background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFirst
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.of(context).divider,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (isFirst) ...[
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(t.recommended,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(option.title,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.of(context).textPrimary)),
          ),
          Text('${option.totalKcal} kcal',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange)),
        ]),
        const SizedBox(height: 8),
        ...option.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Text(foodEmoji(item.name), style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(item.name,
                      style: TextStyle(
                          fontSize: 12, color: AppColors.of(context).textPrimary))),
              Text('${item.quantityG}g · ${item.approxKcal} kcal',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.of(context).textSecondary)),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── FoodChip (Firestore food card) ────────────────────────────────────────────

class _FoodChip extends StatelessWidget {
  final FoodModel food;
  const _FoodChip({required this.food});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(kRouteAddMeal),
      child: Container(
        width: 80,
        decoration: BoxDecoration(
          color: AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.of(context).divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  foodEmoji(food.name, category: food.category),
                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                food.name,
                style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppColors.of(context).textPrimary),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${food.caloriesPer100g.toStringAsFixed(0)} kcal',
              style: TextStyle(
                  fontSize: 9, color: AppColors.of(context).textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
