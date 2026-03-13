import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/models/incident_record.dart';
import '../../../shared/widgets/empty_state.dart';
import '../repository/incidents_repository.dart';

class IncidentsScreen extends ConsumerWidget {
  final String patientId;

  const IncidentsScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(incidentsStreamProvider(patientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incidencias'),
        backgroundColor: const Color(0xFFFB8C00),
        foregroundColor: Colors.white,
      ),
      body: incidentsAsync.when(
        data: (records) => records.isEmpty
            ? const EmptyState(
                icon: Icons.warning_amber,
                message: 'Sin incidencias registradas',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _IncidentCard(record: records[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFB8C00),
        foregroundColor: Colors.white,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderScope(
              parent: ProviderScope.containerOf(context),
              child: _IncidentFormScreen(patientId: patientId),
            ),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _IncidentCard extends StatelessWidget {
  final IncidentRecord record;

  const _IncidentCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    final sev = record.severity;

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: sev.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    sev.label,
                    style: TextStyle(
                        color: sev.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    fmt.format(record.occurredAt),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ),
                Text(
                  record.recordedByName,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey[500]),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(record.description,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            if (record.actionTaken != null &&
                record.actionTaken!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.medical_services_outlined,
                      size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      record.actionTaken!,
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Formulario ────────────────────────────────────────────────────────────────

class _IncidentFormScreen extends ConsumerStatefulWidget {
  final String patientId;

  const _IncidentFormScreen({required this.patientId});

  @override
  ConsumerState<_IncidentFormScreen> createState() =>
      _IncidentFormScreenState();
}

class _IncidentFormScreenState extends ConsumerState<_IncidentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();
  IncidentSeverity _severity = IncidentSeverity.low;
  DateTime _occurredAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final record = IncidentRecord(
        id: '',
        description: _descCtrl.text.trim(),
        severity: _severity,
        actionTaken: _actionCtrl.text.trim().isEmpty
            ? null
            : _actionCtrl.text.trim(),
        occurredAt: _occurredAt,
        recordedBy: user.uid,
        recordedByName: user.name,
      );
      await ref
          .read(incidentsRepositoryProvider)
          .add(widget.patientId, record);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (time == null) return;
    setState(() {
      _occurredAt = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva incidencia'),
        backgroundColor: const Color(0xFFFB8C00),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Guardar',
                    style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(_occurredAt)),
                subtitle: const Text('Cuándo ocurrió'),
                onTap: _pickDateTime,
                trailing: const Icon(Icons.edit, size: 16),
              ),
              const Divider(),
              const SizedBox(height: 8),
              Text('Severidad',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<IncidentSeverity>(
                segments: IncidentSeverity.values
                    .map((s) => ButtonSegment(
                          value: s,
                          label: Text(s.label),
                        ))
                    .toList(),
                selected: {_severity},
                onSelectionChanged: (v) =>
                    setState(() => _severity = v.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.warning_amber),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Describe la incidencia'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _actionCtrl,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Acción tomada (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
