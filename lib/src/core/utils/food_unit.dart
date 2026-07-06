import '../models/food_model.dart';

/// Units a user can pick when entering a food quantity.
/// [toGrams] always converts to grams for macro computation.
enum QtyUnit { g, mL, L, portion, piece, tbsp, tsp, cup }

extension QtyUnitX on QtyUnit {
  /// Short label shown next to the quantity field and in the meal item badge.
  String get label => switch (this) {
    QtyUnit.g       => 'g',
    QtyUnit.mL      => 'mL',
    QtyUnit.L       => 'L',
    QtyUnit.portion => 'portion',
    QtyUnit.piece   => 'pièce',
    QtyUnit.tbsp    => 'c.s.',
    QtyUnit.tsp     => 'c.c.',
    QtyUnit.cup     => 'tasse',
  };

  /// Long label shown in the dropdown picker.
  String get fullLabel => switch (this) {
    QtyUnit.g       => 'Grammes (g)',
    QtyUnit.mL      => 'Millilitres (mL)',
    QtyUnit.L       => 'Litres (L)',
    QtyUnit.portion => 'Portion',
    QtyUnit.piece   => 'Pièce',
    QtyUnit.tbsp    => 'Cuillère à soupe (~15 g)',
    QtyUnit.tsp     => 'Cuillère à café (~5 g)',
    QtyUnit.cup     => 'Tasse (~240 mL)',
  };

  /// Convert a quantity in this unit to grams for macro computation.
  /// For portion and piece the food's [typicalServingG] is used as the
  /// per-unit weight (reasonable default; override via the serving field).
  double toGrams(double qty, FoodModel food) => switch (this) {
    QtyUnit.g       => qty,
    QtyUnit.mL      => qty,          // 1 mL ≈ 1 g (water density)
    QtyUnit.L       => qty * 1000,
    QtyUnit.portion => qty * food.typicalServingG,
    QtyUnit.piece   => qty * food.typicalServingG,
    QtyUnit.tbsp    => qty * 15,
    QtyUnit.tsp     => qty * 5,
    QtyUnit.cup     => qty * 240,
  };

  /// Suggested quick-pick values for this unit (non-g units only).
  /// For grams the page uses the category-aware [_portionPresets] method.
  List<double> presets() => switch (this) {
    QtyUnit.g       => [50, 100, 150, 200, 250],
    QtyUnit.mL      => [100, 150, 200, 250, 500],
    QtyUnit.L       => [0.25, 0.5, 1.0, 1.5],
    QtyUnit.portion => [0.5, 1.0, 1.5, 2.0],
    QtyUnit.piece   => [1.0, 2.0, 3.0],
    QtyUnit.tbsp    => [1.0, 2.0, 3.0, 4.0],
    QtyUnit.tsp     => [1.0, 2.0, 3.0, 5.0],
    QtyUnit.cup     => [0.5, 1.0, 1.5, 2.0],
  };

  /// Pretty-print a value in this unit (trim trailing .0).
  String format(double v) =>
      v == v.truncateToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
