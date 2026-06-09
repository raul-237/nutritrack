import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isOnboardingComplete = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isOnboardingComplete => _isOnboardingComplete;

  void login() {
    _isAuthenticated = true;
    _isOnboardingComplete = false; // Par défaut, non complété
    notifyListeners();
  }

  void completeOnboarding() {
    _isOnboardingComplete = true;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _isOnboardingComplete = false;
    notifyListeners();
  }
}
