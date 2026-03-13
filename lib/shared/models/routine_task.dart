import 'package:cloud_firestore/cloud_firestore.dart';

class RoutineTask {
  final String id;
  final String name;
  final int order;
  final bool isActive;

  const RoutineTask({
    required this.id,
    required this.name,
    required this.order,
    this.isActive = true,
  });

  factory RoutineTask.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return RoutineTask(
      id: doc.id,
      name: d['name'] as String,
      order: d['order'] as int? ?? 0,
      isActive: d['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'order': order,
        'isActive': isActive,
      };
}
