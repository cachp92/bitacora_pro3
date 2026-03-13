import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/models/daily_routine.dart';
import '../../../shared/models/routine_task.dart';

class RoutinesRepository {
  final FirebaseFirestore _db;

  RoutinesRepository(this._db);

  CollectionReference _tasks(String patientId) =>
      _db.collection('patients').doc(patientId).collection('routine_tasks');

  DocumentReference _dailyDoc(String patientId, String date) =>
      _db.collection('patients').doc(patientId).collection('daily_routines').doc(date);

  String get todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  // --- Plantilla de tareas ---
  Stream<List<RoutineTask>> watchTasks(String patientId) => _tasks(patientId)
      .where('isActive', isEqualTo: true)
      .orderBy('order')
      .snapshots()
      .map((s) => s.docs.map(RoutineTask.fromFirestore).toList());

  Future<void> addTask(String patientId, RoutineTask task) =>
      _tasks(patientId).add(task.toFirestore());

  Future<void> deactivateTask(String patientId, String taskId) =>
      _tasks(patientId).doc(taskId).update({'isActive': false});

  // --- Rutina diaria ---
  Stream<DailyRoutine?> watchToday(String patientId) =>
      _dailyDoc(patientId, todayKey).snapshots().map(
            (doc) => doc.exists ? DailyRoutine.fromFirestore(doc) : null,
          );

  Future<void> toggleTask(
    String patientId,
    String taskId,
    bool completed, {
    required String userId,
    required String userName,
  }) async {
    final ref = _dailyDoc(patientId, todayKey);
    final completion = TaskCompletion(
      completed: completed,
      completedAt: completed ? DateTime.now() : null,
      completedBy: completed ? userId : null,
      completedByName: completed ? userName : null,
    );
    await ref.set(
      {'completions': {taskId: completion.toMap()}},
      SetOptions(merge: true),
    );
  }
}

final routinesRepositoryProvider = Provider<RoutinesRepository>(
  (ref) => RoutinesRepository(FirebaseFirestore.instance),
);

final routineTasksProvider =
    StreamProvider.family<List<RoutineTask>, String>((ref, patientId) {
  return ref.watch(routinesRepositoryProvider).watchTasks(patientId);
});

final todayRoutineProvider =
    StreamProvider.family<DailyRoutine?, String>((ref, patientId) {
  return ref.watch(routinesRepositoryProvider).watchToday(patientId);
});
