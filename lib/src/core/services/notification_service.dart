import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'meal_plan_service.dart';

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const _androidChannel = AndroidNotificationDetails(
    'meal_reminders',
    'Rappels de repas',
    channelDescription: 'Notifications pour vous rappeler vos heures de repas',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  static Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    // Use Africa/Douala timezone for Cameroon
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Douala'));
    } catch (_) {
      // Fallback if timezone not found — use UTC+1
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    // Request permission on Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  // Schedule daily meal reminders 15 minutes before each slot
  static Future<void> scheduleMealNotifications(List<MealSlot> slots) async {
    await cancelAll();

    for (final slot in slots) {
      final h = slot.defaultTime.hour;
      final m = slot.defaultTime.minute;

      // Subtract 15 minutes
      final reminderMinutes = h * 60 + m - 15;
      if (reminderMinutes < 0) continue;
      final rh = reminderMinutes ~/ 60;
      final rm = reminderMinutes % 60;

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, rh, rm);

      // If time has already passed today, schedule for tomorrow
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final id = _slotId(slot.id);
      final title = '${slot.emoji} ${slot.name} dans 15 min';
      final body = _reminderBody(slot);

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        NotificationDetails(android: _androidChannel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // repeat daily
      );
    }
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  static Future<void> cancelSlot(String slotId) =>
      _plugin.cancel(_slotId(slotId));

  static int _slotId(String slotId) {
    const ids = {
      'breakfast': 100,
      'morning_snack': 101,
      'lunch': 102,
      'afternoon_snack': 103,
      'dinner': 104,
    };
    return ids[slotId] ?? slotId.hashCode.abs() % 1000;
  }

  static String _reminderBody(MealSlot slot) {
    final timeStr = _fmt(slot.defaultTime);
    switch (slot.id) {
      case 'breakfast':
        return 'Il est bientôt l\'heure du petit-déjeuner ($timeStr). Commencez bien votre journée !';
      case 'lunch':
        return 'Le déjeuner approche ($timeStr). Votre objectif : ${slot.calorieTarget} kcal.';
      case 'dinner':
        return 'L\'heure du dîner arrive ($timeStr). Pensez à un repas léger ce soir.';
      default:
        return 'Collation prévue à $timeStr. Restez en forme !';
    }
  }

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}h${t.minute.toString().padLeft(2, '0')}';
}
