import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/incident_record.dart';

class IncidentsRepository {
  final FirebaseFirestore _db;

  IncidentsRepository(this._db);

  CollectionReference _col(String patientId) =>
      _db.collection('patients').doc(patientId).collection('incidents');

  Stream<List<IncidentRecord>> watchRecent(String patientId, {int limit = 30}) =>
      _col(patientId)
          .orderBy('occurredAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(IncidentRecord.fromFirestore).toList());

  Future<void> add(String patientId, IncidentRecord record) =>
      _col(patientId).add(record.toFirestore());

  Future<void> delete(String patientId, String recordId) =>
      _col(patientId).doc(recordId).delete();
}

final incidentsRepositoryProvider = Provider<IncidentsRepository>(
  (ref) => IncidentsRepository(FirebaseFirestore.instance),
);

final incidentsStreamProvider =
    StreamProvider.family<List<IncidentRecord>, String>((ref, patientId) {
  return ref.watch(incidentsRepositoryProvider).watchRecent(patientId);
});
