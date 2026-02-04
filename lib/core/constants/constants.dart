import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Messsge';
  static const String appVersion = '1.0.0';

  // Colors
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFE53935);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);

  // Chat Colors
  static const Color senderBubbleColor = Color(0xFF6C63FF);
  static const Color receiverBubbleColor = Color(0xFFE0E0E0);

  // Validation
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int minAge = 13;
  static const int maxAge = 120;

  // Phone Number
  static const String phoneNumberPattern = r'^\+?[1-9]\d{1,14}$';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String reportsCollection = 'reports';

  // Gender Options
  static const List<String> genderOptions = ['Male', 'Female', 'Other'];

  // Error Messages
  static const String networkError =
      'Network error. Please check your connection.';
  static const String unknownError =
      'An unknown error occurred. Please try again.';
  static const String invalidPhoneError = 'Please enter a valid phone number';
  static const String invalidOtpError = 'Invalid OTP code';
  static const String otpExpiredError =
      'OTP has expired. Please request a new one.';
}
