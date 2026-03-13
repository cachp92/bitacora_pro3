import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/patient_provider.dart';
import '../../../features/auth/repository/auth_repository.dart';
import '../../../features/vitals/screens/vitals_screen.dart';
import '../../../features/medications/screens/medications_screen.dart';
import '../../../features/routines/screens/routines_screen.dart';
import '../../../features/incidents/screens/incidents_screen.dart';
import '../../../features/notes/screens/notes_screen.dart';

class NurseHomeScreen extends ConsumerWidget {
  const NurseHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);
    final patientAsync = ref.watch(currentPatientProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitácora'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) {
          final patientId = ref.watch(currentPatientIdProvider);
          final patientName =
              patientAsync.valueOrNull?.name ?? 'Javi';

          if (patientId == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No tienes pacientes asignados.\n'
                  'Contacta al administrador.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${user?.name ?? 'enfermera'}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Captura de turno · $patientName',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),
                _QuickButton(
                  icon: Icons.monitor_heart,
                  label: 'Registrar signos vitales',
                  color: const Color(0xFFE53935),
                  onTap: () => _push(
                      context,
                      VitalsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _QuickButton(
                  icon: Icons.medication,
                  label: 'Medicamentos',
                  color: const Color(0xFF43A047),
                  onTap: () => _push(
                      context,
                      MedicationsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _QuickButton(
                  icon: Icons.checklist,
                  label: 'Rutinas del turno',
                  color: const Color(0xFF039BE5),
                  onTap: () => _push(
                      context,
                      RoutinesScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _QuickButton(
                  icon: Icons.warning_amber,
                  label: 'Reportar incidencia',
                  color: const Color(0xFFFB8C00),
                  onTap: () => _push(
                      context,
                      IncidentsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _QuickButton(
                  icon: Icons.notes,
                  label: 'Agregar nota',
                  color: const Color(0xFF8E24AA),
                  onTap: () => _push(
                      context,
                      NotesScreen(patientId: patientId)),
                ),
              ],
            ),
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Error al cargar usuario')),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          parent: ProviderScope.containerOf(context),
          child: screen,
        ),
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Align(
          alignment: Alignment.centerLeft,
          child:
              Text(label, style: const TextStyle(color: Colors.white)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );
  }
}
