import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';

/// Firestore serialization model for [Subject] (docs/architecture.md § 8).
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  factory SubjectModel.fromMap(Map<String, dynamic> map, {required String id}) {
    return SubjectModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF6750A4,
      createdAt: _toDateTime(map['createdAt']),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'name': name,
    'colorValue': colorValue,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
  };

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);

  static DateTime? _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
