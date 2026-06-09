import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/models/food_model.dart';
import '../../core/providers/nutrition_provider.dart';

class _MealItem {
  final FoodModel food;
  double quantity;
  _MealItem({required this.food, this.quantity = 100});
}

class AddMealPage extends StatefulWidget {
  const AddMealPage({super.key});

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  String _mealType = 'lunch';
  final List<_MealItem> _items = [];
  final _searchCtrl = TextEditingController();
  bool _saving = false;

  double get _totalCalories =>
      _items.fold(0, (s, i) => s + i.food.caloriesForQty(i.quantity));
  double get _totalProteins =>
      _items.fold(0, (s, i) => s + i.food.proteinsForQty(i.quantity));
  double get _totalCarbs =>
      _items.fold(0, (s, i) => s + i.food.carbsForQty(i.quantity));
  double get _totalFats =>
      _items.fold(0, (s, i) => s + i.food.fatsForQty(i.quantity));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionProvider>().loadAllFoods();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
          const SnackBar(content: Text('Ajoutez au moins un aliment')));
      return;
    }
    setState(() => _saving = true);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final meal = await context.read<NutritionProvider>().saveMeal(
      mealType: _mealType,
      date: today,
      items: _items
          .map((i) => {'food_id': i.food.id, 'quantity_g': i.quantity})
          .toList(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (meal != null) {
      context.pushReplacement('$kRouteMealSummary?id=${meal.id}');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.read<NutritionProvider>().todayError ??
              'Erreur lors de l\'enregistrement')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Ajouter un repas'),
        flexibleSpace: Container(
          decoration:
              const BoxDecoration(gradient: AppColors.headerGradient),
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
                    : const Text('Enregistrer',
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
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildMealTypeSelector() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: kMealTypeLabels.entries.map((e) {
          final selected = _mealType == e.key;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => setState(() => _mealType = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color:
                          selected ? AppColors.primary : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_mealIcon(e.key),
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                          size: 16),
                      const SizedBox(height: 2),
                      Text(
                        e.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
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
        border:
            Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryItem(
              _totalCalories.toStringAsFixed(0), 'kcal', AppColors.primary),
          _VertDivider(),
          _SummaryItem(
              '${_totalProteins.toStringAsFixed(1)}g', 'Prot.', const Color(0xFF4A90D9)),
          _VertDivider(),
          _SummaryItem(
              '${_totalCarbs.toStringAsFixed(1)}g', 'Gluc.', AppColors.primaryLight),
          _VertDivider(),
          _SummaryItem(
              '${_totalFats.toStringAsFixed(1)}g', 'Lip.', AppColors.orange),
        ],
      ),
    ).animate().fade(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Rechercher un aliment...',
          prefixIcon:
              const Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchCtrl.clear();
                    context.read<NutritionProvider>().loadAllFoods();
                    setState(() {});
                  })
              : null,
          filled: true,
          fillColor: AppColors.surface,
        ),
        onChanged: (q) {
          setState(() {});
          if (q.isEmpty) {
            context.read<NutritionProvider>().loadAllFoods();
          } else if (q.length >= 2) {
            context.read<NutritionProvider>().searchFoods(q);
          }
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
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.wifi_off_rounded,
                    size: 32, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Text(nutrition.searchError!,
                  style:
                      const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => nutrition.loadAllFoods(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 44)),
              ),
            ]),
          );
        }

        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              if (_items.isNotEmpty)
                Container(
                  color: AppColors.surface,
                  child: const TabBar(
                    labelColor: AppColors.primary,
                    indicatorColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    tabs: [
                      Tab(text: 'Aliments'),
                      Tab(text: 'Mon repas'),
                    ],
                  ),
                ),
              Expanded(
                child: _items.isEmpty
                    ? _buildFoodList(nutrition)
                    : TabBarView(children: [
                        _buildFoodList(nutrition),
                        _buildSelectedItems(),
                      ]),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFoodList(NutritionProvider nutrition) {
    final foods = nutrition.searchResults;
    if (foods.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.textSecondary, size: 28),
          ),
          const SizedBox(height: 12),
          const Text('Aucun aliment trouvé',
              style: TextStyle(color: AppColors.textSecondary)),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: foods.length,
      itemBuilder: (ctx, i) {
        final food = foods[i];
        final alreadyAdded = _items.any((item) => item.food.id == food.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: alreadyAdded
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.divider),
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: food.isLocal
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.divider,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      food.isLocal
                          ? Icons.eco_outlined
                          : Icons.restaurant_outlined,
                      color: food.isLocal
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(food.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            '${food.caloriesPer100g.toStringAsFixed(0)} kcal/100g · ${food.category}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                          ),
                        ]),
                  ),
                  const SizedBox(width: 8),
                  alreadyAdded
                      ? Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color:
                                AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: AppColors.primary, size: 18),
                        )
                      : Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 18),
                        ),
                ]),
              ),
            ),
          ),
        )
            .animate(delay: Duration(milliseconds: 30 * i))
            .fade(duration: 250.ms)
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
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${item.quantity.toStringAsFixed(0)}g',
                      style: const TextStyle(
                          fontSize: 10,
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
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        Text(
                          '${item.food.caloriesForQty(item.quantity).toStringAsFixed(0)} kcal',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500),
                        ),
                      ]),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 18, color: AppColors.textSecondary),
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
              color: _saving ? AppColors.divider : null,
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
                      const Icon(Icons.check_circle_outline_rounded,
                          color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'Enregistrer (${_totalCalories.toStringAsFixed(0)} kcal)',
                        style: const TextStyle(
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
    final ctrl = TextEditingController(
      text: existingIndex != null
          ? _items[existingIndex].quantity.toStringAsFixed(0)
          : '100',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(food.name,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            Text(
              '${food.caloriesPer100g.toStringAsFixed(0)} kcal / 100g',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.normal),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Quantité',
                suffixText: 'g',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: ctrl,
              builder: (context, val, child) {
                final q = double.tryParse(val.text) ?? 0;
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '≈ ${(food.caloriesPer100g * q / 100).toStringAsFixed(0)} kcal\n'
                    'P: ${(food.proteinsPer100g * q / 100).toStringAsFixed(1)}g  '
                    'G: ${(food.carbsPer100g * q / 100).toStringAsFixed(1)}g  '
                    'L: ${(food.fatsPer100g * q / 100).toStringAsFixed(1)}g',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.6),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final q = double.tryParse(ctrl.text);
              if (q == null || q <= 0) return;
              setState(() {
                if (existingIndex != null) {
                  _items[existingIndex].quantity = q;
                } else {
                  final existing =
                      _items.indexWhere((i) => i.food.id == food.id);
                  if (existing >= 0) {
                    _items[existing].quantity = q;
                  } else {
                    _items.add(_MealItem(food: food, quantity: q));
                  }
                }
              });
              Navigator.pop(ctx);
            },
            style:
                ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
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
            style: const TextStyle(
                fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: AppColors.divider);
  }
}
