import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum IncidentSeverity { low, medium, high }

extension IncidentSeverityExt on IncidentSeverity {
  String get label => switch (this) {
        IncidentSeverity.low => 'Leve',
        IncidentSeverity.medium => 'Moderada',
        IncidentSeverity.high => 'Grave',
      };

  Color get color => switch (this) {
        IncidentSeverity.low => const Color(0xFF43A047),
        IncidentSeverity.medium => const Color(0xFFFB8C00),
        IncidentSeverity.high => const Color(0xFFE53935),
      };
}

class IncidentRecord {
  final String id;
  final String description;
  final IncidentSeverity severity;
  final String? actionTaken;
  final String? notes;
  final DateTime occurredAt;
  final String recordedBy;
  final String recordedByName;

  const IncidentRecord({
    required this.id,
    required this.description,
    required this.severity,
    this.actionTaken,
    this.notes,
    required this.occurredAt,
    required this.recordedBy,
    required this.recordedByName,
  });

  factory IncidentRecord.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return IncidentRecord(
      id: doc.id,
      description: d['description'] as String,
      severity: IncidentSeverity.values.firstWhere(
        (s) => s.name == d['severity'],
        orElse: () => IncidentSeverity.low,
      ),
      actionTaken: d['actionTaken'] as String?,
      notes: d['notes'] as String?,
      occurredAt: (d['occurredAt'] as Timestamp).toDate(),
      recordedBy: d['recordedBy'] as String,
      recordedByName: d['recordedByName'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'description': description,
        'severity': severity.name,
        if (actionTaken != null) 'actionTaken': actionTaken,
        if (notes != null) 'notes': notes,
        'occurredAt': Timestamp.fromDate(occurredAt),
        'recordedBy': recordedBy,
        'recordedByName': recordedByName,
      };
}
