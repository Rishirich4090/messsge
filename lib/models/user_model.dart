import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String phone;
  final String name;
  final int age;
  final String gender;
  final DateTime dob;
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.phone,
    required this.name,
    required this.age,
    required this.gender,
    required this.dob,
    required this.createdAt,
  });

  /// Create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      userId: doc.id,
      phone: data['phone'] ?? '',
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? '',
      dob: (data['dob'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert UserModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'phone': phone,
      'name': name,
      'age': age,
      'gender': gender,
      'dob': Timestamp.fromDate(dob),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Get user initials for avatar (e.g., "John Doe" -> "JD")
  String getInitials() {
    final nameParts = name.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      return nameParts[0][0].toUpperCase();
    }
    return '?';
  }

  /// Copy with method for updating user data
  UserModel copyWith({
    String? userId,
    String? phone,
    String? name,
    int? age,
    String? gender,
    DateTime? dob,
    DateTime? createdAt,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
