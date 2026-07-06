import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'src/core/application.dart';
import 'src/core/constants.dart';
import 'src/core/models/inbox_notif.dart';
import 'src/core/providers/inbox_provider.dart';
import 'src/core/routing/app_router.dart';
import 'src/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.initialize();

  // Handle notification tap: parse JSON payload, add to inbox, then navigate.
  NotificationService.onTap = (payload) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || payload == null) return;

    try {
      final data  = jsonDecode(payload) as Map<String, dynamic>;
      final route = data['r'] as String? ?? 'plan';
      final title = data['t'] as String?;
      final body  = data['b'] as String?;
      final kind  = data['k'] as String? ?? 'meal';

      // Add tapped notification to in-app inbox
      if (title != null) {
        ctx.read<InboxProvider>().add(InAppNotif(
          id:        'tap_${DateTime.now().millisecondsSinceEpoch}',
          title:     title,
          body:      body ?? '',
          createdAt: DateTime.now(),
          type:      kind == 'tip'  ? NotifType.tip
                   : kind == 'plan' ? NotifType.plan
                   :                  NotifType.meal,
          route:     route == 'addmeal' ? kRouteAddMeal : kRoutePlan,
        ));
      }

      // Navigate
      if (route == 'addmeal') {
        ctx.push(kRouteAddMeal);
      } else {
        ctx.go(kRoutePlan);
      }
    } catch (_) {
      // Legacy plain-string payload fallback
      if (payload.startsWith('addmeal:')) {
        ctx.push(kRouteAddMeal);
      } else {
        ctx.go(kRoutePlan);
      }
    }
  };

  runApp(const Application());
}
