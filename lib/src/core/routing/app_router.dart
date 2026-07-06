import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../../features/language/language_selection_page.dart';
import '../../features/auth/login_page.dart';
import '../../features/profile/profile_setup_page.dart';
import '../../features/dashboard/dashboard_page.dart';
import '../../features/meals/add_meal_page.dart';
import '../../features/meals/meal_summary_page.dart';
import '../../features/journal/journal_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/plan/meal_plan_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/main_scaffold.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(
    AuthProvider authProvider, LanguageProvider languageProvider) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    debugLogDiagnostics: false,
    initialLocation: kRouteDashboard,
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final lang = context.read<LanguageProvider>();
      final loc = state.matchedLocation;

      // 1. Language not yet chosen → language selection
      if (!lang.isSelected) {
        return loc == kRouteLanguage ? null : kRouteLanguage;
      }

      // 2. Language chosen, still on language page → go to auth flow
      if (loc == kRouteLanguage) {
        if (auth.status == AuthStatus.unknown) return null;
        if (!auth.isAuthenticated) return kRouteLogin;
        return auth.isProfileComplete ? kRouteDashboard : kRouteProfileSetup;
      }

      // 3. Auth not yet resolved
      if (auth.status == AuthStatus.unknown) return null;

      final isAuth = auth.isAuthenticated;
      final isOnAuth = loc == kRouteLogin || loc == kRouteRegister;
      final isSetup = loc == kRouteProfileSetup;

      if (!isAuth && !isOnAuth) return kRouteLogin;
      if (isAuth && isOnAuth) {
        return auth.isProfileComplete ? kRouteDashboard : kRouteProfileSetup;
      }
      if (isAuth && !auth.isProfileComplete && !isSetup) {
        return kRouteProfileSetup;
      }
      return null;
    },
    refreshListenable: Listenable.merge([authProvider, languageProvider]),
    routes: [
      GoRoute(
        path: kRouteLanguage,
        builder: (_, state) => const LanguageSelectionPage(),
      ),
      GoRoute(
        path: kRouteLogin,
        builder: (_, state) => const LoginPage(),
      ),
      GoRoute(
        path: kRouteRegister,
        builder: (_, state) => const RegisterPage(),
      ),
      GoRoute(
        path: kRouteProfileSetup,
        builder: (_, state) => const ProfileSetupPage(),
      ),
      GoRoute(
        path: kRouteMealSummary,
        builder: (context, state) => MealSummaryPage(
            mealId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: kRouteAddMeal,
        builder: (_, state) => const AddMealPage(),
      ),
      GoRoute(
        path: kRouteNotifications,
        builder: (_, state) => const NotificationsPage(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) =>
            MainScaffold(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: kRouteDashboard,
            builder: (_, state) => const DashboardPage(),
          ),
          GoRoute(
            path: kRouteJournal,
            builder: (_, state) => const JournalPage(),
          ),
          GoRoute(
            path: kRouteProfile,
            builder: (_, state) => const ProfilePage(),
          ),
          GoRoute(
            path: kRoutePlan,
            builder: (_, state) => const MealPlanPage(),
          ),
        ],
      ),
    ],
  );
}
