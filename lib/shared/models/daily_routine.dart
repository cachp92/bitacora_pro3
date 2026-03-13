import 'package:cloud_firestore/cloud_firestore.dart';

class TaskCompletion {
  final bool completed;
  final DateTime? completedAt;
  final String? completedBy;
  final String? completedByName;

  const TaskCompletion({
    required this.completed,
    this.completedAt,
    this.completedBy,
    this.completedByName,
  });

  factory TaskCompletion.fromMap(Map<String, dynamic> m) => TaskCompletion(
        completed: m['completed'] as bool? ?? false,
        completedAt: (m['completedAt'] as Timestamp?)?.toDate(),
        completedBy: m['completedBy'] as String?,
        completedByName: m['completedByName'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'completed': completed,
        if (completedAt != null)
          'completedAt': Timestamp.fromDate(completedAt!),
        if (completedBy != null) 'completedBy': completedBy,
        if (completedByName != null) 'completedByName': completedByName,
      };
}

class DailyRoutine {
  final String date; // YYYY-MM-DD — also used as document ID
  final Map<String, TaskCompletion> completions; // taskId → completion

  const DailyRoutine({required this.date, required this.completions});

  factory DailyRoutine.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final raw = (d['completions'] as Map<String, dynamic>?) ?? {};
    return DailyRoutine(
      date: doc.id,
      completions: raw.map(
        (k, v) => MapEntry(k, TaskCompletion.fromMap(v as Map<String, dynamic>)),
      ),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'completions': completions.map((k, v) => MapEntry(k, v.toMap())),
      };

  int get completedCount => completions.values.where((c) => c.completed).length;
}
