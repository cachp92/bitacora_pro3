import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/vital_record.dart';

class VitalsRepository {
  final FirebaseFirestore _db;

  VitalsRepository(this._db);

  CollectionReference _col(String patientId) =>
      _db.collection('patients').doc(patientId).collection('vitals');

  Stream<List<VitalRecord>> watchRecent(String patientId, {int limit = 20}) =>
      _col(patientId)
          .orderBy('recordedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(VitalRecord.fromFirestore).toList());

  Future<void> add(String patientId, VitalRecord record) =>
      _col(patientId).add(record.toFirestore());

  Future<void> delete(String patientId, String recordId) =>
      _col(patientId).doc(recordId).delete();
}

final vitalsRepositoryProvider = Provider<VitalsRepository>(
  (ref) => VitalsRepository(FirebaseFirestore.instance),
);

final vitalsStreamProvider =
    StreamProvider.family<List<VitalRecord>, String>((ref, patientId) {
  return ref.watch(vitalsRepositoryProvider).watchRecent(patientId);
});
