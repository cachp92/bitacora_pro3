import 'package:cloud_firestore/cloud_firestore.dart';

class NoteRecord {
  final String id;
  final String content;
  final DateTime createdAt;
  final String createdBy;
  final String createdByName;

  const NoteRecord({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.createdBy,
    required this.createdByName,
  });

  factory NoteRecord.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NoteRecord(
      id: doc.id,
      content: d['content'] as String,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      createdBy: d['createdBy'] as String,
      createdByName: d['createdByName'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'content': content,
        'createdAt': Timestamp.fromDate(createdAt),
        'createdBy': createdBy,
        'createdByName': createdByName,
      };
}
