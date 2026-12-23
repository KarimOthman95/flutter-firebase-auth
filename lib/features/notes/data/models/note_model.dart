import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';

/// Firestore serialization model for [Note] (docs/architecture.md § 8).
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  factory NoteModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
    required String subjectId,
  }) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: _toDateTime(map['summaryUpdatedAt']),
      updatedAt: _toDateTime(map['updatedAt']),
    );
  }

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'title': title,
    'content': content,
    if (summary != null) 'summary': summary,
    if (summaryUpdatedAt != null)
      'summaryUpdatedAt': Timestamp.fromDate(summaryUpdatedAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );

  static DateTime? _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
