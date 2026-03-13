import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/note_record.dart';

class NotesRepository {
  final FirebaseFirestore _db;

  NotesRepository(this._db);

  CollectionReference _col(String patientId) =>
      _db.collection('patients').doc(patientId).collection('notes');

  Stream<List<NoteRecord>> watchRecent(String patientId, {int limit = 30}) =>
      _col(patientId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(NoteRecord.fromFirestore).toList());

  Future<void> add(String patientId, NoteRecord note) =>
      _col(patientId).add(note.toFirestore());

  Future<void> delete(String patientId, String noteId) =>
      _col(patientId).doc(noteId).delete();
}

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(FirebaseFirestore.instance),
);

final notesStreamProvider =
    StreamProvider.family<List<NoteRecord>, String>((ref, patientId) {
  return ref.watch(notesRepositoryProvider).watchRecent(patientId);
});
