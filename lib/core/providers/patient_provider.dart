import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/patient.dart';
import 'auth_provider.dart';

/// ID del paciente actualmente seleccionado (primero de la lista asignada)
final currentPatientIdProvider = Provider<String?>((ref) {
  return ref.watch(appUserProvider).valueOrNull?.assignedPatients.firstOrNull;
});

/// Stream del paciente actual desde Firestore
final currentPatientProvider = StreamProvider<Patient?>((ref) {
  final patientId = ref.watch(currentPatientIdProvider);
  if (patientId == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('patients')
      .doc(patientId)
      .snapshots()
      .map((doc) => doc.exists ? Patient.fromFirestore(doc) : null);
});
