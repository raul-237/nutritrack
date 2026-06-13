import 'package:flutter/material.dart';
import '../models/user_model.dart';

// ── Data models ───────────────────────────────────────────────────────────────

class FoodItem {
  final String name;
  final int quantityG;
  final int approxKcal;

  const FoodItem(this.name, this.quantityG, this.approxKcal);
}

class MealOption {
  final String title;
  final List<FoodItem> items;
  final int totalKcal;

  const MealOption({required this.title, required this.items, required this.totalKcal});
}

class MealSlot {
  final String id;
  final String name;
  final String emoji;
  final TimeOfDay defaultTime;
  final int calorieTarget;
  final List<MealOption> options;
  final String tip;

  const MealSlot({
    required this.id,
    required this.name,
    required this.emoji,
    required this.defaultTime,
    required this.calorieTarget,
    required this.options,
    required this.tip,
  });
}

class DayPlan {
  final List<MealSlot> slots;
  final int dailyCalories;
  final String goal;
  final String personalMessage;

  const DayPlan({
    required this.slots,
    required this.dailyCalories,
    required this.goal,
    required this.personalMessage,
  });
}

// ── Service ───────────────────────────────────────────────────────────────────

class MealPlanService {

  static DayPlan generatePlan(UserModel user) {
    final cal   = (user.dailyCalories ?? 2000).round();
    final goal  = user.goal ?? 'maintenance';
    final name  = user.name.isNotEmpty ? user.name.split(' ').first : 'toi';

    // Calorie distribution per meal slot
    final breakfast = (cal * 0.25).round();
    final lunch     = (cal * 0.35).round();
    final dinner    = (cal * 0.30).round();
    final snack     = (cal * 0.05).round();

    return DayPlan(
      dailyCalories: cal,
      goal: goal,
      personalMessage: _personalMessage(name, cal, goal),
      slots: [
        MealSlot(
          id: 'breakfast',
          name: 'Petit-déjeuner',
          emoji: '🌅',
          defaultTime: const TimeOfDay(hour: 7, minute: 0),
          calorieTarget: breakfast,
          tip: _breakfastTip(goal),
          options: _breakfastOptions(goal, breakfast),
        ),
        MealSlot(
          id: 'morning_snack',
          name: 'Collation matin',
          emoji: '🍌',
          defaultTime: const TimeOfDay(hour: 10, minute: 0),
          calorieTarget: snack,
          tip: 'Une légère collation pour tenir jusqu\'au déjeuner.',
          options: _snackOptions(goal),
        ),
        MealSlot(
          id: 'lunch',
          name: 'Déjeuner',
          emoji: '🍽',
          defaultTime: const TimeOfDay(hour: 13, minute: 0),
          calorieTarget: lunch,
          tip: _lunchTip(goal),
          options: _lunchOptions(goal, lunch),
        ),
        MealSlot(
          id: 'afternoon_snack',
          name: 'Collation après-midi',
          emoji: '🥭',
          defaultTime: const TimeOfDay(hour: 16, minute: 30),
          calorieTarget: snack,
          tip: 'Évitez les sucreries — préférez un fruit local.',
          options: _snackOptions(goal),
        ),
        MealSlot(
          id: 'dinner',
          name: 'Dîner',
          emoji: '🌙',
          defaultTime: const TimeOfDay(hour: 19, minute: 30),
          calorieTarget: dinner,
          tip: _dinnerTip(goal),
          options: _dinnerOptions(goal, dinner),
        ),
      ],
    );
  }

  // ── Messages personnalisés ─────────────────────────────────────────────────

  static String _personalMessage(String name, int cal, String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Bonjour $name ! Votre objectif est la perte de poids : $cal kcal/jour. '
            'Privilégiez les légumes locaux, les protéines maigres et réduisez les féculents.';
      case 'muscle_gain':
        return 'Bonjour $name ! Pour votre prise de masse, visez $cal kcal/jour. '
            'Mangez suffisamment de protéines à chaque repas et ne sautez aucun repas.';
      case 'rebalancing':
        return 'Bonjour $name ! Pour rééquilibrer votre alimentation, '
            'ciblez $cal kcal/jour en variant les plats camerounais traditionnels.';
      default:
        return 'Bonjour $name ! Pour maintenir votre poids, '
            'visez $cal kcal/jour avec une alimentation variée et équilibrée.';
    }
  }

  // ── Tips ──────────────────────────────────────────────────────────────────

  static String _breakfastTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Un petit-déjeuner riche en protéines (œuf, haricots) coupe la faim jusqu\'au déjeuner.';
      case 'muscle_gain':
        return 'Ne sautez jamais le petit-déjeuner ! Ajoutez des arachides pour booster les protéines.';
      default:
        return 'Un bon petit-déjeuner donne de l\'énergie pour toute la matinée.';
    }
  }

  static String _lunchTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Commencez par les légumes, puis les protéines, les féculents en dernier — vous mangerez moins.';
      case 'muscle_gain':
        return 'C\'est le repas le plus important pour la masse musculaire : protéines + féculents locaux.';
      default:
        return 'Le déjeuner doit être le repas le plus copieux de la journée.';
    }
  }

  static String _dinnerTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Dîner léger, riche en légumes et protéines maigres. Évitez fufu et plantain frit le soir.';
      case 'muscle_gain':
        return 'Un dîner riche en protéines favorise la récupération musculaire pendant le sommeil.';
      default:
        return 'Dînez au moins 2h avant de dormir pour une meilleure digestion.';
    }
  }

  // ── Breakfast options ──────────────────────────────────────────────────────

  static List<MealOption> _breakfastOptions(String goal, int target) {
    switch (goal) {
      case 'weight_loss':
        return [
          MealOption(title: 'Bouillie légère + Œuf',
            totalKcal: 380,
            items: [
              FoodItem('Bouillie de maïs', 250, 238),
              FoodItem('Œuf entier (dur)', 60, 93),
              FoodItem('Jus de gingembre', 250, 88),
            ]),
          MealOption(title: 'Njama-njama + Omelette',
            totalKcal: 310,
            items: [
              FoodItem('Njama-njama (haricots verts africains)', 150, 82),
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Eau', 250, 0),
            ]),
          MealOption(title: 'Haricots rouges sautés',
            totalKcal: 340,
            items: [
              FoodItem('Haricots rouges sautés (petit-déj)', 200, 270),
              FoodItem('Banane (locale)', 80, 71),
            ]),
        ];
      case 'muscle_gain':
        return [
          MealOption(title: 'Bouillie protéinée + Arachides',
            totalKcal: 710,
            items: [
              FoodItem('Bouillie de mil / sorgho', 350, 343),
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Arachides grillées (cacahuètes)', 30, 170),
            ]),
          MealOption(title: 'Haricots + Pain + Lait',
            totalKcal: 690,
            items: [
              FoodItem('Haricots rouges sautés (petit-déj)', 250, 338),
              FoodItem('Pain blanc', 80, 212),
              FoodItem('Lait entier', 250, 153),
            ]),
          MealOption(title: 'Beignets haricots + Lait',
            totalKcal: 580,
            items: [
              FoodItem('Beignets de haricots (accra)', 150, 435),
              FoodItem('Lait entier', 200, 122),
            ]),
        ];
      case 'rebalancing':
        return [
          MealOption(title: 'Bouillie + Papaye + Lait',
            totalKcal: 450,
            items: [
              FoodItem('Bouillie de maïs', 250, 238),
              FoodItem('Papaye', 150, 65),
              FoodItem('Lait entier', 200, 122),
            ]),
          MealOption(title: 'Omelette + Haricots + Ananas',
            totalKcal: 420,
            items: [
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Haricots rouges sautés (petit-déj)', 150, 202),
              FoodItem('Ananas', 100, 50),
            ]),
          MealOption(title: 'Pain beurre + Œuf + Jus',
            totalKcal: 480,
            items: [
              FoodItem('Pain beurre (tartine)', 100, 340),
              FoodItem('Œuf entier (dur)', 60, 93),
              FoodItem('Jus de mangue naturel', 200, 110),
            ]),
        ];
      default: // maintenance
        return [
          MealOption(title: 'Bouillie + Œuf + Jus de mangue',
            totalKcal: 520,
            items: [
              FoodItem('Bouillie de maïs', 300, 285),
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Jus de mangue naturel', 200, 110),
            ]),
          MealOption(title: 'Beignets haricots + Bissap',
            totalKcal: 547,
            items: [
              FoodItem('Beignets de haricots (accra)', 150, 435),
              FoodItem('Jus de bissap (hibiscus)', 250, 112),
            ]),
          MealOption(title: 'Haricots + Pain + Banane',
            totalKcal: 571,
            items: [
              FoodItem('Haricots rouges sautés (petit-déj)', 200, 270),
              FoodItem('Pain blanc', 80, 212),
              FoodItem('Banane (locale)', 100, 89),
            ]),
        ];
    }
  }

  // ── Lunch options ──────────────────────────────────────────────────────────

  static List<MealOption> _lunchOptions(String goal, int target) {
    switch (goal) {
      case 'weight_loss':
        return [
          MealOption(title: 'Okok + Tilapia + Macabo',
            totalKcal: 596,
            items: [
              FoodItem('Okok cuit (feuilles de manioc)', 200, 194),
              FoodItem('Tilapia grillé', 150, 192),
              FoodItem('Macabo bouilli', 200, 210),
            ]),
          MealOption(title: 'Sauce gombo + Plantain bouilli',
            totalKcal: 498,
            items: [
              FoodItem('Sauce gombo au poisson', 250, 212),
              FoodItem('Plantain bouilli (vert)', 200, 244),
              FoodItem('Eau', 250, 0),
            ]),
          MealOption(title: 'Bouillon + Igname',
            totalKcal: 596,
            items: [
              FoodItem('Bouillon de bœuf local', 400, 360),
              FoodItem('Igname bouillie', 200, 236),
            ]),
        ];
      case 'muscle_gain':
        return [
          MealOption(title: 'Ndolé + Plantain + Poulet',
            totalKcal: 950,
            items: [
              FoodItem('Ndolé', 350, 648),
              FoodItem('Plantain bouilli (vert)', 200, 244),
              FoodItem('Poulet grillé (local)', 100, 170),
            ]),
          MealOption(title: 'Sauce arachides + Riz + Bœuf',
            totalKcal: 1045,
            items: [
              FoodItem('Sauce arachides au poulet', 300, 645),
              FoodItem('Riz blanc cuit', 200, 260),
              FoodItem('Bœuf bouilli (viande locale)', 80, 172),
            ]),
          MealOption(title: 'Ekwang + Viande de chèvre',
            totalKcal: 858,
            items: [
              FoodItem('Ekwang', 300, 690),
              FoodItem('Viande de chèvre grillée', 150, 215),
              FoodItem('Jus de bissap (hibiscus)', 250, 112),
            ]),
        ];
      case 'rebalancing':
        return [
          MealOption(title: 'Eru + Bâton de manioc',
            totalKcal: 750,
            items: [
              FoodItem('Eru (okok au waterleaf)', 300, 390),
              FoodItem('Bâton de manioc (miondo/bobolo)', 200, 360),
              FoodItem('Eau', 250, 0),
            ]),
          MealOption(title: 'Haricots piment + Plantain',
            totalKcal: 649,
            items: [
              FoodItem('Haricots en sauce piment', 300, 405),
              FoodItem('Plantain bouilli (vert)', 200, 244),
            ]),
          MealOption(title: 'Poisson braisé + Macabo + Tomates',
            totalKcal: 680,
            items: [
              FoodItem('Poisson braisé (tilapia entier)', 300, 420),
              FoodItem('Macabo bouilli', 200, 210),
              FoodItem('Tomates locales', 100, 18),
            ]),
        ];
      default: // maintenance
        return [
          MealOption(title: 'Poulet DG + Riz blanc',
            totalKcal: 960,
            items: [
              FoodItem('Poulet DG', 350, 612),
              FoodItem('Riz blanc cuit', 200, 260),
              FoodItem('Jus de bissap (hibiscus)', 250, 112),
            ]),
          MealOption(title: 'Mbongo Tchobi + Fufu de maïs',
            totalKcal: 1025,
            items: [
              FoodItem('Mbongo Tchobi', 300, 465),
              FoodItem('Fufu de maïs', 200, 720),
            ]),
          MealOption(title: 'Kondré + Macabo bouilli',
            totalKcal: 990,
            items: [
              FoodItem('Kondré (mouton-plantain)', 400, 780),
              FoodItem('Macabo bouilli', 200, 210),
              FoodItem('Eau', 250, 0),
            ]),
        ];
    }
  }

  // ── Snack options ──────────────────────────────────────────────────────────

  static List<MealOption> _snackOptions(String goal) {
    if (goal == 'weight_loss') {
      return [
        MealOption(title: 'Fruits locaux',
          totalKcal: 100,
          items: [
            FoodItem('Papaye', 200, 86),
            FoodItem('Eau', 250, 0),
          ]),
        MealOption(title: 'Mangue + Eau',
          totalKcal: 120,
          items: [
            FoodItem('Mangue', 200, 120),
            FoodItem('Eau', 250, 0),
          ]),
      ];
    }
    if (goal == 'muscle_gain') {
      return [
        MealOption(title: 'Arachides + Banane',
          totalKcal: 259,
          items: [
            FoodItem('Arachides grillées (cacahuètes)', 30, 170),
            FoodItem('Banane (locale)', 100, 89),
          ]),
        MealOption(title: 'Œuf dur + Noix de coco',
          totalKcal: 375,
          items: [
            FoodItem('Œuf entier (dur)', 60, 93),
            FoodItem('Noix de coco (chair fraîche)', 80, 283),
          ]),
      ];
    }
    return [
      MealOption(title: 'Fruit local de saison',
        totalKcal: 100,
        items: [
          FoodItem('Mangue', 150, 90),
          FoodItem('Eau', 250, 0),
        ]),
      MealOption(title: 'Goyave + Arachides',
        totalKcal: 227,
        items: [
          FoodItem('Goyave', 150, 102),
          FoodItem('Arachides grillées (cacahuètes)', 22, 125),
        ]),
    ];
  }

  // ── Dinner options ─────────────────────────────────────────────────────────

  static List<MealOption> _dinnerOptions(String goal, int target) {
    switch (goal) {
      case 'weight_loss':
        return [
          MealOption(title: 'Sauce gombo + Poisson + Macabo',
            totalKcal: 530,
            items: [
              FoodItem('Sauce gombo au poisson', 200, 170),
              FoodItem('Tilapia grillé', 150, 192),
              FoodItem('Macabo bouilli', 150, 157),
            ]),
          MealOption(title: 'Okok + Crevettes + Taro',
            totalKcal: 510,
            items: [
              FoodItem('Okok cuit (feuilles de manioc)', 200, 194),
              FoodItem('Crevettes fraîches cuites', 150, 148),
              FoodItem('Taro bouilli', 150, 168),
            ]),
          MealOption(title: 'Bouillon + Légumes',
            totalKcal: 490,
            items: [
              FoodItem('Bouillon de bœuf local', 400, 360),
              FoodItem('Chou cuit', 150, 37),
              FoodItem('Tomates locales', 100, 18),
              FoodItem('Igname bouillie', 80, 94),
            ]),
        ];
      case 'muscle_gain':
        return [
          MealOption(title: 'Eru + Bœuf + Manioc',
            totalKcal: 940,
            items: [
              FoodItem('Eru (okok au waterleaf)', 300, 390),
              FoodItem('Bœuf bouilli (viande locale)', 150, 323),
              FoodItem('Manioc bouilli', 150, 240),
            ]),
          MealOption(title: 'Ndolé + Poulet + Plantain',
            totalKcal: 1010,
            items: [
              FoodItem('Ndolé', 300, 555),
              FoodItem('Poulet grillé (local)', 150, 255),
              FoodItem('Plantain bouilli (vert)', 150, 183),
            ]),
          MealOption(title: 'Poisson braisé + Fufu + Légumes',
            totalKcal: 874,
            items: [
              FoodItem('Poisson braisé (tilapia entier)', 300, 420),
              FoodItem('Fufu de maïs', 150, 540),
              FoodItem('Njama-njama (haricots verts africains)', 100, 55),
            ]),
        ];
      case 'rebalancing':
        return [
          MealOption(title: 'Sauce tomate + Poisson + Igname',
            totalKcal: 682,
            items: [
              FoodItem('Sauce tomate locale', 200, 150),
              FoodItem('Capitaine (kongolo) grillé', 150, 188),
              FoodItem('Igname bouillie', 200, 236),
            ]),
          MealOption(title: 'Njama-njama + Machoiron + Plantain',
            totalKcal: 655,
            items: [
              FoodItem('Njama-njama (haricots verts africains)', 150, 82),
              FoodItem('Machoiron grillé', 150, 195),
              FoodItem('Plantain bouilli (vert)', 200, 244),
            ]),
          MealOption(title: 'Bouillon + Légumes + Riz',
            totalKcal: 630,
            items: [
              FoodItem('Bouillon de bœuf local', 300, 270),
              FoodItem('Chou cuit', 150, 37),
              FoodItem('Riz blanc cuit', 150, 195),
            ]),
        ];
      default: // maintenance
        return [
          MealOption(title: 'Mbanga soup + Bâton de manioc',
            totalKcal: 885,
            items: [
              FoodItem('Mbanga soup (soupe de palme)', 300, 525),
              FoodItem('Bâton de manioc (miondo/bobolo)', 200, 360),
            ]),
          MealOption(title: 'Sanga + Poisson fumé',
            totalKcal: 730,
            items: [
              FoodItem('Sanga (haricots-maïs)', 350, 507),
              FoodItem('Poisson fumé', 80, 224),
              FoodItem('Eau', 250, 0),
            ]),
          MealOption(title: 'Nkui + Plantain + Viande',
            totalKcal: 852,
            items: [
              FoodItem('Nkui', 300, 420),
              FoodItem('Plantain mûr cuit', 200, 280),
              FoodItem('Viande de chèvre grillée', 100, 143),
            ]),
        ];
    }
  }
}
