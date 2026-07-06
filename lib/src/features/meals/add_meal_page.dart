import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/l10n/tr.dart';
import '../../core/providers/language_provider.dart';
import '../../core/theme.dart';
import '../../core/models/food_model.dart';
import '../../core/providers/inbox_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/nutrition_lookup_service.dart';
import '../../core/services/wafct_service.dart';
import '../../core/models/wafct_ingredient.dart';
import '../../core/utils/food_emoji.dart';
import '../../core/utils/food_unit.dart';

class _MealItem {
  final FoodModel food;
  double displayQty;   // value in user-chosen unit (display only)
  QtyUnit unit;

  _MealItem({required this.food, this.displayQty = 100, this.unit = QtyUnit.g});

  /// Quantity converted to grams — used for all macro calculations.
  double get grams => unit.toGrams(displayQty, food);

  String get displayLabel =>
      '${unit.format(displayQty)} ${unit.label}';
}

/// A single ingredient entry inside the custom-food creation dialog.
class _IngredientEntry {
  final FoodModel food;
  double displayQty;
  QtyUnit unit;

  _IngredientEntry({required this.food, required this.displayQty, required this.unit});

  double get grams => unit.toGrams(displayQty, food);
}

// Category chips shown in the filter row (null = "Tous")
const _kCategories = [
  null,
  'Plats camerounais',
  'Féculents locaux',
  'Protéines locales',
  'Légumes locaux',
  'Fruits locaux',
  'Petit-déjeuner',
  'Céréales',
  'Protéines',
  'Légumes',
  'Laitiers',
  'Boissons',
  'Matières grasses',
];

const _kCategoryIcons = {
  'Plats camerounais': '🍽',
  'Féculents locaux':  '🌽',
  'Protéines locales': '🐟',
  'Légumes locaux':    '🥬',
  'Fruits locaux':     '🍌',
  'Petit-déjeuner':    '🍳',
  'Céréales':          '🌾',
  'Protéines':         '🥩',
  'Légumes':           '🥦',
  'Laitiers':          '🥛',
  'Boissons':          '💧',
  'Matières grasses':  '🫙',
};

class AddMealPage extends StatefulWidget {
  const AddMealPage({super.key});

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  late String _activeSlotId;
  late String _mealType;
  final List<_MealItem> _items = [];
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  bool _saving = false;
  List<WafctIngredient>? _wafctResults;
  bool _wafctLoading = false;
  late Tr _t;

  // ── Slot helpers ──────────────────────────────────────────────────────────

  static String _computeNextSlotId() {
    const slots = [
      ('breakfast',        7,  0),
      ('morning_snack',   10,  0),
      ('lunch',           13,  0),
      ('afternoon_snack', 16, 30),
      ('dinner',          19, 30),
    ];
    final now    = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    for (final (id, h, m) in slots) {
      if (nowMin < h * 60 + m) return id;
    }
    return 'breakfast'; // After dinner → next is tomorrow's breakfast
  }

  static String _slotIdToMealType(String slotId) => switch (slotId) {
    'breakfast' => 'breakfast',
    'lunch'     => 'lunch',
    'dinner'    => 'dinner',
    _           => 'snack',
  };

  double get totalCalories =>
      _items.fold(0, (s, i) => s + i.food.caloriesForQty(i.grams));
  double get totalProteins =>
      _items.fold(0, (s, i) => s + i.food.proteinsForQty(i.grams));
  double get totalCarbs =>
      _items.fold(0, (s, i) => s + i.food.carbsForQty(i.grams));
  double get totalFats =>
      _items.fold(0, (s, i) => s + i.food.fatsForQty(i.grams));

  @override
  void initState() {
    super.initState();
    _activeSlotId = _computeNextSlotId();
    _mealType     = _slotIdToMealType(_activeSlotId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionProvider>().loadAllFoods();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchWafct() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;
    setState(() => _wafctLoading = true);
    await WafctService.instance.loadIfNeeded();
    final results = WafctService.instance.search(query);
    if (!mounted) return;
    setState(() {
      _wafctLoading = false;
      _wafctResults = results;
    });
  }

  // Filter the loaded foods by category and search query, client-side.
  List<FoodModel> _filtered(List<FoodModel> all) {
    final q = _searchCtrl.text.toLowerCase().trim();
    return all.where((f) {
      final matchCat = _selectedCategory == null ||
          f.category == _selectedCategory;
      final matchQ = q.isEmpty ||
          _normalize(f.name).contains(_normalize(q)) ||
          _normalize(f.category).contains(_normalize(q));
      return matchCat && matchQ;
    }).toList()
      // Show local / Cameroonian foods first
      ..sort((a, b) {
        if (a.isLocal && !b.isLocal) return -1;
        if (!a.isLocal && b.isLocal) return 1;
        return a.name.compareTo(b.name);
      });
  }

  /// Removes accents for fuzzy matching.
  String _normalize(String s) =>
      s.toLowerCase()
          .replaceAll(RegExp(r'[éèêë]'), 'e')
          .replaceAll(RegExp(r'[àâä]'), 'a')
          .replaceAll(RegExp(r'[îï]'), 'i')
          .replaceAll(RegExp(r'[ôö]'), 'o')
          .replaceAll(RegExp(r'[ùûü]'), 'u')
          .replaceAll(RegExp(r'[ç]'), 'c');

  IconData _mealIcon(String type) {
    switch (type) {
      case 'breakfast': return Icons.wb_sunny_outlined;
      case 'lunch':     return Icons.lunch_dining_outlined;
      case 'dinner':    return Icons.nights_stay_outlined;
      default:          return Icons.cookie_outlined;
    }
  }

  Future<void> _save() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t.addAtLeastOne)));
      return;
    }
    setState(() => _saving = true);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final meal = await context.read<NutritionProvider>().saveMeal(
      mealType: _mealType,
      date: today,
      items: _items.map((i) => {
        'food_id':           i.food.id,
        'food_name':         i.food.name,
        'quantity_g':        i.grams,
        'calories_per_100g': i.food.caloriesPer100g,
        'proteins_per_100g': i.food.proteinsPer100g,
        'carbs_per_100g':    i.food.carbsPer100g,
        'fats_per_100g':     i.food.fatsPer100g,
      }).toList(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (meal != null) {
      context.read<InboxProvider>().addMealSaved(_mealType, meal.totalCalories);
      // Cancel today's remaining check-in notifications; reschedule from tomorrow
      final langCode = context.read<LanguageProvider>().code;
      NotificationService.cancelAndRescheduleMealCheckins(
        _activeSlotId,
        langCode: langCode,
      );
      context.pushReplacement('$kRouteMealSummary?id=${meal.id}');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.read<NutritionProvider>().todayError ??
              _t.saveError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    _t = Tr.of(context);
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCustomFoodDialog(
            initialName: _searchCtrl.text.trim()),
        backgroundColor: AppColors.primary,
        icon: Icon(Icons.add_rounded, color: Colors.white),
        label: Text(_t.addCustomFood,
            style: TextStyle(color: Colors.white, fontSize: 13)),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_t.pageAddMeal),
        flexibleSpace: Container(
          decoration:
              BoxDecoration(gradient: AppColors.of(context).headerGradient),
        ),
        actions: [
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(_t.save,
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildMealTypeSelector(),
          if (_items.isNotEmpty) _buildLiveSummary(),
          _buildSearchBar(),
          _buildCategoryChips(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildMealTypeSelector() {
    final activeMealType = _slotIdToMealType(_activeSlotId);
    return Container(
      color: AppColors.of(context).surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: _t.mealTypeLabels.entries.map((e) {
          final isActive = e.key == activeMealType;
          final selected = isActive && _mealType == e.key;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Opacity(
                opacity: isActive ? 1.0 : 0.30,
                child: GestureDetector(
                  onTap: isActive ? () => setState(() => _mealType = e.key) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : isActive
                                ? AppColors.primary.withValues(alpha: 0.4)
                                : AppColors.of(context).divider,
                        width: isActive && !selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isActive)
                          Container(
                            margin: const EdgeInsets.only(bottom: 3),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _t.next,
                              style: TextStyle(
                                fontSize: 8,
                                color: selected
                                    ? Colors.white
                                    : AppColors.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        Icon(
                          _mealIcon(e.key),
                          color: selected
                              ? Colors.white
                              : AppColors.of(context).textSecondary,
                          size: 16,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.value,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: selected
                                ? Colors.white
                                : AppColors.of(context).textSecondary,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLiveSummary() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          AppColors.primary.withValues(alpha: 0.08),
          AppColors.primaryLight.withValues(alpha: 0.04),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryItem(
              totalCalories.toStringAsFixed(0), 'kcal', AppColors.primary),
          _VertDivider(),
          _SummaryItem(
              '${totalProteins.toStringAsFixed(1)}g', 'Prot.', const Color(0xFF4A90D9)),
          _VertDivider(),
          _SummaryItem(
              '${totalCarbs.toStringAsFixed(1)}g', 'Gluc.', AppColors.primaryLight),
          _VertDivider(),
          _SummaryItem(
              '${totalFats.toStringAsFixed(1)}g', 'Lip.', AppColors.orange),
        ],
      ),
    ).animate().fade(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: _t.searchHint,
          prefixIcon:
              Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                  })
              : null,
          filled: true,
          fillColor: AppColors.of(context).surface,
        ),
        onChanged: (q) {
          setState(() => _wafctResults = null);
          if (q.length >= 2) {
            context.read<NutritionProvider>().searchFoods(q);
          } else if (q.isEmpty) {
            context.read<NutritionProvider>().loadAllFoods();
          }
        },
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: _kCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (ctx, i) {
          final cat = _kCategories[i];
          final selected = _selectedCategory == cat;
          final label = cat == null
              ? _t.all
              : '${_kCategoryIcons[cat] ?? ''} $cat';
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : AppColors.of(context).surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? AppColors.primary
                      : AppColors.of(context).divider,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.normal,
                    color: selected
                        ? Colors.white
                        : AppColors.of(context).textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<NutritionProvider>(
      builder: (context, nutrition, child) {
        if (nutrition.searchLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (nutrition.searchError != null) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: AppColors.of(context).divider,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.wifi_off_rounded,
                    size: 32, color: AppColors.of(context).textSecondary),
              ),
              const SizedBox(height: 16),
              Text(nutrition.searchError!,
                  style: TextStyle(color: AppColors.of(context).textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => nutrition.loadAllFoods(),
                icon: Icon(Icons.refresh_rounded),
                label: Text(_t.retry),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 44)),
              ),
            ]),
          );
        }

        final foods = _filtered(nutrition.searchResults);

        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              if (_items.isNotEmpty)
                Container(
                  color: AppColors.of(context).surface,
                  child: TabBar(
                    labelColor: AppColors.primary,
                    indicatorColor: AppColors.primary,
                    unselectedLabelColor: AppColors.of(context).textSecondary,
                    tabs: [
                      Tab(text: _t.foods),
                      Tab(text: _t.myMeal),
                    ],
                  ),
                ),
              Expanded(
                child: _items.isEmpty
                    ? _buildFoodList(foods)
                    : TabBarView(children: [
                        _buildFoodList(foods),
                        _buildSelectedItems(),
                      ]),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFoodList(List<FoodModel> foods) {
    // ── WAFCT loading ────────────────────────────────────────────────────────
    if (_wafctLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    // ── WAFCT results ────────────────────────────────────────────────────────
    if (_wafctResults != null) {
      final wr = _wafctResults!;
      if (wr.isEmpty) {
        return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                  color: AppColors.of(context).divider,
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.search_off_rounded,
                  color: AppColors.of(context).textSecondary, size: 28),
            ),
            const SizedBox(height: 12),
            Text(_t.noFoodFound,
                style: TextStyle(color: AppColors.of(context).textSecondary)),
            const SizedBox(height: 6),
            Text('Aucun résultat dans la base WAFCT',
                style: TextStyle(
                    fontSize: 11, color: AppColors.of(context).textSecondary)),
          ]),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: wr.length,
        itemBuilder: (ctx, i) {
          final w = wr[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.of(context).surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final model = w.toNutritionResult().toFoodModel();
                  final saved = await context
                      .read<NutritionProvider>()
                      .createCustomFood(model);
                  if (!mounted) return;
                  setState(() => _wafctResults = null);
                  _showAddQuantityDialog(saved ?? model);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          foodEmoji(w.displayName, category: w.foodGroupFr),
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Flexible(
                              child: Text(w.displayName,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('WAFCT',
                                  style: TextStyle(
                                      fontSize: 9,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ]),
                          const SizedBox(height: 2),
                          Text(
                            '${w.energyKcal.toStringAsFixed(0)} kcal/100g'
                            '  ·  ${w.foodGroupFr}',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.add_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ]),
                ),
              ),
            ),
          )
              .animate(delay: Duration(milliseconds: 25 * i))
              .fade(duration: 200.ms)
              .slideX(begin: 0.04, end: 0);
        },
      );
    }

    // ── Aucun résultat Firestore ─────────────────────────────────────────────
    if (foods.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: AppColors.of(context).divider,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.search_off_rounded,
                color: AppColors.of(context).textSecondary, size: 28),
          ),
          const SizedBox(height: 12),
          Text(_t.noFoodFound,
              style: TextStyle(color: AppColors.of(context).textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _searchCtrl.text.trim().isNotEmpty
                ? _searchWafct
                : null,
            icon: Icon(Icons.local_library_outlined),
            label: const Text('Base WAFCT 2019'),
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 44)),
          ),
        ]),
      );
    }

    // ── Liste Firestore normale + footer WAFCT ───────────────────────────────
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: foods.length + 1,
      itemBuilder: (ctx, i) {
        if (i == foods.length) {
          return ListTile(
            dense: true,
            leading: Icon(Icons.local_library_outlined,
                color: AppColors.primary, size: 20),
            title: const Text('Base WAFCT 2019',
                style: TextStyle(fontSize: 13, color: AppColors.primary)),
            onTap: _searchCtrl.text.trim().isNotEmpty
                ? _searchWafct
                : null,
          );
        }
        final food = foods[i];
        final alreadyAdded = _items.any((item) => item.food.id == food.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.of(context).surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: alreadyAdded
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.of(context).divider),
            boxShadow: [
              BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _showAddQuantityDialog(food),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: food.isLocal
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.of(context).divider,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        foodEmoji(food.name, category: food.category),
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Flexible(
                              child: Text(food.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                            ),
                            if (food.isCustom) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _t.custom,
                                  style: TextStyle(
                                      fontSize: 9,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ]),
                          const SizedBox(height: 2),
                          Text(
                            '${food.caloriesPer100g.toStringAsFixed(0)} kcal/100g'
                            '  ·  ${food.category}',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary),
                          ),
                          if (food.description.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                food.description,
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.of(context).textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ]),
                  ),
                  const SizedBox(width: 8),
                  alreadyAdded
                      ? Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color:
                                AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.check_rounded,
                              color: AppColors.primary, size: 18),
                        )
                      : Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.add_rounded,
                              color: Colors.white, size: 18),
                        ),
                ]),
              ),
            ),
          ),
        )
            .animate(delay: Duration(milliseconds: 25 * i))
            .fade(duration: 200.ms)
            .slideX(begin: 0.04, end: 0);
      },
    );
  }

  Widget _buildSelectedItems() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        ..._items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.of(context).surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.of(context).divider),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      item.displayLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 9,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.food.name,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        Text(
                          '${item.food.caloriesForQty(item.grams).toStringAsFixed(0)} kcal',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500),
                        ),
                      ]),
                ),
                IconButton(
                  icon: Icon(Icons.edit_outlined,
                      size: 18, color: AppColors.of(context).textSecondary),
                  onPressed: () =>
                      _showAddQuantityDialog(item.food, existingIndex: i),
                ),
                IconButton(
                  icon: Icon(Icons.remove_circle_outline,
                      color: AppColors.red.withValues(alpha: 0.8),
                      size: 20),
                  onPressed: () => setState(() => _items.removeAt(i)),
                ),
              ]),
            ),
          )
              .animate(delay: Duration(milliseconds: 40 * i))
              .fade(duration: 280.ms)
              .slideX(begin: 0.04, end: 0);
        }),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _saving ? null : _save,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: _saving ? null : AppColors.primaryGradient,
              color: _saving ? AppColors.of(context).divider : null,
              borderRadius: BorderRadius.circular(16),
              boxShadow: _saving
                  ? []
                  : [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4)),
                    ],
            ),
            child: _saving
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary, strokeWidth: 2))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        '${_t.save} (${totalCalories.toStringAsFixed(0)} kcal)',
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
    );
  }

  void _showAddQuantityDialog(FoodModel food, {int? existingIndex}) {
    final existing = existingIndex != null ? _items[existingIndex] : null;
    QtyUnit selectedUnit = existing?.unit ?? QtyUnit.g;
    final ctrl = TextEditingController(
      text: (existing?.displayQty ?? food.typicalServingG).toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          // Category-aware gram presets or unit-specific presets
          final presets = selectedUnit == QtyUnit.g
              ? _portionPresets(food).map((v) => v.toDouble()).toList()
              : selectedUnit.presets();

          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Text(foodEmoji(food.name, category: food.category),
                      style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(food.name,
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 2),
                Text(
                  '${food.caloriesPer100g.toStringAsFixed(0)} kcal / 100 g',
                  style: TextStyle(
                      color: AppColors.of(context).textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.normal),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Quantity + unit selector ──────────────────────────────
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration:
                          InputDecoration(labelText: _t.quantity),
                      autofocus: true,
                      onChanged: (_) => setDlgState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<QtyUnit>(
                    value: selectedUnit,
                    underline: const SizedBox.shrink(),
                    items: QtyUnit.values
                        .map((u) => DropdownMenuItem(
                            value: u, child: Text(u.fullLabel,
                                style: TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (u) {
                      if (u == null) return;
                      setDlgState(() {
                        selectedUnit = u;
                        // Reset qty to a sensible default for the new unit
                        ctrl.text = u.presets().first.toStringAsFixed(
                            u.presets().first == u.presets().first.truncateToDouble() ? 0 : 1);
                      });
                    },
                  ),
                ]),
                const SizedBox(height: 10),
                // ── Quick presets ─────────────────────────────────────────
                Wrap(
                  spacing: 6,
                  children: presets.map((v) => GestureDetector(
                    onTap: () => setDlgState(() =>
                        ctrl.text = selectedUnit.format(v)),
                    child: Chip(
                      label: Text(
                          '${selectedUnit.format(v)} ${selectedUnit.label}',
                          style: TextStyle(fontSize: 11)),
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.08),
                      side: BorderSide(
                          color:
                              AppColors.primary.withValues(alpha: 0.3)),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 10),
                // ── Live macro preview ────────────────────────────────────
                Builder(builder: (_) {
                  final rawQty = double.tryParse(ctrl.text) ?? 0;
                  final grams = selectedUnit.toGrams(rawQty, food);
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '≈ ${food.caloriesForQty(grams).toStringAsFixed(0)} kcal\n'
                      'P: ${food.proteinsForQty(grams).toStringAsFixed(1)}g  '
                      'G: ${food.carbsForQty(grams).toStringAsFixed(1)}g  '
                      'L: ${food.fatsForQty(grams).toStringAsFixed(1)}g',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.6),
                    ),
                  );
                }),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(_t.cancel)),
              ElevatedButton(
                onPressed: () {
                  final q = double.tryParse(ctrl.text);
                  if (q == null || q <= 0) return;
                  setState(() {
                    if (existingIndex != null) {
                      _items[existingIndex].displayQty = q;
                      _items[existingIndex].unit = selectedUnit;
                    } else {
                      final idx =
                          _items.indexWhere((i) => i.food.id == food.id);
                      if (idx >= 0) {
                        _items[idx].displayQty = q;
                        _items[idx].unit = selectedUnit;
                      } else {
                        _items.add(_MealItem(
                            food: food,
                            displayQty: q,
                            unit: selectedUnit));
                      }
                    }
                  });
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 44)),
                child: Text(_t.add),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCreateCustomFoodDialog({String? initialName}) {
    final formKey     = GlobalKey<FormState>();
    final nameCtrl    = TextEditingController(text: initialName ?? '');
    final servingCtrl = TextEditingController(text: '');
    final categories  = [..._kCategories.whereType<String>(), 'Autre'];
    String category   = _selectedCategory ?? categories.first;
    bool saving       = false;
    bool manualMode   = false;

    // ── Manual-mode controllers ────────────────────────────────────────────
    final calCtrl  = TextEditingController();
    final protCtrl = TextEditingController(text: '0');
    final carbCtrl = TextEditingController(text: '0');
    final fatCtrl  = TextEditingController(text: '0');
    final fibCtrl  = TextEditingController(text: '0');

    // ── Ingredient list (ingredient-mode) ──────────────────────────────────
    final ingredients = <_IngredientEntry>[];

    // ── Macro helpers ──────────────────────────────────────────────────────
    double totalWeightG() =>
        ingredients.fold(0.0, (s, e) => s + e.grams);
    double totalCal()  =>
        ingredients.fold(0.0, (s, e) => s + e.food.caloriesForQty(e.grams));
    double totalProt() =>
        ingredients.fold(0.0, (s, e) => s + e.food.proteinsForQty(e.grams));
    double totalCarb() =>
        ingredients.fold(0.0, (s, e) => s + e.food.carbsForQty(e.grams));
    double totalFat()  =>
        ingredients.fold(0.0, (s, e) => s + e.food.fatsForQty(e.grams));
    double totalFib()  =>
        ingredients.fold(0.0, (s, e) => s + e.food.fiberPer100g * e.grams / 100);

    // Per-100g from ingredients (returns 0 if no ingredients yet)
    double per100g(double Function() total) {
      final w = totalWeightG();
      return w > 0 ? total() / w * 100 : 0;
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          // ── Ingredient picker sub-dialog ─────────────────────────────────
          void pickIngredient() {
            final allFoods =
                context.read<NutritionProvider>().searchResults;
            final ingSearchCtrl = TextEditingController();
            FoodModel? pendingFood;
            NutritionResult? pendingApi; // selected from Open Food Facts
            QtyUnit pendingUnit = QtyUnit.g;
            final ingQtyCtrl = TextEditingController(text: '100');
            List<FoodModel> filtered = List.of(allFoods);

            // ── Online lookup state ──────────────────────────────────────
            bool apiLoading = false;
            List<NutritionResult>? apiResults; // null = not searched yet
            bool wafctLoading = false;
            List<WafctIngredient>? wafctResults;
            bool showFallback = false;         // last-resort manual form
            final fbNameCtrl = TextEditingController();
            final fbCalCtrl  = TextEditingController();
            final fbProtCtrl = TextEditingController(text: '0');
            final fbCarbCtrl = TextEditingController(text: '0');
            final fbFatCtrl  = TextEditingController(text: '0');
            final fbFormKey  = GlobalKey<FormState>();

            showDialog(
              context: ctx,
              builder: (ictx) => StatefulBuilder(
                builder: (ictx, setIng) {
                  // ── Helpers ──────────────────────────────────────────────

                  // Qty+unit row reused in both selection screens
                  Widget qtyRow() => Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ingQtyCtrl,
                          keyboardType: const TextInputType
                              .numberWithOptions(decimal: true),
                          decoration:
                              InputDecoration(labelText: _t.quantity),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<QtyUnit>(
                        value: pendingUnit,
                        underline: const SizedBox.shrink(),
                        items: QtyUnit.values
                            .map((u) => DropdownMenuItem(
                                value: u,
                                child: Text(u.fullLabel,
                                    style: TextStyle(fontSize: 12))))
                            .toList(),
                        onChanged: (u) =>
                            setIng(() => pendingUnit = u ?? pendingUnit),
                      ),
                    ],
                  );

                  // Macro chip row
                  Widget macroChip(String label, double val, String unit) =>
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color:
                                  AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Text('$label ${val.toStringAsFixed(1)}$unit',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      );

                  // ── Trigger online lookup ────────────────────────────────
                  Future<void> doOnlineSearch() async {
                    setIng(() {
                      apiLoading = true;
                      apiResults = null;
                      showFallback = false;
                    });
                    final results = await NutritionLookupService.search(
                        ingSearchCtrl.text.trim());
                    setIng(() {
                      apiLoading = false;
                      apiResults = results;
                      if (results.isEmpty) showFallback = true;
                    });
                  }

                  // ── Trigger WAFCT local search ───────────────────────────
                  Future<void> doWafctSearch() async {
                    setIng(() {
                      wafctLoading = true;
                      wafctResults = null;
                      apiResults   = null;
                      showFallback = false;
                    });
                    await WafctService.instance.loadIfNeeded();
                    final results = WafctService.instance
                        .search(ingSearchCtrl.text.trim());
                    setIng(() {
                      wafctLoading = false;
                      wafctResults = results;
                      if (results.isEmpty) showFallback = true;
                    });
                  }

                  // ── Confirm: add ingredient to recipe ────────────────────
                  Future<void> confirmAdd() async {
                    final q = double.tryParse(ingQtyCtrl.text) ?? 0;
                    if (q <= 0) return;

                    FoodModel food;

                    if (pendingFood != null) {
                      // From local catalog — use as-is
                      food = pendingFood!;
                    } else if (pendingApi != null) {
                      // From Open Food Facts — save to user's custom_foods
                      final saved = await context
                          .read<NutritionProvider>()
                          .createCustomFood(pendingApi!.toFoodModel());
                      food = saved ?? pendingApi!.toFoodModel();
                    } else if (showFallback) {
                      // Last-resort manual entry
                      if (!fbFormKey.currentState!.validate()) return;
                      final manual = FoodModel(
                        id: '',
                        name: fbNameCtrl.text.trim(),
                        category: 'Autre',
                        caloriesPer100g:
                            double.tryParse(fbCalCtrl.text) ?? 0,
                        proteinsPer100g:
                            double.tryParse(fbProtCtrl.text) ?? 0,
                        carbsPer100g:
                            double.tryParse(fbCarbCtrl.text) ?? 0,
                        fatsPer100g:
                            double.tryParse(fbFatCtrl.text) ?? 0,
                        fiberPer100g: 0,
                        isLocal: false,
                        description: '',
                        typicalServingG: 100,
                      );
                      final saved = await context
                          .read<NutritionProvider>()
                          .createCustomFood(manual);
                      food = saved ?? manual;
                    } else {
                      return;
                    }

                    setDlg(() => ingredients.add(
                        _IngredientEntry(
                            food: food,
                            displayQty: q,
                            unit: pendingUnit)));
                    if (ictx.mounted) Navigator.pop(ictx);
                  }

                  // ── Determine title & back-button ────────────────────────
                  final bool hasPending =
                      pendingFood != null || pendingApi != null;
                  final bool showBack =
                      hasPending || apiResults != null ||
                      wafctResults != null || showFallback;

                  // ── Build content ────────────────────────────────────────
                  Widget content;

                  if (hasPending) {
                    // ── Selected food: show name + macros + qty entry ──────
                    final name = pendingFood?.name ?? pendingApi!.name;
                    final cal  = pendingFood?.caloriesPer100g ??
                        pendingApi!.caloriesPer100g;
                    final prot = pendingFood?.proteinsPer100g ??
                        pendingApi!.proteinsPer100g;
                    final carb = pendingFood?.carbsPer100g ??
                        pendingApi!.carbsPer100g;
                    final fat  = pendingFood?.fatsPer100g ??
                        pendingApi!.fatsPer100g;
                    final cat  = pendingFood?.category ?? 'Autre';

                    content = Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(foodEmoji(name, category: cat),
                              style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(name,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          macroChip('Énergie', cal, ' kcal'),
                          macroChip('P', prot, 'g'),
                          macroChip('G', carb, 'g'),
                          macroChip('L', fat, 'g'),
                        ]),
                        const SizedBox(height: 12),
                        qtyRow(),
                      ],
                    );
                  } else if (apiLoading || wafctLoading) {
                    // ── Spinner while searching online or WAFCT ────────────
                    content = SizedBox(
                      height: 120,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                                color: AppColors.primary),
                            const SizedBox(height: 12),
                            Text(_t.lookingUp,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.of(context).textSecondary)),
                          ],
                        ),
                      ),
                    );
                  } else if (showFallback) {
                    // ── Last resort: API found nothing, ask user to fill in ─
                    content = Form(
                      key: fbFormKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_t.notFoundAnywhere,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.of(context).textSecondary)),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: fbNameCtrl
                              ..text = fbNameCtrl.text.isEmpty
                                  ? ingSearchCtrl.text.trim()
                                  : fbNameCtrl.text,
                            decoration: InputDecoration(labelText: _t.name),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? _t.fieldRequired
                                    : null,
                          ),
                          const SizedBox(height: 8),
                          Text(_t.per100gHint,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.of(context).textSecondary)),
                          const SizedBox(height: 6),
                          Row(children: [
                            Expanded(
                              child: TextFormField(
                                controller: fbCalCtrl,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                    labelText: _t.calories,
                                    suffixText: 'kcal'),
                                validator: (v) =>
                                    double.tryParse(v ?? '') == null
                                        ? _t.fieldRequired
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: fbProtCtrl,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                    labelText: _t.proteins, suffixText: 'g'),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                              child: TextFormField(
                                controller: fbCarbCtrl,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                    labelText: _t.carbs, suffixText: 'g'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: fbFatCtrl,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                    labelText: _t.fats, suffixText: 'g'),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          qtyRow(),
                        ],
                      ),
                    );
                  } else if (wafctResults != null) {
                    // ── WAFCT 2019 local database results ──────────────────
                    content = Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Base WAFCT 2019',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary,
                                fontStyle: FontStyle.italic)),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 220,
                          child: wafctResults!.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(_t.noFoodFound,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.of(context).textSecondary)),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: doOnlineSearch,
                                        icon: Icon(
                                            Icons.travel_explore_rounded),
                                        label: Text(_t.searchOnline),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: wafctResults!.length + 1,
                                  itemBuilder: (_, i) {
                                    if (i == wafctResults!.length) {
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                            Icons.travel_explore_rounded,
                                            color: AppColors.primary,
                                            size: 20),
                                        title: Text(_t.searchOnline,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: AppColors.primary)),
                                        onTap: ingSearchCtrl.text
                                                .trim()
                                                .isNotEmpty
                                            ? doOnlineSearch
                                            : null,
                                      );
                                    }
                                    final w = wafctResults![i];
                                    return ListTile(
                                      dense: true,
                                      leading: Text(
                                          foodEmoji(w.displayName,
                                              category: w.foodGroupFr),
                                          style: TextStyle(fontSize: 20)),
                                      title: Text(w.displayName,
                                          style:
                                              TextStyle(fontSize: 13)),
                                      subtitle: Text(
                                        '${w.energyKcal.toStringAsFixed(0)} kcal/100g'
                                        '  ·  ${w.foodGroupFr}',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                      onTap: () => setIng(
                                          () => pendingApi =
                                              w.toNutritionResult()),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  } else if (apiResults != null) {
                    // ── Online results from Open Food Facts ────────────────
                    content = Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t.onlineResults,
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary,
                                fontStyle: FontStyle.italic)),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 220,
                          child: ListView.builder(
                            itemCount: apiResults!.length,
                            itemBuilder: (_, i) {
                              final r = apiResults![i];
                              return ListTile(
                                dense: true,
                                leading: Text(
                                    foodEmoji(r.name, category: 'Autre'),
                                    style: TextStyle(fontSize: 20)),
                                title: Text(r.name,
                                    style: TextStyle(fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                subtitle: Text(
                                  '${r.caloriesPer100g.toStringAsFixed(0)} kcal'
                                  '  P:${r.proteinsPer100g.toStringAsFixed(1)}g'
                                  '  G:${r.carbsPer100g.toStringAsFixed(1)}g'
                                  '  L:${r.fatsPer100g.toStringAsFixed(1)}g',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.of(context).textSecondary),
                                ),
                                onTap: () =>
                                    setIng(() => pendingApi = r),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  } else {
                    // ── Default: local catalog search ──────────────────────
                    content = Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: ingSearchCtrl,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: _t.searchHint,
                            prefixIcon: Icon(Icons.search_rounded,
                                color: AppColors.primary),
                          ),
                          onChanged: (q) => setIng(() {
                            final n = _normalize(q.toLowerCase());
                            filtered = allFoods
                                .where((f) =>
                                    _normalize(f.name.toLowerCase())
                                        .contains(n))
                                .toList();
                            pendingFood = null;
                            apiResults  = null;
                          }),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 200,
                          child: filtered.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(_t.noFoodFound,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  AppColors.of(context).textSecondary)),
                                      const SizedBox(height: 10),
                                      ElevatedButton.icon(
                                        onPressed: ingSearchCtrl.text
                                                .trim()
                                                .isNotEmpty
                                            ? doWafctSearch
                                            : null,
                                        icon: Icon(
                                            Icons.local_library_outlined),
                                        label: const Text('Base WAFCT 2019'),
                                      ),
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        onPressed: ingSearchCtrl.text
                                                .trim()
                                                .isNotEmpty
                                            ? doOnlineSearch
                                            : null,
                                        icon: Icon(
                                            Icons.travel_explore_rounded),
                                        label: Text(_t.searchOnline),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: filtered.length + 2,
                                  itemBuilder: (_, i) {
                                    // Footer: WAFCT then online
                                    if (i == filtered.length) {
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                            Icons.local_library_outlined,
                                            color: AppColors.primary,
                                            size: 20),
                                        title: const Text('Base WAFCT 2019',
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: AppColors.primary)),
                                        onTap: ingSearchCtrl.text
                                                .trim()
                                                .isNotEmpty
                                            ? doWafctSearch
                                            : null,
                                      );
                                    }
                                    if (i == filtered.length + 1) {
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                            Icons.travel_explore_rounded,
                                            color: AppColors.primary,
                                            size: 20),
                                        title: Text(_t.searchOnline,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: AppColors.primary)),
                                        onTap: ingSearchCtrl.text
                                                .trim()
                                                .isNotEmpty
                                            ? doOnlineSearch
                                            : null,
                                      );
                                    }
                                    final f = filtered[i];
                                    return ListTile(
                                      dense: true,
                                      leading: Text(
                                          foodEmoji(f.name,
                                              category: f.category),
                                          style: TextStyle(
                                              fontSize: 20)),
                                      title: Text(f.name,
                                          style:
                                              TextStyle(fontSize: 13)),
                                      subtitle: Text(
                                          '${f.caloriesPer100g.toStringAsFixed(0)} kcal/100g',
                                          style: TextStyle(
                                              fontSize: 11)),
                                      onTap: () =>
                                          setIng(() => pendingFood = f),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  }

                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    title: Row(children: [
                      if (showBack)
                        IconButton(
                          icon: Icon(Icons.arrow_back_rounded,
                              size: 20),
                          padding: EdgeInsets.zero,
                          onPressed: () => setIng(() {
                            pendingFood  = null;
                            pendingApi   = null;
                            apiResults   = null;
                            wafctResults = null;
                            showFallback = false;
                          }),
                        ),
                      Expanded(
                        child: Text(_t.addIngredient,
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    content: SizedBox(
                      width: double.maxFinite,
                      child: SingleChildScrollView(child: content),
                    ),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ictx),
                          child: Text(_t.cancel)),
                      if (hasPending || showFallback)
                        ElevatedButton(
                          onPressed: confirmAdd,
                          style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 40)),
                          child: Text(_t.add),
                        ),
                    ],
                  );
                },
              ),
            );
          }

          // ── Build dialog content ─────────────────────────────────────────
          final hasIngredients = ingredients.isNotEmpty;
          final weightG = totalWeightG();

          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: Text(_t.newCustomFoodTitle,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            content: Form(
              key: formKey,
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Name + category ──────────────────────────────────
                      TextFormField(
                        controller: nameCtrl,
                        autofocus: true,
                        decoration: InputDecoration(labelText: _t.name),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? _t.fieldRequired
                            : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration:
                            InputDecoration(labelText: _t.categoryLabel),
                        items: categories
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) =>
                            setDlg(() => category = v ?? category),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: servingCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                            labelText: _t.yieldLabel, suffixText: 'g',
                            hintText: hasIngredients
                                ? weightG.toStringAsFixed(0)
                                : null),
                      ),
                      const SizedBox(height: 14),
                      // ── Mode toggle ──────────────────────────────────────
                      Row(children: [
                        Expanded(
                          child: Text(
                            manualMode
                                ? _t.ingredientModeHint
                                : _t.manualModeHint,
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              setDlg(() => manualMode = !manualMode),
                          child: Text(manualMode
                              ? _t.useIngredients
                              : _t.enterManually),
                        ),
                      ]),
                      const Divider(height: 8),
                      const SizedBox(height: 4),

                      if (!manualMode) ...[
                        // ── Ingredient list ──────────────────────────────
                        if (ingredients.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(_t.noIngredientsYet,
                                style: TextStyle(
                                    color: AppColors.of(context).textSecondary,
                                    fontSize: 12)),
                          )
                        else ...[
                          ...ingredients.asMap().entries.map((e) {
                            final ing = e.value;
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Text(
                                  foodEmoji(ing.food.name,
                                      category: ing.food.category),
                                  style: TextStyle(fontSize: 20)),
                              title: Text(ing.food.name,
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${ing.unit.format(ing.displayQty)} ${ing.unit.label}'
                                ' · ${ing.food.caloriesForQty(ing.grams).toStringAsFixed(0)} kcal',
                                style: TextStyle(fontSize: 11),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                    Icons.remove_circle_outline,
                                    color: AppColors.red
                                        .withValues(alpha: 0.8),
                                    size: 20),
                                onPressed: () => setDlg(
                                    () => ingredients.removeAt(e.key)),
                              ),
                            );
                          }),
                          // ── Macro preview from ingredients ─────────────
                          Container(
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_t.per100gHint}\n'
                              '${_t.calories}: ${per100g(totalCal).toStringAsFixed(0)} kcal  '
                              '${_t.proteins}: ${per100g(totalProt).toStringAsFixed(1)}g\n'
                              '${_t.carbs}: ${per100g(totalCarb).toStringAsFixed(1)}g  '
                              '${_t.fats}: ${per100g(totalFat).toStringAsFixed(1)}g',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  height: 1.6),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: pickIngredient,
                          icon: Icon(Icons.add_rounded),
                          label: Text(_t.addIngredient),
                        ),
                      ] else ...[
                        // ── Manual nutrition entry ────────────────────────
                        Text(_t.per100gHint,
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.of(context).textSecondary)),
                        const SizedBox(height: 6),
                        Row(children: [
                          Expanded(
                            child: TextFormField(
                              controller: calCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                  labelText: _t.calories, suffixText: 'kcal'),
                              validator: (v) =>
                                  double.tryParse(v ?? '') == null
                                      ? _t.fieldRequired
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: protCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                  labelText: _t.proteins, suffixText: 'g'),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: TextFormField(
                              controller: carbCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                  labelText: _t.carbs, suffixText: 'g'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: fatCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                  labelText: _t.fats, suffixText: 'g'),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: fibCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                          decoration: InputDecoration(
                              labelText: 'Fibres', suffixText: 'g'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: saving ? null : () => Navigator.pop(ctx),
                  child: Text(_t.cancel)),
              ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        // Validate: name required; if manual mode, calories required
                        if (!formKey.currentState!.validate()) return;
                        if (!manualMode && ingredients.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text(_t.addAtLeastOneIngredient)));
                          return;
                        }
                        setDlg(() => saving = true);

                        final double cal100, prot100, carb100, fat100, fib100;
                        final double serving;
                        if (manualMode) {
                          cal100  = double.tryParse(calCtrl.text) ?? 0;
                          prot100 = double.tryParse(protCtrl.text) ?? 0;
                          carb100 = double.tryParse(carbCtrl.text) ?? 0;
                          fat100  = double.tryParse(fatCtrl.text) ?? 0;
                          fib100  = double.tryParse(fibCtrl.text) ?? 0;
                          serving = double.tryParse(servingCtrl.text) ?? 100;
                        } else {
                          cal100  = per100g(totalCal);
                          prot100 = per100g(totalProt);
                          carb100 = per100g(totalCarb);
                          fat100  = per100g(totalFat);
                          fib100  = per100g(totalFib);
                          serving = double.tryParse(servingCtrl.text) ??
                              totalWeightG();
                        }

                        final food = FoodModel(
                          id: '',
                          name: nameCtrl.text.trim(),
                          category: category,
                          caloriesPer100g: cal100,
                          proteinsPer100g: prot100,
                          carbsPer100g:    carb100,
                          fatsPer100g:     fat100,
                          fiberPer100g:    fib100,
                          isLocal: false,
                          description: '',
                          typicalServingG: serving > 0 ? serving : 100,
                        );
                        final created = await context
                            .read<NutritionProvider>()
                            .createCustomFood(food);
                        if (!mounted) return;
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (created != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(_t.customFoodSaved)));
                          _showAddQuantityDialog(created);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(context
                                          .read<NutritionProvider>()
                                          .searchError ??
                                      _t.saveError)));
                        }
                      },
                style:
                    ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_t.add),
              ),
            ],
          );
        },
      ),
    );
  }

  List<int> _portionPresets(FoodModel food) {
    final cat = food.category;
    if (cat == 'Plats camerounais') return [200, 300, 400, 500];
    if (cat == 'Féculents locaux') return [150, 250, 350];
    if (cat == 'Protéines locales' || cat == 'Protéines') return [100, 150, 200];
    if (cat == 'Légumes locaux' || cat == 'Légumes') return [80, 150, 200];
    if (cat == 'Fruits locaux' || cat == 'Fruits') return [100, 150, 200];
    if (cat == 'Petit-déjeuner') return [150, 250, 350];
    if (cat == 'Boissons') return [150, 250, 350];
    if (cat == 'Céréales') return [150, 200, 300];
    if (cat == 'Matières grasses') return [5, 10, 15];
    return [100, 200, 300];
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _SummaryItem(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: 10, color: AppColors.of(context).textSecondary)),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: AppColors.of(context).divider);
  }
}
