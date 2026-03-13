import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/medication.dart';
import '../../../shared/models/medication_record.dart';

class MedicationsRepository {
  final FirebaseFirestore _db;

  MedicationsRepository(this._db);

  CollectionReference _catalog(String patientId) =>
      _db.collection('patients').doc(patientId).collection('medication_catalog');

  CollectionReference _records(String patientId) =>
      _db.collection('patients').doc(patientId).collection('medication_records');

  // --- Catálogo ---
  Stream<List<Medication>> watchCatalog(String patientId) => _catalog(patientId)
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map(Medication.fromFirestore).toList());

  Future<void> addMedication(String patientId, Medication med) =>
      _catalog(patientId).add(med.toFirestore());

  Future<void> updateMedication(
          String patientId, String medId, Map<String, dynamic> data) =>
      _catalog(patientId).doc(medId).update(data);

  Future<void> deactivateMedication(String patientId, String medId) =>
      _catalog(patientId).doc(medId).update({'isActive': false});

  // --- Registros de tomas ---
  Stream<List<MedicationRecord>> watchTodayRecords(String patientId) {
    final startOfDay = DateTime.now().copyWith(
        hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
    return _records(patientId)
        .where('givenAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .orderBy('givenAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(MedicationRecord.fromFirestore).toList());
  }

  Stream<List<MedicationRecord>> watchRecent(String patientId,
          {int limit = 30}) =>
      _records(patientId)
          .orderBy('givenAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(MedicationRecord.fromFirestore).toList());

  Future<void> addRecord(String patientId, MedicationRecord record) =>
      _records(patientId).add(record.toFirestore());
}

final medicationsRepositoryProvider = Provider<MedicationsRepository>(
  (ref) => MedicationsRepository(FirebaseFirestore.instance),
);

final medicationCatalogProvider =
    StreamProvider.family<List<Medication>, String>((ref, patientId) {
  return ref.watch(medicationsRepositoryProvider).watchCatalog(patientId);
});

final medicationTodayRecordsProvider =
    StreamProvider.family<List<MedicationRecord>, String>((ref, patientId) {
  return ref
      .watch(medicationsRepositoryProvider)
      .watchTodayRecords(patientId);
});
