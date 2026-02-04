import 'package:flutter/material.dart';
import 'package:messsge/services/user_service.dart';
import 'package:messsge/models/user_model.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  UserModel? _selectedUser;
  List<UserModel> _searchResults = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  UserModel? get selectedUser => _selectedUser;
  List<UserModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get user by ID
  Future<void> getUserById(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _selectedUser = await _userService.getUserById(userId);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Update user profile
  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await _userService.updateUserProfile(userId, updates);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Search users by phone
  Future<void> searchUsersByPhone(String phoneNumber) async {
    _setLoading(true);
    _clearError();

    try {
      _searchResults = await _userService.searchUsersByPhone(phoneNumber);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Search users by name
  Future<void> searchUsersByName(String name) async {
    _setLoading(true);
    _clearError();

    try {
      _searchResults = await _userService.searchUsersByName(name);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Block user
  Future<void> blockUser(String currentUserId, String userIdToBlock) async {
    _setLoading(true);
    _clearError();

    try {
      await _userService.blockUser(currentUserId, userIdToBlock);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Report user
  Future<void> reportUser({
    required String reporterId,
    required String reportedUserId,
    required String reason,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _userService.reportUser(
        reporterId: reporterId,
        reportedUserId: reportedUserId,
        reason: reason,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// Clear search results
  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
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
