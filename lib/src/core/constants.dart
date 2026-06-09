import 'dart:io';

// ── API ──────────────────────────────────────────────────────────────────────
String get apiBaseUrl {
  if (Platform.isAndroid) return 'http://10.0.2.2:5000/api';
  return 'http://localhost:5000/api';
}

// ── Routes ───────────────────────────────────────────────────────────────────
const String kRouteLanguage = '/language';
const String kRouteLogin = '/login';
const String kRouteRegister = '/register';
const String kRouteProfileSetup = '/profile-setup';
const String kRouteDashboard = '/dashboard';
const String kRouteAddMeal = '/add-meal';
const String kRouteMealSummary = '/meal-summary';
const String kRouteJournal = '/journal';
const String kRouteProfile = '/profile';

// ── Nutritional labels ───────────────────────────────────────────────────────
const Map<String, String> kMealTypeLabels = {
  'breakfast': 'Petit-déjeuner',
  'lunch': 'Déjeuner',
  'dinner': 'Dîner',
  'snack': 'Collation',
};

const Map<String, String> kActivityLabels = {
  'sedentary': 'Sédentaire',
  'light': 'Légèrement actif',
  'moderate': 'Modérément actif',
  'active': 'Actif',
  'very_active': 'Très actif',
};

const Map<String, String> kGoalLabels = {
  'weight_loss': 'Perte de poids',
  'maintenance': 'Maintien du poids',
  'muscle_gain': 'Prise de masse',
  'rebalancing': 'Rééquilibrage alimentaire',
};

const Map<String, String> kSexLabels = {
  'male': 'Homme',
  'female': 'Femme',
};
