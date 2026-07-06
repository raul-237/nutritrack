import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'meal_plan_service.dart';

// ── Notification text localisation ───────────────────────────────────────────

class _NL {
  final String c;
  const _NL(this.c);

  String _s(String fr, String en, String es, String de,
      String zh, String ar, String it, String pt) =>
      switch (c) {
        'en' => en, 'es' => es, 'de' => de,
        'zh' => zh, 'ar' => ar, 'it' => it, 'pt' => pt,
        _ => fr,
      };

  // ── Slot names ───────────────────────────────────────────────────────────
  String get breakfastName      => _s('Petit-déjeuner',      'Breakfast',       'Desayuno',        'Frühstück',       '早餐',    'الإفطار',     'Colazione',         'Café da manhã');
  String get morningSnackName   => _s('Collation matin',     'Morning snack',   'Merienda mañana', 'Vormittagssnack', '早间点心', 'وجبة الصباح', 'Spuntino mattino',  'Lanche da manhã');
  String get lunchName          => _s('Déjeuner',            'Lunch',           'Almuerzo',        'Mittagessen',     '午餐',    'الغداء',      'Pranzo',            'Almoço');
  String get afternoonSnackName => _s('Collation après-midi','Afternoon snack', 'Merienda tarde',  'Nachmittagssnack','下午点心', 'وجبة العصر',  'Spuntino pomeriggio','Lanche da tarde');
  String get dinnerName         => _s('Dîner',               'Dinner',          'Cena',            'Abendessen',      '晚餐',    'العشاء',      'Cena',              'Jantar');

  // "X dans 30 min"
  String reminderTitle30(String emoji, String name) => _s(
    '$emoji $name dans 30 min',
    '$emoji $name in 30 min',
    '$emoji $name en 30 min',
    '$emoji $name in 30 Min.',
    '$emoji $name 还有30分钟',
    '$emoji $name بعد 30 دقيقة',
    '$emoji $name tra 30 min',
    '$emoji $name em 30 min',
  );

  // "C'est l'heure de votre X !"
  String mealTimeTitle(String emoji, String name) => _s(
    '$emoji C\'est l\'heure de votre ${name.toLowerCase()} !',
    '$emoji Time for your ${name.toLowerCase()}!',
    '$emoji ¡Es hora de tu ${name.toLowerCase()}!',
    '$emoji Zeit für Ihr ${name.toLowerCase()}!',
    '$emoji 是时候吃$name了！',
    '$emoji حان وقت ${name.toLowerCase()} !',
    '$emoji È l\'ora del tuo ${name.toLowerCase()}!',
    '$emoji Hora do seu ${name.toLowerCase()}!',
  );

  // Body for meal-time notification
  String get mealTimeBody => _s(
    'Profitez de ce moment pour bien vous nourrir. N\'oubliez pas d\'enregistrer votre repas.',
    'Take this moment to nourish yourself well. Don\'t forget to log your meal.',
    'Aprovecha este momento para nutrirse bien. No olvides registrar tu comida.',
    'Nutzen Sie diesen Moment um sich gut zu ernähren. Vergessen Sie nicht Ihre Mahlzeit einzutragen.',
    '好好享用这顿饭。别忘了记录您的用餐。',
    'استغل هذه اللحظة لتتغذى جيداً. لا تنسَ تسجيل وجبتك.',
    'Approfitta di questo momento per nutrirti bene. Non dimenticare di registrare il tuo pasto.',
    'Aproveite este momento para se alimentar bem. Não se esqueça de registrar sua refeição.',
  );

  // "Avez-vous mangé votre X ?"
  String checkinTitle(String emoji, String name) => _s(
    '$emoji Avez-vous mangé votre ${name.toLowerCase()} ?',
    '$emoji Did you eat your ${name.toLowerCase()}?',
    '$emoji ¿Comiste tu ${name.toLowerCase()}?',
    '$emoji Haben Sie Ihr ${name.toLowerCase()} gegessen?',
    '$emoji 你吃了$name了吗？',
    '$emoji هل تناولت ${name.toLowerCase()}؟',
    '$emoji Hai mangiato il tuo ${name.toLowerCase()}?',
    '$emoji Você comeu seu ${name.toLowerCase()}?',
  );

  // "Enregistrez ce que vous avez consommé..."
  String get checkinBody => _s(
    'Enregistrez ce que vous avez consommé pour calculer vos calories.',
    'Log what you ate to track your calorie intake.',
    'Registra lo que comiste para calcular tus calorías.',
    'Tragen Sie ein was Sie gegessen haben um Ihre Kalorien zu berechnen.',
    '记录您吃的东西以计算卡路里摄入量。',
    'سجّل ما تناولته لحساب السعرات الحرارية.',
    'Registra ciò che hai mangiato per calcolare le tue calorie.',
    'Registre o que comeu para calcular suas calorias.',
  );

  String breakfastReminderBody(String time) => _s(
    'Commencez bien votre journée — petit-déjeuner prévu à $time.',
    'Start your day right — breakfast scheduled at $time.',
    'Empieza bien tu día — desayuno previsto a las $time.',
    'Starten Sie gut in den Tag — Frühstück um $time.',
    '好好开始新的一天——早餐计划在$time。',
    'ابدأ يومك بشكل صحيح — الإفطار مقرر في $time.',
    'Inizia bene la giornata — colazione prevista alle $time.',
    'Comece bem o dia — café da manhã previsto às $time.',
  );

  String lunchReminderBody(String time, int kcal) => _s(
    'Déjeuner prévu à $time · objectif $kcal kcal.',
    'Lunch at $time · target $kcal kcal.',
    'Almuerzo a las $time · objetivo $kcal kcal.',
    'Mittagessen um $time · Ziel $kcal kcal.',
    '午餐在$time · 目标$kcal千卡。',
    'الغداء في $time · الهدف $kcal سعرة.',
    'Pranzo alle $time · obiettivo $kcal kcal.',
    'Almoço às $time · meta $kcal kcal.',
  );

  String dinnerReminderBody(String time) => _s(
    'Dîner prévu à $time. Pensez à manger léger ce soir.',
    'Dinner at $time. Try to keep it light tonight.',
    'Cena a las $time. Intenta comer ligero esta noche.',
    'Abendessen um $time. Versuchen Sie heute Abend leicht zu essen.',
    '晚餐在$time。今晚尽量吃得清淡一些。',
    'العشاء في $time. حاول تناول وجبة خفيفة الليلة.',
    'Cena alle $time. Cerca di mangiare leggero stasera.',
    'Jantar às $time. Tente comer leve esta noite.',
  );

  String snackReminderBody(String time) => _s(
    'Collation prévue à $time. Restez en énergie !',
    'Snack time at $time. Keep your energy up!',
    'Merienda a las $time. ¡Mantén tu energía!',
    'Snack um $time. Bleiben Sie voller Energie!',
    '点心时间在$time。保持活力！',
    'وقت الوجبة الخفيفة في $time. حافظ على طاقتك!',
    'Spuntino alle $time. Mantieni la tua energia!',
    'Lanche às $time. Mantenha sua energia!',
  );

  // ── Daily program (6 h morning) ─────────────────────────────────────────

  String dailyProgramTitle(String name) => _s(
    'Bonjour $name ! Programme du jour 🌿',
    'Good morning $name! Today\'s meal plan 🌿',
    '¡Buenos días $name! Programa del día 🌿',
    'Guten Morgen $name! Tagesplan 🌿',
    '早安 $name！今日餐饮计划 🌿',
    'صباح الخير $name ! برنامج اليوم 🌿',
    'Buongiorno $name! Programma di oggi 🌿',
    'Bom dia $name! Programa do dia 🌿',
  );

  String dailyProgramIntro(String goal) => _s(
    'Voici votre programme adapté à votre objectif :',
    'Here is your program tailored to your goal:',
    'Aquí está tu programa adaptado a tu objetivo:',
    'Hier ist Ihr auf Ihr Ziel abgestimmter Plan:',
    '以下是根据您目标定制的餐饮计划：',
    'إليك برنامجك المناسب لهدفك:',
    'Ecco il tuo programma adattato al tuo obiettivo:',
    'Aqui está o seu programa adaptado ao seu objetivo:',
  );

  String dailyTotalLine(int total, int goal) => _s(
    'Estimé : ~$total kcal  •  Objectif : $goal kcal',
    'Estimated: ~$total kcal  •  Goal: $goal kcal',
    'Estimado: ~$total kcal  •  Objetivo: $goal kcal',
    'Geschätzt: ~$total kcal  •  Ziel: $goal kcal',
    '估计：~$total 千卡  •  目标：$goal 千卡',
    'المقدّر: ~$total سعرة  •  الهدف: $goal سعرة',
    'Stimato: ~$total kcal  •  Obiettivo: $goal kcal',
    'Estimado: ~$total kcal  •  Meta: $goal kcal',
  );

  String get dailyChannelDesc => _s(
    'Programme alimentaire du jour envoyé chaque matin à 6h',
    'Daily meal plan sent every morning at 6 AM',
    'Programa alimenticio diario enviado cada mañana a las 6h',
    'Täglicher Ernährungsplan jeden Morgen um 6 Uhr',
    '每天早上6点发送的每日餐饮计划',
    'خطة الوجبات اليومية ترسل كل صباح في الساعة 6',
    'Piano alimentare giornaliero inviato ogni mattina alle 6',
    'Plano alimentar diário enviado toda manhã às 6h',
  );

  String get tipsChannelDesc => _s(
    'Conseils nutritionnels personnalisés 3 fois par jour',
    'Personalized nutritional tips 3 times a day',
    'Consejos nutricionales personalizados 3 veces al día',
    'Personalisierte Ernährungstipps 3x täglich',
    '每天3次个性化营养建议',
    'نصائح غذائية مخصصة 3 مرات يومياً',
    'Consigli nutrizionali personalizzati 3 volte al giorno',
    'Dicas nutricionais personalizadas 3 vezes por dia',
  );

  // 7 rotating morning tips (index = weekday-1)
  List<String> get morningTips => _sl([
    // fr
    ['💧 Buvez un grand verre d\'eau dès le réveil pour activer votre métabolisme.',
     '🥚 Les protéines au petit-déjeuner réduisent les fringales de la matinée.',
     '🌿 Commencez par un fruit local : vitamines et fibres pour bien démarrer.',
     '☕ Limitez le sucre dans votre café — chaque cuillère compte.',
     '🥣 Préférez une bouillie complète aux viennoiseries pour tenir jusqu\'au déjeuner.',
     '🍌 La banane le matin fournit de l\'énergie durable sans pic de glycémie brutal.',
     '🌅 Un petit-déjeuner équilibré améliore la concentration et réduit le grignotage.'],
    // en
    ['💧 Drink a large glass of water as soon as you wake up to boost your metabolism.',
     '🥚 Proteins at breakfast reduce morning cravings.',
     '🌿 Start with a local fruit: vitamins and fiber for a great start.',
     '☕ Limit sugar in your coffee — every spoonful counts.',
     '🥣 Choose a wholesome porridge over pastries to stay full until lunch.',
     '🍌 A morning banana provides lasting energy without a sharp blood sugar spike.',
     '🌅 A balanced breakfast improves focus and reduces snacking.'],
  ]);

  List<String> get middayTips => _sl([
    // fr
    ['🥗 Commencez votre déjeuner par des légumes — vous mangerez moins de féculents.',
     '🐟 Le poisson local 2 à 3 fois par semaine protège votre cœur.',
     '🍽 Mâchez lentement : votre cerveau met 20 min à enregistrer la satiété.',
     '💧 Buvez de l\'eau avant le repas, pas pendant — meilleure digestion.',
     '🥬 Les légumes-feuilles (njama-njama, okok) sont riches en fer et en fibres.',
     '🌶 Les épices locales (gingembre, curcuma) ont des propriétés anti-inflammatoires.',
     '⚖️ Une assiette idéale : ½ légumes, ¼ protéines, ¼ féculents.'],
    // en
    ['🥗 Start lunch with vegetables — you\'ll eat fewer starches.',
     '🐟 Local fish 2–3 times a week protects your heart.',
     '🍽 Chew slowly: your brain takes 20 min to register fullness.',
     '💧 Drink water before meals, not during — better digestion.',
     '🥬 Leafy greens are rich in iron and fiber.',
     '🌶 Local spices (ginger, turmeric) have anti-inflammatory properties.',
     '⚖️ An ideal plate: ½ vegetables, ¼ proteins, ¼ starches.'],
  ]);

  List<String> get eveningTips => _sl([
    // fr
    ['🌙 Dînez au moins 2h avant de dormir pour mieux digérer.',
     '🍵 Une tisane de gingembre après le dîner aide la digestion.',
     '🚫 Évitez le fufu frit et le plantain mûr frit le soir — trop caloriques.',
     '🥩 Les protéines maigres le soir (poisson, légumineuses) soutiennent les muscles.',
     '💡 Planifiez votre repas de demain ce soir — vous ferez de meilleurs choix.',
     '🌿 Les herbes locales dans vos plats réduisent le besoin de sel.',
     '😴 Un bon sommeil régule les hormones de la faim — dormez 7-8h.'],
    // en
    ['🌙 Have dinner at least 2 hours before sleeping for better digestion.',
     '🍵 Ginger tea after dinner aids digestion.',
     '🚫 Avoid fried fufu and ripe fried plantain at night — too caloric.',
     '🥩 Lean proteins at night (fish, legumes) support muscles.',
     '💡 Plan tomorrow\'s meal tonight — you\'ll make better choices.',
     '🌿 Local herbs in dishes reduce the need for salt.',
     '😴 Good sleep regulates hunger hormones — sleep 7–8h.'],
  ]);

  // Returns the list for the current language (fr or en fallback)
  List<String> _sl(List<List<String>> versions) =>
      c == 'en' ? versions[1] : versions[0];
}

// ─────────────────────────────────────────────────────────────────────────────

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  /// Called with the notification payload when the user taps a notification.
  /// Set from main.dart to handle navigation and inbox.
  static void Function(String? payload)? onTap;

  // ── Notification ID layout ────────────────────────────────────────────────
  //
  //  Each meal slot occupies a block of 10 IDs:
  //    +0  → T-30 min reminder
  //    +1  → T+0  meal-time notification
  //    +2… → T+30, T+60, … check-ins (up to 8 per slot)
  //
  //  breakfast        100-109
  //  morning_snack    110-119
  //  lunch            120-129
  //  afternoon_snack  130-139
  //  dinner           140-149
  //  daily_program    200-206
  //  nutrition_tips   300-326

  static const _slotBaseIds = {
    'breakfast':        100,
    'morning_snack':    110,
    'lunch':            120,
    'afternoon_snack':  130,
    'dinner':           140,
  };

  // Meal times in (hour, minute)
  static const _slotMealTimes = {
    'breakfast':        (7,  0),
    'morning_snack':    (10, 0),
    'lunch':            (13, 0),
    'afternoon_snack':  (16, 30),
    'dinner':           (19, 30),
  };

  // Check-ins stop at (next slot time - 30 min), or 22h30 for dinner
  static const _slotStopTimes = {
    'breakfast':        (9,  30),  // morning_snack 10h - 30min
    'morning_snack':    (12, 30),  // lunch 13h - 30min
    'lunch':            (16, 0),   // afternoon_snack 16h30 - 30min
    'afternoon_snack':  (19, 0),   // dinner 19h30 - 30min
    'dinner':           (22, 30),  // end of day
  };

  // ── Android notification channels ─────────────────────────────────────────

  static const _channelReminder = AndroidNotificationDetails(
    'meal_reminders',
    'Rappels de repas',
    channelDescription: 'Rappel 30 min avant chaque repas + notification à l\'heure du repas',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    visibility: NotificationVisibility.public,
  );

  static const _channelCheckin = AndroidNotificationDetails(
    'meal_checkin',
    'Suivi des repas',
    channelDescription: 'Vérification toutes les 30 min jusqu\'à enregistrement du repas',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: '@mipmap/ic_launcher',
    visibility: NotificationVisibility.public,
  );

  static const _channelTips = AndroidNotificationDetails(
    'nutrition_tips',
    'Conseils nutritionnels',
    channelDescription: 'Conseils santé personnalisés 3 fois par jour',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: '@mipmap/ic_launcher',
    visibility: NotificationVisibility.public,
  );

  // ── Init ──────────────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Douala'));
    } catch (_) {
      // Africa/Douala not found — UTC stays as local
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (r) => onTap?.call(r.payload),
      onDidReceiveBackgroundNotificationResponse: _bgHandler,
    );

    // Request POST_NOTIFICATIONS (Android 13+)
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidImpl?.requestNotificationsPermission();
    debugPrint('NotificationService: POST_NOTIFICATIONS granted=$granted');

    _initialized = true;
  }

  // ── Public helpers ─────────────────────────────────────────────────────────

  static Future<bool> canScheduleExactAlarms() async {
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await impl?.canScheduleExactNotifications() ?? false;
  }

  static Future<void> requestExactAlarmsPermission() async {
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await impl?.requestExactAlarmsPermission();
  }

  static Future<bool> isBatteryOptimizationExempt() async {
    try {
      const channel = MethodChannel('nutritrack/battery');
      return await channel.invokeMethod<bool>(
              'isIgnoringBatteryOptimizations') ??
          false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> requestBatteryOptimizationExemption() async {
    try {
      const channel = MethodChannel('nutritrack/battery');
      await channel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }

  // ── Schedule ───────────────────────────────────────────────────────────────

  /// Schedules a smart notification cycle per meal slot:
  ///  • T-30 min  → reminder "dans 30 min"
  ///  • T+0       → "C'est l'heure de votre repas"
  ///  • T+30, T+60, … (every 30 min) until next slot -30 min → check-ins
  ///
  /// All notifications repeat daily via [DateTimeComponents.time].
  static Future<void> scheduleMealNotifications(
    List<MealSlot> slots, {
    String langCode = 'fr',
  }) async {
    await cancelAll();
    if (!_initialized) await initialize();

    final nl = _NL(langCode);
    final useExact = await canScheduleExactAlarms();
    final mode = useExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    debugPrint('NotificationService: scheduling ${slots.length} slots (useExact=$useExact)');

    for (final slot in slots) {
      final baseId = _slotBaseIds[slot.id];
      if (baseId == null) continue;

      final (mealH, mealM) = _slotMealTimes[slot.id]!;
      final (stopH, stopM) = _slotStopTimes[slot.id]!;
      final mealMin = mealH * 60 + mealM;
      final stopMin = stopH * 60 + stopM;

      // ── T-30: reminder ─────────────────────────────────────────────────────
      final remMin = mealMin - 30;
      if (remMin >= 0) {
        final title = nl.reminderTitle30(slot.emoji, slot.name);
        final body  = _reminderBody(slot, nl);
        await _scheduleOne(
          id:      baseId,
          title:   title,
          body:    body,
          at:      _todayAt(remMin ~/ 60, remMin % 60),
          channel: _channelReminder,
          payload: _encodePayload(route: 'plan', title: title, body: body, kind: 'reminder'),
          mode:    mode,
        );
      }

      // ── T+0: meal time ────────────────────────────────────────────────────
      final title0 = nl.mealTimeTitle(slot.emoji, slot.name);
      final body0  = nl.mealTimeBody;
      await _scheduleOne(
        id:      baseId + 1,
        title:   title0,
        body:    body0,
        at:      _todayAt(mealH, mealM),
        channel: _channelReminder,
        payload: _encodePayload(
            route: 'addmeal', title: title0, body: body0,
            kind: 'mealtime', slotId: slot.id),
        mode: mode,
      );

      // ── T+30, T+60, … check-ins until stop time ──────────────────────────
      int checkinId  = baseId + 2;
      int checkinMin = mealMin + 30;
      while (checkinMin < stopMin && checkinId < baseId + 10) {
        final titleCi = nl.checkinTitle(slot.emoji, slot.name);
        final bodyCi  = nl.checkinBody;
        await _scheduleOne(
          id:      checkinId,
          title:   titleCi,
          body:    bodyCi,
          at:      _todayAt(checkinMin ~/ 60, checkinMin % 60),
          channel: _channelCheckin,
          payload: _encodePayload(
              route: 'addmeal', title: titleCi, body: bodyCi,
              kind: 'checkin', slotId: slot.id),
          mode: mode,
        );
        checkinId++;
        checkinMin += 30;
      }
    }

    debugPrint('NotificationService: meal notification cycle scheduled.');
  }

  /// When a meal is logged: cancels today's remaining check-ins for [slotId]
  /// and reschedules them starting from tomorrow (daily recurring).
  /// No-op if notifications are not enabled in SharedPreferences.
  static Future<void> cancelAndRescheduleMealCheckins(
    String slotId, {
    String langCode = 'fr',
  }) async {
    // Only act if notifications are enabled
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('meal_notifications_enabled') ?? false)) return;

    if (!_initialized) await initialize();

    final baseId = _slotBaseIds[slotId];
    final mealT  = _slotMealTimes[slotId];
    final stopT  = _slotStopTimes[slotId];
    if (baseId == null || mealT == null || stopT == null) return;

    final nl       = _NL(langCode);
    final emoji    = _slotEmoji(slotId);
    final name     = _slotName(slotId, nl);
    final mealMin  = mealT.$1 * 60 + mealT.$2;
    final stopMin  = stopT.$1 * 60 + stopT.$2;
    final useExact = await canScheduleExactAlarms();
    final mode     = useExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    int checkinId  = baseId + 2;
    int checkinMin = mealMin + 30;

    while (checkinMin < stopMin && checkinId < baseId + 10) {
      await _plugin.cancel(checkinId);

      // Reschedule starting tomorrow so the cycle continues the next day
      final titleCi = nl.checkinTitle(emoji, name);
      final bodyCi  = nl.checkinBody;
      await _scheduleOne(
        id:      checkinId,
        title:   titleCi,
        body:    bodyCi,
        at:      _tomorrowAt(checkinMin ~/ 60, checkinMin % 60),
        channel: _channelCheckin,
        payload: _encodePayload(
            route: 'addmeal', title: titleCi, body: bodyCi,
            kind: 'checkin', slotId: slotId),
        mode: mode,
      );

      checkinId++;
      checkinMin += 30;
    }

    debugPrint('NotificationService: check-ins for $slotId rescheduled to tomorrow.');
  }

  /// Schedules 7 daily morning notifications (one per weekday) at 06:00.
  /// Call AFTER [scheduleMealNotifications] (which calls cancelAll first).
  static Future<void> scheduleDailyProgramNotification(
    DayPlan plan,
    String userName, {
    String langCode = 'fr',
  }) async {
    if (!_initialized) await initialize();

    final nl       = _NL(langCode);
    final useExact = await canScheduleExactAlarms();
    final mode     = useExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (int dayIndex = 0; dayIndex < 7; dayIndex++) {
      final weekday = dayIndex + 1;
      final body    = _buildDailyProgramBody(plan, dayIndex, nl);

      final androidDetails = AndroidNotificationDetails(
        'daily_program',
        'Programme du jour',
        channelDescription: nl.dailyChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        visibility: NotificationVisibility.public,
        styleInformation: BigTextStyleInformation(
          body,
          summaryText: 'NutriTrack',
        ),
      );

      await _plugin.zonedSchedule(
        200 + dayIndex,
        nl.dailyProgramTitle(userName),
        body,
        _nextWeekdayAt(weekday, 6, 0),
        NotificationDetails(android: androidDetails),
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: _encodePayload(
            route: 'plan',
            title: nl.dailyProgramTitle(userName),
            body: body,
            kind: 'plan'),
      );
    }

    debugPrint('NotificationService: daily programme scheduled for 7 weekdays.');
  }

  /// Schedules 3 × 7 = 21 nutritional tips (morning/midday/evening).
  /// IDs 300-306 (morning), 310-316 (midday), 320-326 (evening).
  static Future<void> scheduleNutritionalTips({
    String langCode = 'fr',
  }) async {
    if (!_initialized) await initialize();

    final nl       = _NL(langCode);
    final useExact = await canScheduleExactAlarms();
    final mode     = useExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    const slots = [
      (baseId: 300, hour: 8,  minute: 0),
      (baseId: 310, hour: 14, minute: 0),
      (baseId: 320, hour: 20, minute: 0),
    ];

    final tipGroups = [nl.morningTips, nl.middayTips, nl.eveningTips];

    for (int g = 0; g < slots.length; g++) {
      final s    = slots[g];
      final tips = tipGroups[g];
      for (int d = 0; d < 7; d++) {
        final weekday = d + 1;
        final tip     = tips[d % tips.length];
        await _plugin.zonedSchedule(
          s.baseId + d,
          'NutriTrack 🌿',
          tip,
          _nextWeekdayAt(weekday, s.hour, s.minute),
          const NotificationDetails(android: _channelTips),
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: _encodePayload(
              route: 'plan', title: 'NutriTrack 🌿', body: tip, kind: 'tip'),
        );
      }
    }

    debugPrint('NotificationService: nutritional tips scheduled (21 slots).');
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  // ── Private helpers ────────────────────────────────────────────────────────

  static Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime at,
    required AndroidNotificationDetails channel,
    required AndroidScheduleMode mode,
    String? payload,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      at,
      NotificationDetails(android: channel),
      androidScheduleMode: mode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  static tz.TZDateTime _todayAt(int h, int m) {
    final now = tz.TZDateTime.now(tz.local);
    var dt = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
    if (dt.isBefore(now)) dt = dt.add(const Duration(days: 1));
    return dt;
  }

  static tz.TZDateTime _tomorrowAt(int h, int m) {
    final now = tz.TZDateTime.now(tz.local);
    return tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, h, m);
  }

  static String _slotEmoji(String slotId) => switch (slotId) {
    'breakfast'        => '🌅',
    'morning_snack'    => '🍌',
    'lunch'            => '🍽',
    'afternoon_snack'  => '🥭',
    'dinner'           => '🌙',
    _                  => '🍽',
  };

  static String _slotName(String slotId, _NL nl) => switch (slotId) {
    'breakfast'        => nl.breakfastName,
    'morning_snack'    => nl.morningSnackName,
    'lunch'            => nl.lunchName,
    'afternoon_snack'  => nl.afternoonSnackName,
    'dinner'           => nl.dinnerName,
    _                  => slotId,
  };

  static String _reminderBody(MealSlot slot, _NL nl) {
    final t = _fmt(slot.defaultTime);
    return switch (slot.id) {
      'breakfast' => nl.breakfastReminderBody(t),
      'lunch'     => nl.lunchReminderBody(t, slot.calorieTarget),
      'dinner'    => nl.dinnerReminderBody(t),
      _           => nl.snackReminderBody(t),
    };
  }

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}h'
      '${t.minute.toString().padLeft(2, '0')}';

  /// Encodes inbox-friendly notification data into the payload string.
  static String _encodePayload({
    required String route,
    required String title,
    required String body,
    required String kind,
    String? slotId,
  }) {
    final map = <String, dynamic>{
      'r': route,
      't': title,
      'b': body,
      'k': kind,
    };
    if (slotId != null) map['s'] = slotId;
    return jsonEncode(map);
  }

  // ── Daily programme helpers ────────────────────────────────────────────────

  static String _buildDailyProgramBody(DayPlan plan, int dayIndex, _NL nl) {
    final buf = StringBuffer();
    buf.writeln(nl.dailyProgramIntro(plan.goal));
    buf.writeln();

    int total = 0;
    for (final slot in plan.slots) {
      final option = slot.options[dayIndex % slot.options.length];
      final time   = _fmt(slot.defaultTime);
      buf.writeln('${slot.emoji}  ${slot.name}  •  $time');
      buf.writeln('   ${option.title}  (~${option.totalKcal} kcal)');
      buf.writeln();
      total += option.totalKcal;
    }

    buf.write(nl.dailyTotalLine(total, plan.dailyCalories));
    return buf.toString().trimRight();
  }

  static tz.TZDateTime _nextWeekdayAt(int weekday, int h, int m) {
    final now = tz.TZDateTime.now(tz.local);
    var dt = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
    while (dt.weekday != weekday || dt.isBefore(now)) {
      dt = dt.add(const Duration(days: 1));
    }
    return dt;
  }
}

@pragma('vm:entry-point')
void _bgHandler(NotificationResponse r) {
  debugPrint('BG notification tapped: ${r.payload}');
}
