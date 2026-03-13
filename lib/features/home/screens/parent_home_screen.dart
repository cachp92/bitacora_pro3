import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../features/auth/repository/auth_repository.dart';

class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);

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
        data: (user) => SingleChildScrollView(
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
                'Vista de seguimiento · Javi',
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
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.medication,
                label: 'Medicamentos',
                color: const Color(0xFF43A047),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.warning_amber,
                label: 'Incidencias',
                color: const Color(0xFFFB8C00),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.checklist,
                label: 'Rutinas y cuidados',
                color: const Color(0xFF039BE5),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.notes,
                label: 'Notas',
                color: const Color(0xFF8E24AA),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.photo_library,
                label: 'Archivos y fotos',
                color: const Color(0xFF00897B),
                onTap: () {},
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error al cargar usuario')),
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
