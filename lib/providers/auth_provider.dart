import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:messsge/services/auth_service.dart';
import 'package:messsge/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _firebaseUser != null;
  String? get currentUserId => _firebaseUser?.uid;
  String? get lastVerificationId => _lastVerificationId;

  AuthProvider() {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      _firebaseUser = user;
      if (user != null) {
        loadUserProfile(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  /// Load user profile from Firestore
  Future<void> loadUserProfile(String userId) async {
    try {
      _userModel = await _authService.getUserProfile(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  /// Send OTP to phone number
  Future<void> sendOtp(String phoneNumber) async {
    _setLoading(true);
    _clearError();

    await _authService.sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (id) {
        _lastVerificationId = id;
        _setLoading(false);
      },
      onError: (error) {
        _setError(error);
        _setLoading(false);
      },
    );
  }

  String? _lastVerificationId;

  /// Verify OTP and sign in
  Future<bool> verifyOtp(String otpCode, String verificationId) async {
    _lastVerificationId = verificationId;

    _setLoading(true);
    _clearError();

    try {
      final userCredential = await _authService.verifyOtp(
        verificationId: _lastVerificationId!,
        otpCode: otpCode,
      );

      if (userCredential != null) {
        _firebaseUser = userCredential.user;

        // Check if user profile exists
        final userExists = await _authService.userExists(
          userCredential.user!.uid,
        );

        _setLoading(false);
        notifyListeners();
        return !userExists; // Return true if new user (needs profile setup)
      }

      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Create user profile (for new users)
  Future<void> createUserProfile(UserModel user) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.createUserProfile(user);
      _userModel = user;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Logout
  Future<void> logout() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.logout();
      _firebaseUser = null;
      _userModel = null;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.deleteAccount();
      _firebaseUser = null;
      _userModel = null;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
