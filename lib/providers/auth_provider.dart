import 'package:flutter/material.dart';
import '../data/models/user_model.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unauthenticated;
  UserModel? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // ─── Mock Login ───────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // Simulate delay
    await Future.delayed(const Duration(seconds: 1));

    if (email.isNotEmpty && password.length >= 6) {
      _user = UserModel(
        uid: 'mock_uid_123',
        email: email,
        displayName: email.split('@').first,
        tripsCount: 3,
        createdAt: DateTime.now(),
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Invalid email or password (min 6 chars)';
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  // ─── Mock Register ────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (email.isNotEmpty &&
        password.length >= 6 &&
        displayName.isNotEmpty) {
      _user = UserModel(
        uid: 'mock_uid_${DateTime.now().millisecond}',
        email: email,
        displayName: displayName,
        tripsCount: 0,
        createdAt: DateTime.now(),
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Please fill all fields correctly';
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  // ─── Mock Google Sign In ──────────────
  Future<bool> signInWithGoogle() async {
    _status = AuthStatus.loading;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _user = UserModel(
      uid: 'google_mock_uid',
      email: 'traveler@gmail.com',
      displayName: 'Travel Lover',
      tripsCount: 5,
      createdAt: DateTime.now(),
    );
    _status = AuthStatus.authenticated;
    notifyListeners();
    return true;
  }

  // ─── Mock Sign Out ────────────────────
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}