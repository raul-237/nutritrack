import 'package:flutter/material.dart';
import '../models/food_model.dart';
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

// ── Internal localisation helper ──────────────────────────────────────────────

class _L {
  final String c; // language code
  const _L(this.c);

  // fr · en · es · de · zh · ar · it · pt
  String _s(String fr, String en, String es, String de,
      String zh, String ar, String it, String pt) =>
      switch (c) {
        'en' => en, 'es' => es, 'de' => de,
        'zh' => zh, 'ar' => ar, 'it' => it, 'pt' => pt,
        _ => fr,
      };

  // ── Slot names ──────────────────────────────────────────────────────────────
  String get breakfast      => _s('Petit-déjeuner',      'Breakfast',            'Desayuno',              'Frühstück',            '早餐',    'الإفطار',           'Colazione',              'Café da manhã');
  String get morningSnack   => _s('Collation matin',     'Morning snack',        'Merienda mañana',       'Vormittagssnack',      '早间点心', 'وجبة الصباح',       'Spuntino mattino',       'Lanche da manhã');
  String get lunch          => _s('Déjeuner',            'Lunch',                'Almuerzo',              'Mittagessen',          '午餐',    'الغداء',            'Pranzo',                 'Almoço');
  String get afternoonSnack => _s('Collation après-midi','Afternoon snack',      'Merienda tarde',        'Nachmittagssnack',     '下午点心', 'وجبة العصر',        'Spuntino pomeriggio',    'Lanche da tarde');
  String get dinner         => _s('Dîner',               'Dinner',               'Cena',                  'Abendessen',           '晚餐',    'العشاء',            'Cena',                   'Jantar');

  // ── Morning snack tip ───────────────────────────────────────────────────────
  String get morningSnackTip => _s(
    "Une légère collation pour tenir jusqu'au déjeuner.",
    'A light snack to keep you going until lunch.',
    'Un snack ligero para llegar al almuerzo.',
    'Ein leichter Snack, um bis zum Mittagessen durchzuhalten.',
    '一份轻食，让你撑到午餐。',
    'وجبة خفيفة للحفاظ على نشاطك حتى الغداء.',
    'Uno spuntino leggero per arrivare al pranzo.',
    'Um lanche leve para aguentar até o almoço.',
  );

  // ── Afternoon snack tip ─────────────────────────────────────────────────────
  String get afternoonSnackTip => _s(
    'Évitez les sucreries — préférez un fruit local.',
    'Avoid sweets — choose a local fruit instead.',
    'Evita los dulces — prefiere una fruta local.',
    'Süßigkeiten meiden — lieber eine lokale Frucht.',
    '避免甜食——选择一种当地水果。',
    'تجنب الحلويات — اختر فاكهة محلية.',
    'Evita i dolci — preferisci un frutto locale.',
    'Evite doces — prefira uma fruta local.',
  );

  // ── Breakfast tips ──────────────────────────────────────────────────────────
  String breakfastTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return _s(
          "Un petit-déjeuner riche en protéines (œuf, haricots) coupe la faim jusqu'au déjeuner.",
          'A protein-rich breakfast (egg, beans) keeps hunger at bay until lunch.',
          'Un desayuno rico en proteínas (huevo, frijoles) controla el hambre hasta el almuerzo.',
          'Ein proteinreiches Frühstück (Ei, Bohnen) stillt den Hunger bis zum Mittagessen.',
          '高蛋白早餐（鸡蛋、豆类）让你到午餐前不感到饥饿。',
          'الإفطار الغني بالبروتين (بيض، فاصوليا) يكبح الجوع حتى الغداء.',
          'Una colazione ricca di proteine (uovo, fagioli) controlla la fame fino a pranzo.',
          'Um café da manhã rico em proteínas (ovo, feijão) controla a fome até o almoço.',
        );
      case 'muscle_gain':
        return _s(
          "Ne sautez jamais le petit-déjeuner ! Ajoutez des arachides pour booster les protéines.",
          'Never skip breakfast! Add peanuts to boost your protein intake.',
          '¡Nunca te saltes el desayuno! Añade cacahuetes para aumentar las proteínas.',
          'Frühstück niemals auslassen! Erdnüsse hinzufügen, um Proteine zu steigern.',
          '绝不跳过早餐！加花生来增加蛋白质摄入。',
          'لا تتخط الإفطار أبداً! أضف الفول السوداني لتعزيز البروتين.',
          'Non saltare mai la colazione! Aggiungi arachidi per aumentare le proteine.',
          'Nunca pule o café da manhã! Adicione amendoins para aumentar as proteínas.',
        );
      default:
        return _s(
          "Un bon petit-déjeuner donne de l'énergie pour toute la matinée.",
          'A good breakfast gives you energy for the whole morning.',
          'Un buen desayuno te da energía para toda la mañana.',
          'Ein gutes Frühstück gibt dir Energie für den ganzen Morgen.',
          '一顿好的早餐让你精力充沛地度过整个上午。',
          'الإفطار الجيد يمنحك طاقة لكامل الصباح.',
          'Una buona colazione ti dà energia per tutta la mattina.',
          'Um bom café da manhã dá energia para toda a manhã.',
        );
    }
  }

  // ── Lunch tips ──────────────────────────────────────────────────────────────
  String lunchTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return _s(
          'Commencez par les légumes, puis les protéines, les féculents en dernier — vous mangerez moins.',
          'Start with vegetables, then proteins, starches last — you will eat less overall.',
          'Empieza con verduras, luego proteínas, almidones al final — comerás menos.',
          'Mit Gemüse beginnen, dann Proteine, Stärke zuletzt — du isst insgesamt weniger.',
          '先吃蔬菜，再吃蛋白质，最后吃淀粉——总体摄入会减少。',
          'ابدأ بالخضروات ثم البروتينات والنشويات أخيراً — ستأكل أقل.',
          'Inizia con le verdure, poi le proteine, i carboidrati per ultimi — mangerai meno.',
          'Comece com vegetais, depois proteínas, amidos por último — você comerá menos.',
        );
      case 'muscle_gain':
        return _s(
          "C'est le repas le plus important pour la masse musculaire : protéines + féculents locaux.",
          'This is the most important meal for muscle mass: proteins + local starches.',
          'Esta es la comida más importante para la masa muscular: proteínas + almidones locales.',
          'Dies ist die wichtigste Mahlzeit für den Muskelaufbau: Proteine + lokale Stärke.',
          '这是增肌最重要的一餐：蛋白质+当地淀粉食物。',
          'هذه أهم وجبة لبناء العضلات: بروتينات + نشويات محلية.',
          "Questo è il pasto più importante per la massa muscolare: proteine + amidi locali.",
          'Esta é a refeição mais importante para a massa muscular: proteínas + amidos locais.',
        );
      default:
        return _s(
          'Le déjeuner doit être le repas le plus copieux de la journée.',
          'Lunch should be the most substantial meal of the day.',
          'El almuerzo debe ser la comida más abundante del día.',
          'Das Mittagessen sollte die nahrhafteste Mahlzeit des Tages sein.',
          '午餐应该是一天中最丰盛的一餐。',
          'يجب أن يكون الغداء أكبر وجبة في اليوم.',
          'Il pranzo dovrebbe essere il pasto più abbondante della giornata.',
          'O almoço deve ser a refeição mais substancial do dia.',
        );
    }
  }

  // ── Dinner tips ─────────────────────────────────────────────────────────────
  String dinnerTip(String goal) {
    switch (goal) {
      case 'weight_loss':
        return _s(
          'Dîner léger, riche en légumes et protéines maigres. Évitez fufu et plantain frit le soir.',
          'Light dinner, rich in vegetables and lean proteins. Avoid fufu and fried plantain at night.',
          'Cena ligera, rica en verduras y proteínas magras. Evita fufu y plátano frito por la noche.',
          'Leichtes Abendessen, reich an Gemüse und mageren Proteinen. Fufu und gebratene Kochbanane abends meiden.',
          '清淡晚餐，富含蔬菜和瘦蛋白质。晚上避免吃富富和油炸大蕉。',
          'عشاء خفيف غني بالخضروات والبروتينات الخالية من الدهون. تجنب الفوفو والموز المقلي ليلاً.',
          'Cena leggera, ricca di verdure e proteine magre. Evita fufu e platano fritto la sera.',
          'Jantar leve, rico em vegetais e proteínas magras. Evite fufu e banana-da-terra frita à noite.',
        );
      case 'muscle_gain':
        return _s(
          'Un dîner riche en protéines favorise la récupération musculaire pendant le sommeil.',
          'A protein-rich dinner promotes muscle recovery during sleep.',
          'Una cena rica en proteínas favorece la recuperación muscular durante el sueño.',
          'Ein proteinreiches Abendessen fördert die Muskelregeneration im Schlaf.',
          '高蛋白晚餐有助于睡眠中的肌肉恢复。',
          'العشاء الغني بالبروتين يعزز التعافي العضلي أثناء النوم.',
          'Una cena ricca di proteine favorisce il recupero muscolare durante il sonno.',
          'Um jantar rico em proteínas favorece a recuperação muscular durante o sono.',
        );
      default:
        return _s(
          'Dînez au moins 2h avant de dormir pour une meilleure digestion.',
          'Have dinner at least 2 hours before sleeping for better digestion.',
          'Cena al menos 2 horas antes de dormir para una mejor digestión.',
          'Mindestens 2 Stunden vor dem Schlafen essen für bessere Verdauung.',
          '至少在睡前2小时吃晚餐，以助消化。',
          'تناول العشاء قبل النوم بساعتين على الأقل لهضم أفضل.',
          'Cena almeno 2 ore prima di dormire per una migliore digestione.',
          'Jante pelo menos 2 horas antes de dormir para melhor digestão.',
        );
    }
  }

  // ── Personal message ────────────────────────────────────────────────────────
  String personalMessage(String name, int cal, String goal) {
    switch (goal) {
      case 'weight_loss':
        return _s(
          'Bonjour $name ! Votre objectif est la perte de poids : $cal kcal/jour. Privilégiez les légumes locaux, les protéines maigres et réduisez les féculents.',
          'Hello $name! Your goal is weight loss: $cal kcal/day. Prioritize local vegetables, lean proteins, and reduce starches.',
          '¡Hola $name! Tu objetivo es perder peso: $cal kcal/día. Prioriza verduras locales, proteínas magras y reduce los almidones.',
          'Hallo $name! Ihr Ziel ist Gewichtsabnahme: $cal kcal/Tag. Priorisieren Sie lokales Gemüse, magere Proteine und reduzieren Sie Stärke.',
          '你好 $name！您的目标是减重：每天 $cal 千卡。优先选择本地蔬菜、瘦蛋白质，减少淀粉摄入。',
          'مرحباً $name! هدفك هو فقدان الوزن: $cal سعرة/يوم. اعتمد على الخضروات المحلية والبروتينات الخالية من الدهون وقلل النشويات.',
          'Ciao $name! Il tuo obiettivo è la perdita di peso: $cal kcal/giorno. Privilegia verdure locali, proteine magre e riduci i carboidrati.',
          'Olá $name! Seu objetivo é perder peso: $cal kcal/dia. Priorize vegetais locais, proteínas magras e reduza os amidos.',
        );
      case 'muscle_gain':
        return _s(
          'Bonjour $name ! Pour votre prise de masse, visez $cal kcal/jour. Mangez suffisamment de protéines à chaque repas et ne sautez aucun repas.',
          'Hello $name! For muscle gain, target $cal kcal/day. Eat enough protein at every meal and never skip a meal.',
          '¡Hola $name! Para ganar masa muscular, apunta a $cal kcal/día. Come suficiente proteína en cada comida y no te saltes ninguna.',
          'Hallo $name! Für den Muskelaufbau streben Sie $cal kcal/Tag an. Essen Sie bei jeder Mahlzeit genug Protein und lassen Sie keine Mahlzeit aus.',
          '你好 $name！为了增肌，目标是每天 $cal 千卡。每餐都要摄入足够的蛋白质，不要跳过任何一餐。',
          'مرحباً $name! لزيادة الكتلة العضلية، استهدف $cal سعرة/يوم. تناول كمية كافية من البروتين في كل وجبة ولا تتخط أي وجبة.',
          'Ciao $name! Per la crescita muscolare, punta a $cal kcal/giorno. Mangia abbastanza proteine a ogni pasto e non saltarne nessuno.',
          'Olá $name! Para ganhar massa muscular, mire em $cal kcal/dia. Coma proteínas suficientes em cada refeição e nunca pule uma.',
        );
      case 'rebalancing':
        return _s(
          "Bonjour $name ! Pour rééquilibrer votre alimentation, ciblez $cal kcal/jour en variant les plats camerounais traditionnels.",
          'Hello $name! To rebalance your diet, target $cal kcal/day by varying traditional Cameroonian dishes.',
          '¡Hola $name! Para reequilibrar tu alimentación, apunta a $cal kcal/día variando los platos cameruneses tradicionales.',
          'Hallo $name! Um Ihre Ernährung neu auszubalancieren, streben Sie $cal kcal/Tag an und variieren Sie traditionelle kamerunische Gerichte.',
          '你好 $name！为了均衡饮食，目标是每天 $cal 千卡，多样化选择喀麦隆传统菜肴。',
          'مرحباً $name! لإعادة توازن نظامك الغذائي، استهدف $cal سعرة/يوم مع تنويع الأطباق الكاميرونية التقليدية.',
          'Ciao $name! Per riequilibrare la tua alimentazione, punta a $cal kcal/giorno variando i piatti camerunesi tradizionali.',
          'Olá $name! Para reequilibrar sua alimentação, mire em $cal kcal/dia variando os pratos camaroneses tradicionais.',
        );
      default:
        return _s(
          'Bonjour $name ! Pour maintenir votre poids, visez $cal kcal/jour avec une alimentation variée et équilibrée.',
          'Hello $name! To maintain your weight, target $cal kcal/day with a varied and balanced diet.',
          '¡Hola $name! Para mantener tu peso, apunta a $cal kcal/día con una dieta variada y equilibrada.',
          'Hallo $name! Um Ihr Gewicht zu halten, streben Sie $cal kcal/Tag mit einer abwechslungsreichen und ausgewogenen Ernährung an.',
          '你好 $name！为了保持体重，目标是每天 $cal 千卡，饮食多样均衡。',
          'مرحباً $name! للحفاظ على وزنك، استهدف $cal سعرة/يوم مع نظام غذائي متنوع ومتوازن.',
          'Ciao $name! Per mantenere il tuo peso, punta a $cal kcal/giorno con una dieta varia ed equilibrata.',
          'Olá $name! Para manter seu peso, mire em $cal kcal/dia com uma dieta variada e equilibrada.',
        );
    }
  }

  // ── Snack option titles ─────────────────────────────────────────────────────
  String get localFruits     => _s('Fruits locaux',         'Local fruits',         'Frutas locales',         'Lokale Früchte',       '本地水果', 'فواكه محلية',    'Frutta locale',          'Frutas locais');
  String get mangoWater      => _s('Mangue + Eau',          'Mango + Water',        'Mango + Agua',           'Mango + Wasser',       '芒果+水',  'مانجو + ماء',   'Mango + Acqua',          'Manga + Água');
  String get peanutBanana    => _s('Arachides + Banane',    'Peanuts + Banana',     'Cacahuetes + Plátano',   'Erdnüsse + Banane',    '花生+香蕉', 'فول سوداني + موز','Arachidi + Banana',      'Amendoim + Banana');
  String get eggCoconut      => _s('Œuf dur + Noix de coco','Hard egg + Coconut',   'Huevo duro + Coco',      'Hartgekochtes Ei + Kokosnuss','煮鸡蛋+椰子','بيضة مسلوقة + جوز الهند','Uovo sodo + Cocco',    'Ovo cozido + Coco');
  String get localFruitSeason=> _s('Fruit local de saison', 'Seasonal local fruit', 'Fruta local de temporada','Saisonale lokale Frucht','时令本地水果','فاكهة محلية موسمية','Frutto locale di stagione','Fruta local da estação');
  String get guavaPeanuts    => _s('Goyave + Arachides',    'Guava + Peanuts',      'Guayaba + Cacahuetes',   'Guave + Erdnüsse',     '番石榴+花生','جوافة + فول سوداني','Guava + Arachidi',       'Goiaba + Amendoim');
  String get papayaPeanuts   => _s('Papaye + Arachides',    'Papaya + Peanuts',     'Papaya + Cacahuetes',    'Papaya + Erdnüsse',    '木瓜+花生', 'بابايا + فول سوداني','Papaia + Arachidi',    'Mamão + Amendoim');
  String get pineappleEgg    => _s('Ananas + Œuf dur',      'Pineapple + Hard egg', 'Piña + Huevo duro',      'Ananas + Hartgekochtes Ei','菠萝+煮鸡蛋','أناناس + بيضة مسلوقة','Ananas + Uovo sodo',  'Abacaxi + Ovo cozido');
}

// ── Service ───────────────────────────────────────────────────────────────────

class MealPlanService {

  static DayPlan generatePlan(UserModel user, {String langCode = 'fr'}) {
    final l    = _L(langCode);
    final cal  = (user.dailyCalories ?? 2000).round();
    final goal = user.goal ?? 'maintenance';
    final name = user.name.isNotEmpty ? user.name.split(' ').first : 'you';

    final breakfast = (cal * 0.25).round();
    final lunch     = (cal * 0.35).round();
    final dinner    = (cal * 0.30).round();
    final snack     = (cal * 0.05).round();

    return DayPlan(
      dailyCalories: cal,
      goal: goal,
      personalMessage: l.personalMessage(name, cal, goal),
      slots: [
        MealSlot(
          id: 'breakfast',
          name: l.breakfast,
          emoji: '🌅',
          defaultTime: const TimeOfDay(hour: 7, minute: 0),
          calorieTarget: breakfast,
          tip: l.breakfastTip(goal),
          options: _fitOptionsToTarget(
            _breakfastOptions(goal, breakfast),
            breakfast,
          ),
        ),
        MealSlot(
          id: 'morning_snack',
          name: l.morningSnack,
          emoji: '🍌',
          defaultTime: const TimeOfDay(hour: 10, minute: 0),
          calorieTarget: snack,
          tip: l.morningSnackTip,
          options: _fitOptionsToTarget(_snackOptions(goal, l), snack),
        ),
        MealSlot(
          id: 'lunch',
          name: l.lunch,
          emoji: '🍽',
          defaultTime: const TimeOfDay(hour: 13, minute: 0),
          calorieTarget: lunch,
          tip: l.lunchTip(goal),
          options: _fitOptionsToTarget(_lunchOptions(goal, lunch), lunch),
        ),
        MealSlot(
          id: 'afternoon_snack',
          name: l.afternoonSnack,
          emoji: '🥭',
          defaultTime: const TimeOfDay(hour: 16, minute: 30),
          calorieTarget: snack,
          tip: l.afternoonSnackTip,
          options: _fitOptionsToTarget(_snackOptions(goal, l), snack),
        ),
        MealSlot(
          id: 'dinner',
          name: l.dinner,
          emoji: '🌙',
          defaultTime: const TimeOfDay(hour: 19, minute: 30),
          calorieTarget: dinner,
          tip: l.dinnerTip(goal),
          options: _fitOptionsToTarget(_dinnerOptions(goal, dinner), dinner),
        ),
      ],
    );
  }

  // ── Breakfast options ──────────────────────────────────────────────────────

  /// Adjust suggested portions so each option stays close to the slot target.
  static List<MealOption> _fitOptionsToTarget(
    List<MealOption> options,
    int target,
  ) {
    if (target <= 0) return options;
    return options.map((option) => _scaleOption(option, target)).toList();
  }

  static MealOption _scaleOption(MealOption option, int target) {
    final sourceCalories = option.totalKcal > 0
        ? option.totalKcal
        : option.items.fold<int>(0, (sum, item) => sum + item.approxKcal);
    if (sourceCalories <= 0) return option;

    final factor = target / sourceCalories;
    final scaledItems = option.items.map((item) {
      if (item.approxKcal <= 0) return item;
      final quantity =
          (item.quantityG * factor).round().clamp(1, 999).toInt();
      final kcal = (item.approxKcal * factor).round().clamp(1, 9999).toInt();
      return FoodItem(item.name, quantity, kcal);
    }).toList();

    final total = scaledItems.fold<int>(0, (sum, item) => sum + item.approxKcal);
    return MealOption(
      title: option.title,
      items: scaledItems,
      totalKcal: total > 0 ? total : target,
    );
  }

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
              FoodItem('Njama-njama', 150, 82),
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Eau', 250, 0),
            ]),
          MealOption(title: 'Haricots rouges sautés',
            totalKcal: 340,
            items: [
              FoodItem('Haricots rouges sautés', 200, 270),
              FoodItem('Banane locale', 80, 71),
            ]),
        ];
      case 'muscle_gain':
        return [
          MealOption(title: 'Bouillie protéinée + Arachides',
            totalKcal: 710,
            items: [
              FoodItem('Bouillie de mil / sorgho', 350, 343),
              FoodItem('Omelette (2 œufs)', 120, 186),
              FoodItem('Arachides grillées', 30, 170),
            ]),
          MealOption(title: 'Haricots + Pain + Lait',
            totalKcal: 690,
            items: [
              FoodItem('Haricots rouges sautés', 250, 338),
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
              FoodItem('Haricots rouges sautés', 150, 202),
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
      default:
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
              FoodItem('Haricots rouges sautés', 200, 270),
              FoodItem('Pain blanc', 80, 212),
              FoodItem('Banane locale', 100, 89),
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
              FoodItem('Okok cuit', 200, 194),
              FoodItem('Tilapia grillé', 150, 192),
              FoodItem('Macabo bouilli', 200, 210),
            ]),
          MealOption(title: 'Sauce gombo + Plantain',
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
          MealOption(title: 'Poisson braisé + Macabo',
            totalKcal: 680,
            items: [
              FoodItem('Poisson braisé (tilapia entier)', 300, 420),
              FoodItem('Macabo bouilli', 200, 210),
              FoodItem('Tomates locales', 100, 18),
            ]),
        ];
      default:
        return [
          MealOption(title: 'Poulet DG + Riz blanc',
            totalKcal: 960,
            items: [
              FoodItem('Poulet DG', 350, 612),
              FoodItem('Riz blanc cuit', 200, 260),
              FoodItem('Jus de bissap (hibiscus)', 250, 112),
            ]),
          MealOption(title: 'Mbongo Tchobi + Fufu',
            totalKcal: 1025,
            items: [
              FoodItem('Mbongo Tchobi', 300, 465),
              FoodItem('Fufu de maïs', 200, 720),
            ]),
          MealOption(title: 'Kondré + Macabo',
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

  static List<MealOption> _snackOptions(String goal, _L l) {
    if (goal == 'weight_loss') {
      // Fruit + petite portion de protéines/lipides pour éviter un profil 100% glucides
      return [
        MealOption(title: l.papayaPeanuts,
          totalKcal: 178,
          items: [
            FoodItem('Papaye', 150, 65),
            FoodItem('Arachides grillées', 20, 113),
          ]),
        MealOption(title: l.pineappleEgg,
          totalKcal: 168,
          items: [
            FoodItem('Ananas', 150, 75),
            FoodItem('Œuf entier (dur)', 60, 93),
          ]),
      ];
    }
    if (goal == 'muscle_gain') {
      return [
        MealOption(title: l.peanutBanana,
          totalKcal: 259,
          items: [
            FoodItem('Arachides grillées', 30, 170),
            FoodItem('Banane locale', 100, 89),
          ]),
        MealOption(title: l.eggCoconut,
          totalKcal: 375,
          items: [
            FoodItem('Œuf entier (dur)', 60, 93),
            FoodItem('Noix de coco (chair fraîche)', 80, 283),
          ]),
      ];
    }
    return [
      MealOption(title: l.localFruitSeason,
        totalKcal: 100,
        items: [
          FoodItem('Mangue', 150, 90),
          FoodItem('Eau', 250, 0),
        ]),
      MealOption(title: l.guavaPeanuts,
        totalKcal: 227,
        items: [
          FoodItem('Goyave', 150, 102),
          FoodItem('Arachides grillées', 22, 125),
        ]),
    ];
  }

  // ── Dinner options ─────────────────────────────────────────────────────────

  static List<MealOption> _dinnerOptions(String goal, int target) {
    switch (goal) {
      case 'weight_loss':
        return [
          MealOption(title: 'Sauce gombo + Tilapia + Macabo',
            totalKcal: 530,
            items: [
              FoodItem('Sauce gombo au poisson', 200, 170),
              FoodItem('Tilapia grillé', 150, 192),
              FoodItem('Macabo bouilli', 150, 157),
            ]),
          MealOption(title: 'Okok + Crevettes + Taro',
            totalKcal: 510,
            items: [
              FoodItem('Okok cuit', 200, 194),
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
          MealOption(title: 'Poisson braisé + Fufu',
            totalKcal: 874,
            items: [
              FoodItem('Poisson braisé (tilapia entier)', 300, 420),
              FoodItem('Fufu de maïs', 150, 540),
              FoodItem('Njama-njama', 100, 55),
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
              FoodItem('Njama-njama', 150, 82),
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
      default:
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

  // ── Firestore food suggestions ─────────────────────────────────────────────

  static const _slotCategories = {
    'breakfast':       ['Petit-déjeuner', 'Fruits locaux', 'Laitiers', 'Boissons', 'Céréales'],
    'morning_snack':   ['Fruits locaux', 'Laitiers', 'Boissons'],
    'lunch':           ['Plats camerounais', 'Protéines locales', 'Féculents locaux', 'Légumes locaux', 'Protéines'],
    'afternoon_snack': ['Fruits locaux', 'Laitiers', 'Boissons', 'Céréales'],
    'dinner':          ['Plats camerounais', 'Protéines locales', 'Féculents locaux', 'Légumes locaux', 'Protéines'],
  };

  static List<FoodModel> suggestFoodsForSlot(
    List<FoodModel> all,
    String slotId, {
    int limit = 20,
  }) {
    final cats = _slotCategories[slotId] ?? [];
    final result = all
        .where((f) => cats.contains(f.category))
        .toList()
      ..sort((a, b) {
        final ia = cats.indexOf(a.category);
        final ib = cats.indexOf(b.category);
        if (ia != ib) return ia.compareTo(ib);
        return b.caloriesPer100g.compareTo(a.caloriesPer100g);
      });
    return result.take(limit).toList();
  }
}
