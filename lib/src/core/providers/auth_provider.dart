import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/notification_service.dart';
import '../services/nutrition_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _error;
  bool _loading = false;

  AuthStatus get status  => _status;
  UserModel? get user    => _user;
  String?    get error   => _error;
  bool       get loading => _loading;
  bool get isAuthenticated  => _status == AuthStatus.authenticated;
  bool get isProfileComplete => _user?.profileComplete == true;

  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;

  // ── Initialization ────────────────────────────────────────────────────────

  Future<void> initialize() async {
    _auth.authStateChanges().listen((fbUser) async {
      if (fbUser == null) {
        _status = AuthStatus.unauthenticated;
        _user   = null;
      } else {
        await _loadProfile(fbUser.uid);
      }
      notifyListeners();
    });
  }

  Future<void> _loadProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _user   = UserModel.fromFirestore(uid, doc.data()!);
        _status = AuthStatus.authenticated;
      } else {
        // Profile doc not yet created (edge case)
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
  }

  // ── Register ──────────────────────────────────────────────────────────────

  Future<bool> register(String name, String email, String password) async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user!.updateDisplayName(name);

      final userData = {
        'email':            email,
        'name':             name,
        'profile_complete': false,
        'restrictions':     <String>[],
      };
      await _db.collection('users').doc(cred.user!.uid).set(userData);

      _user   = UserModel.fromFirestore(cred.user!.uid, userData);
      _status = AuthStatus.authenticated;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authMessage(e.code);
      return false;
    } catch (e) {
      _error = 'Erreur inattendue : $e';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // authStateChanges listener will update _user and _status
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authMessage(e.code);
      return false;
    } catch (e) {
      _error = 'Erreur inattendue : $e';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Profile update ────────────────────────────────────────────────────────

  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      // Merge fields into current user data
      final updated = _user!.copyWith(
        age:           profileData['age']            as int?,
        sex:           profileData['sex']            as String?,
        weight:        (profileData['weight']        as num?)?.toDouble(),
        height:        (profileData['height']        as num?)?.toDouble(),
        activityLevel: profileData['activity_level'] as String?,
        goal:          profileData['goal']           as String?,
        restrictions:  (profileData['restrictions']  as List?)?.cast<String>(),
      );

      // Calculate targets once all required fields are present
      Map<String, double>? targets;
      if (updated.sex != null &&
          updated.weight != null &&
          updated.height != null &&
          updated.age != null &&
          updated.activityLevel != null &&
          updated.goal != null) {
        targets = NutritionService.calculateDailyTargets(
          sex:           updated.sex!,
          weight:        updated.weight!,
          height:        updated.height!,
          age:           updated.age!,
          activityLevel: updated.activityLevel!,
          goal:          updated.goal!,
        );
      }

      final withTargets = targets != null
          ? updated.copyWith(
              dailyCalories:   targets['daily_calories'],
              proteinTarget:   targets['protein_target'],
              carbsTarget:     targets['carbs_target'],
              fatTarget:       targets['fat_target'],
              profileComplete: true,
            )
          : updated;

      await _db.collection('users').doc(uid).update(withTargets.toFirestore());
      _user = withTargets;
      return true;
    } catch (e) {
      _error = 'Impossible de mettre à jour le profil : $e';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Name update ───────────────────────────────────────────────────────────

  Future<bool> updateName(String name) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      await _db.collection('users').doc(uid).update({'name': name});
      await _auth.currentUser!.updateDisplayName(name);
      _user = _user?.copyWith(name: name);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Refresh ───────────────────────────────────────────────────────────────

  Future<bool> refreshUser() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      await _loadProfile(uid);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<bool> signInWithGoogle() async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        // User cancelled the picker
        return false;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken:     googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      final fbUser  = result.user!;

      // Create Firestore profile if it's a new user
      final doc = await _db.collection('users').doc(fbUser.uid).get();
      if (!doc.exists) {
        final userData = {
          'email':            fbUser.email ?? '',
          'name':             fbUser.displayName ?? '',
          'profile_complete': false,
          'restrictions':     <String>[],
        };
        await _db.collection('users').doc(fbUser.uid).set(userData);
        _user   = UserModel.fromFirestore(fbUser.uid, userData);
      } else {
        _user = UserModel.fromFirestore(fbUser.uid, doc.data()!);
      }
      _status = AuthStatus.authenticated;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authMessage(e.code);
      return false;
    } catch (e) {
      _error = 'Erreur Google Sign-In : $e';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Phone Sign-In — étape 1 : envoyer le SMS ──────────────────────────────

  Future<void> sendPhoneCode(
    String phoneNumber, {
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    required VoidCallback onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential cred) async {
        // Android auto-retrieval
        try {
          await _auth.signInWithCredential(cred);
          onAutoVerified();
        } catch (_) {}
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(_authMessage(e.code));
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  // ── Phone Sign-In — étape 2 : vérifier le code ───────────────────────────

  Future<bool> confirmPhoneCode(
      String verificationId, String smsCode) async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode:        smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      final fbUser  = result.user!;

      final doc = await _db.collection('users').doc(fbUser.uid).get();
      if (!doc.exists) {
        final userData = {
          'email':            fbUser.email ?? '',
          'name':             fbUser.phoneNumber ?? '',
          'profile_complete': false,
          'restrictions':     <String>[],
        };
        await _db.collection('users').doc(fbUser.uid).set(userData);
        _user = UserModel.fromFirestore(fbUser.uid, userData);
      } else {
        _user = UserModel.fromFirestore(fbUser.uid, doc.data()!);
      }
      _status = AuthStatus.authenticated;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authMessage(e.code);
      return false;
    } catch (e) {
      _error = 'Erreur de vérification : $e';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await NotificationService.cancelAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('meal_notifications_enabled');
    await GoogleSignIn().signOut();
    await _auth.signOut();
    _user   = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Error messages (French) ───────────────────────────────────────────────

  String _authMessage(String code) => switch (code) {
    'email-already-in-use'  => 'Cet email est déjà utilisé.',
    'invalid-email'         => 'Adresse email invalide.',
    'weak-password'         => 'Mot de passe trop faible (min. 6 caractères).',
    'user-not-found'        => 'Email ou mot de passe incorrect.',
    'wrong-password'        => 'Email ou mot de passe incorrect.',
    'invalid-credential'    => 'Email ou mot de passe incorrect.',
    'too-many-requests'     => 'Trop de tentatives. Réessayez plus tard.',
    'network-request-failed'=> 'Pas de connexion réseau.',
    _                       => 'Erreur d\'authentification ($code).',
  };
}
