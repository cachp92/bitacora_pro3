import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/models/routine_task.dart';
import '../../../shared/widgets/empty_state.dart';
import '../repository/routines_repository.dart';

class RoutinesScreen extends ConsumerWidget {
  final String patientId;

  const RoutinesScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(routineTasksProvider(patientId));
    final routineAsync = ref.watch(todayRoutineProvider(patientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinas y cuidados'),
        backgroundColor: const Color(0xFF039BE5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nueva tarea',
            onPressed: () => _showAddTaskDialog(context, ref),
          ),
        ],
      ),
      body: tasksAsync.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const EmptyState(
              icon: Icons.checklist,
              message: 'Sin rutinas configuradas',
              subtitle: 'Toca + para agregar las tareas de cuidado diarias',
            );
          }
          final routine = routineAsync.valueOrNull;
          final completedCount = routine?.completedCount ?? 0;
          final total = tasks.length;

          return Column(
            children: [
              _ProgressHeader(
                  completed: completedCount, total: total),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (_, i) {
                    final task = tasks[i];
                    final completion =
                        routine?.completions[task.id];
                    final isCompleted = completion?.completed ?? false;
                    return _TaskTile(
                      task: task,
                      isCompleted: isCompleted,
                      completedByName: completion?.completedByName,
                      onToggle: (val) =>
                          _toggle(ref, task.id, val),
                      onDelete: () => ref
                          .read(routinesRepositoryProvider)
                          .deactivateTask(patientId, task.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Future<void> _toggle(WidgetRef ref, String taskId, bool val) async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) return;
    await ref.read(routinesRepositoryProvider).toggleTask(
          patientId,
          taskId,
          val,
          userId: user.uid,
          userName: user.name,
        );
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva tarea'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'ej. Higiene personal',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              final tasksAsync =
                  ref.read(routineTasksProvider(patientId));
              final count =
                  tasksAsync.valueOrNull?.length ?? 0;
              await ref.read(routinesRepositoryProvider).addTask(
                    patientId,
                    RoutineTask(
                        id: '', name: name, order: count),
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final int completed;
  final int total;

  const _ProgressHeader({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF039BE5).withValues(alpha: 0.08),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progreso de hoy',
                  style: Theme.of(context).textTheme.labelLarge),
              Text('$completed / $total',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF039BE5),
                        fontWeight: FontWeight.bold,
                      )),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation(Color(0xFF039BE5)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final RoutineTask task;
  final bool isCompleted;
  final String? completedByName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _TaskTile({
    required this.task,
    required this.isCompleted,
    this.completedByName,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: isCompleted
          ? const Color(0xFF039BE5).withValues(alpha: 0.06)
          : null,
      child: ListTile(
        leading: Checkbox(
          value: isCompleted,
          activeColor: const Color(0xFF039BE5),
          onChanged: (v) => onToggle(v ?? false),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey[500] : null,
          ),
        ),
        subtitle: isCompleted && completedByName != null
            ? Text('Completado por $completedByName',
                style: const TextStyle(fontSize: 11))
            : null,
        trailing: IconButton(
          icon: Icon(Icons.delete_outline,
              color: Colors.grey[400], size: 18),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
