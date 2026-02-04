import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:messsge/models/user_model.dart';
import 'package:messsge/core/constants/constants.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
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
      throw 'Failed to get user: ${e.toString()}';
    }
  }

  /// Get user stream (real-time updates)
  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return UserModel.fromFirestore(doc);
          }
          return null;
        });
  }

  /// Update user profile
  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update profile: ${e.toString()}';
    }
  }

  /// Search users by phone number
  Future<List<UserModel>> searchUsersByPhone(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('phone', isEqualTo: phoneNumber)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to search users: ${e.toString()}';
    }
  }

  /// Search users by name
  Future<List<UserModel>> searchUsersByName(String name) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('name', isGreaterThanOrEqualTo: name)
          .where('name', isLessThanOrEqualTo: '$name\uf8ff')
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to search users: ${e.toString()}';
    }
  }

  /// Block user (store in a separate collection or field)
  Future<void> blockUser(String currentUserId, String userIdToBlock) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUserId)
          .collection('blockedUsers')
          .doc(userIdToBlock)
          .set({'blockedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      throw 'Failed to block user: ${e.toString()}';
    }
  }

  /// Check if user is blocked
  Future<bool> isUserBlocked(String currentUserId, String otherUserId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUserId)
          .collection('blockedUsers')
          .doc(otherUserId)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Report user
  Future<void> reportUser({
    required String reporterId,
    required String reportedUserId,
    required String reason,
  }) async {
    try {
      await _firestore.collection(AppConstants.reportsCollection).add({
        'reporterId': reporterId,
        'reportedUserId': reportedUserId,
        'reason': reason,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
      });
    } catch (e) {
      throw 'Failed to report user: ${e.toString()}';
    }
  }
}
