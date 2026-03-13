import 'package:cloud_firestore/cloud_firestore.dart';

class VitalRecord {
  final String id;
  final double? temperature;   // °C
  final int? systolic;         // mmHg
  final int? diastolic;        // mmHg
  final int? heartRate;        // bpm
  final double? oxygenSat;     // SpO2 %
  final String? notes;
  final DateTime recordedAt;
  final String recordedBy;
  final String recordedByName;

  const VitalRecord({
    required this.id,
    this.temperature,
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.oxygenSat,
    this.notes,
    required this.recordedAt,
    required this.recordedBy,
    required this.recordedByName,
  });

  factory VitalRecord.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return VitalRecord(
      id: doc.id,
      temperature: (d['temperature'] as num?)?.toDouble(),
      systolic: d['systolic'] as int?,
      diastolic: d['diastolic'] as int?,
      heartRate: d['heartRate'] as int?,
      oxygenSat: (d['oxygenSat'] as num?)?.toDouble(),
      notes: d['notes'] as String?,
      recordedAt: (d['recordedAt'] as Timestamp).toDate(),
      recordedBy: d['recordedBy'] as String,
      recordedByName: d['recordedByName'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        if (temperature != null) 'temperature': temperature,
        if (systolic != null) 'systolic': systolic,
        if (diastolic != null) 'diastolic': diastolic,
        if (heartRate != null) 'heartRate': heartRate,
        if (oxygenSat != null) 'oxygenSat': oxygenSat,
        if (notes != null) 'notes': notes,
        'recordedAt': Timestamp.fromDate(recordedAt),
        'recordedBy': recordedBy,
        'recordedByName': recordedByName,
      };
}
