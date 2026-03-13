import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationRecord {
  final String id;
  final String medicationId;
  final String medicationName;
  final String dose;
  final String route;
  final bool skipped;
  final String? skipReason;
  final String? notes;
  final DateTime givenAt;
  final String givenBy;
  final String givenByName;

  const MedicationRecord({
    required this.id,
    required this.medicationId,
    required this.medicationName,
    required this.dose,
    required this.route,
    this.skipped = false,
    this.skipReason,
    this.notes,
    required this.givenAt,
    required this.givenBy,
    required this.givenByName,
  });

  factory MedicationRecord.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MedicationRecord(
      id: doc.id,
      medicationId: d['medicationId'] as String,
      medicationName: d['medicationName'] as String,
      dose: d['dose'] as String,
      route: d['route'] as String,
      skipped: d['skipped'] as bool? ?? false,
      skipReason: d['skipReason'] as String?,
      notes: d['notes'] as String?,
      givenAt: (d['givenAt'] as Timestamp).toDate(),
      givenBy: d['givenBy'] as String,
      givenByName: d['givenByName'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'medicationId': medicationId,
        'medicationName': medicationName,
        'dose': dose,
        'route': route,
        'skipped': skipped,
        if (skipReason != null) 'skipReason': skipReason,
        if (notes != null) 'notes': notes,
        'givenAt': Timestamp.fromDate(givenAt),
        'givenBy': givenBy,
        'givenByName': givenByName,
      };
}
