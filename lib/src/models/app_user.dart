import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String? photoURL;
  final String userType; // Student, Researcher, Faculty, Institutional User, Other
  final String? institutionId;
  final String? institutionName;
  final String role; // user, admin
  final bool emailVerified;
  final bool onboardingCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoURL,
    required this.userType,
    this.institutionId,
    this.institutionName,
    this.role = 'user',
    this.emailVerified = false,
    this.onboardingCompleted = false,
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      uid: id,
      fullName: (map['fullName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      photoURL: map['photoURL'] as String?,
      userType: (map['userType'] ?? 'Other') as String,
      institutionId: map['institutionId'] as String?,
      institutionName: map['institutionName'] as String?,
      role: (map['role'] ?? 'user') as String,
      emailVerified: (map['emailVerified'] ?? false) as bool,
      onboardingCompleted: (map['onboardingCompleted'] ?? false) as bool,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'photoURL': photoURL,
        'userType': userType,
        'institutionId': institutionId,
        'institutionName': institutionName,
        'role': role,
        'emailVerified': emailVerified,
        'onboardingCompleted': onboardingCompleted,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  AppUser copyWith({
    String? fullName,
    String? photoURL,
    String? userType,
    String? institutionName,
    bool? emailVerified,
    bool? onboardingCompleted,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      photoURL: photoURL ?? this.photoURL,
      userType: userType ?? this.userType,
      institutionId: institutionId,
      institutionName: institutionName ?? this.institutionName,
      role: role,
      emailVerified: emailVerified ?? this.emailVerified,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
