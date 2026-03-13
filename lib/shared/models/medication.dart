import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  final String id;
  final String name;
  final String dose;
  final String route;
  final List<String> scheduledTimes; // e.g. ["08:00", "14:00", "20:00"]
  final bool isActive;

  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.route,
    this.scheduledTimes = const [],
    this.isActive = true,
  });

  factory Medication.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Medication(
      id: doc.id,
      name: d['name'] as String,
      dose: d['dose'] as String,
      route: d['route'] as String,
      scheduledTimes: List<String>.from(d['scheduledTimes'] ?? []),
      isActive: d['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'dose': dose,
        'route': route,
        'scheduledTimes': scheduledTimes,
        'isActive': isActive,
      };

  static const List<String> routes = [
    'Oral',
    'Subcutánea',
    'Intravenosa',
    'Intramuscular',
    'Tópica',
    'Inhalatoria',
    'Sublingual',
  ];
}
