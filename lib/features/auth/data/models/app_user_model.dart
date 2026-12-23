import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';

/// Serialization model for [AppUser] (docs/architecture.md § 8).
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AppUserModel.fromMap(Map<String, dynamic> map, {required String id}) {
    return AppUserModel(
      id: id,
      email: (map['email'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
    );
  }

  factory AppUserModel.fromFirebaseUser(fb.User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  final String id;
  final String email;
  final String displayName;

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
    'displayName': displayName,
    'email': email,
    'createdAt': FieldValue.serverTimestamp(),
  };

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
