import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:messsge/models/user_model.dart';
import 'package:messsge/core/constants/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Send OTP to phone number
  Future<void> sendOtp({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          String errorMessage = AppConstants.unknownError;

          // Provide specific error messages
          if (e.code == 'invalid-phone-number') {
            errorMessage =
                'Invalid phone number format. Please include country code (e.g., +1234567890)';
          } else if (e.code == 'too-many-requests') {
            errorMessage = 'Too many requests. Please try again later.';
          } else if (e.message?.contains('network') ?? false) {
            errorMessage =
                'Network error. For testing, please configure test phone numbers in Firebase Console.';
          } else if (e.message?.contains('BILLING') ?? false) {
            errorMessage =
                'SMS quota exceeded or billing not enabled. Please use TEST PHONE NUMBERS (e.g. +1 650-555-3434) to bypass this.';
          } else if (e.message != null) {
            errorMessage = e.message!;
          }

          onError(errorMessage);
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout callback
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError('Error sending OTP: ${e.toString()}');
    }
  }

  /// Verify OTP code and sign in
  Future<UserCredential?> verifyOtp({
    required String verificationId,
    required String otpCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        throw AppConstants.invalidOtpError;
      } else if (e.code == 'session-expired') {
        throw AppConstants.otpExpiredError;
      }
      throw e.message ?? AppConstants.unknownError;
    }
  }

  /// Check if user exists in Firestore
  Future<bool> userExists(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Create user profile in Firestore
  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.userId)
          .set(user.toFirestore());
    } catch (e) {
      throw 'Failed to create user profile: ${e.toString()}';
    }
  }

  /// Get user profile from Firestore
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Failed to get user profile: ${e.toString()}';
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Failed to logout: ${e.toString()}';
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      final userId = currentUserId;
      if (userId == null) throw 'No user logged in';

      // Delete user document from Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();

      // Delete Firebase Auth account
      await _auth.currentUser?.delete();
    } catch (e) {
      throw 'Failed to delete account: ${e.toString()}';
    }
  }
}
