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

class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);
    final patientAsync = ref.watch(currentPatientProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitácora'),
        backgroundColor: const Color(0xFF3949AB),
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
          final patientId =
              ref.watch(currentPatientIdProvider);
          final patientName = patientAsync.valueOrNull?.name ?? 'Javi';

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
                  'Hola, ${user?.name ?? 'usuario'}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Seguimiento · $patientName',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),
                _FeatureTile(
                  icon: Icons.monitor_heart,
                  label: 'Signos vitales',
                  color: const Color(0xFFE53935),
                  onTap: () => _push(
                      context,
                      VitalsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _FeatureTile(
                  icon: Icons.medication,
                  label: 'Medicamentos',
                  color: const Color(0xFF43A047),
                  onTap: () => _push(
                      context,
                      MedicationsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _FeatureTile(
                  icon: Icons.warning_amber,
                  label: 'Incidencias',
                  color: const Color(0xFFFB8C00),
                  onTap: () => _push(
                      context,
                      IncidentsScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _FeatureTile(
                  icon: Icons.checklist,
                  label: 'Rutinas y cuidados',
                  color: const Color(0xFF039BE5),
                  onTap: () => _push(
                      context,
                      RoutinesScreen(patientId: patientId)),
                ),
                const SizedBox(height: 12),
                _FeatureTile(
                  icon: Icons.notes,
                  label: 'Notas',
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

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
