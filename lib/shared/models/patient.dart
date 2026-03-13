import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String id;
  final String name;
  final DateTime? dateOfBirth;
  final String? diagnosis;
  final String? notes;

  const Patient({
    required this.id,
    required this.name,
    this.dateOfBirth,
    this.diagnosis,
    this.notes,
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Patient(
      id: doc.id,
      name: data['name'] as String? ?? '',
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      diagnosis: data['diagnosis'] as String?,
      notes: data['notes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      if (dateOfBirth != null) 'dateOfBirth': Timestamp.fromDate(dateOfBirth!),
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (notes != null) 'notes': notes,
    };
  }
}
