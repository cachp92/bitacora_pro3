import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../features/auth/repository/auth_repository.dart';

class NurseHomeScreen extends ConsumerWidget {
  const NurseHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);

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
        data: (user) => SingleChildScrollView(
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
                'Captura de turno · Javi',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              _QuickActionButton(
                icon: Icons.monitor_heart,
                label: 'Registrar signos vitales',
                color: const Color(0xFFE53935),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _QuickActionButton(
                icon: Icons.medication,
                label: 'Registrar medicamento',
                color: const Color(0xFF43A047),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _QuickActionButton(
                icon: Icons.checklist,
                label: 'Completar rutinas del turno',
                color: const Color(0xFF039BE5),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _QuickActionButton(
                icon: Icons.warning_amber,
                label: 'Reportar incidencia',
                color: const Color(0xFFFB8C00),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _QuickActionButton(
                icon: Icons.notes,
                label: 'Agregar nota',
                color: const Color(0xFF8E24AA),
                onTap: () {},
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error al cargar usuario')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: const Color(0xFF00897B),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Registro rápido',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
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
          child: Text(label, style: const TextStyle(color: Colors.white)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );
  }
}
