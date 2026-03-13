import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/models/medication.dart';
import '../../../shared/models/medication_record.dart';
import '../../../shared/widgets/empty_state.dart';
import '../repository/medications_repository.dart';

class MedicationsScreen extends ConsumerStatefulWidget {
  final String patientId;

  const MedicationsScreen({super.key, required this.patientId});

  @override
  ConsumerState<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends ConsumerState<MedicationsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicamentos'),
        backgroundColor: const Color(0xFF43A047),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Administrar'),
            Tab(text: 'Catálogo'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _AdministerTab(patientId: widget.patientId),
          _CatalogTab(patientId: widget.patientId),
        ],
      ),
    );
  }
}

// ── Tab: Administrar (registrar tomas) ────────────────────────────────────────

class _AdministerTab extends ConsumerWidget {
  final String patientId;

  const _AdministerTab({required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(medicationCatalogProvider(patientId));
    final todayAsync = ref.watch(medicationTodayRecordsProvider(patientId));

    return catalogAsync.when(
      data: (catalog) {
        if (catalog.isEmpty) {
          return const EmptyState(
            icon: Icons.medication,
            message: 'No hay medicamentos configurados',
            subtitle: 'Ve a "Catálogo" para agregar los medicamentos de Javi',
          );
        }
        final todayRecords = todayAsync.valueOrNull ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (todayRecords.isNotEmpty) ...[
              Text('Administrados hoy',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: Colors.grey[600])),
              const SizedBox(height: 8),
              ...todayRecords.map((r) => _TodayRecordTile(record: r)),
              const Divider(height: 32),
            ],
            Text('Medicamentos',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: Colors.grey[600])),
            const SizedBox(height: 8),
            ...catalog.map(
              (med) => _MedAdminCard(
                medication: med,
                patientId: patientId,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _TodayRecordTile extends StatelessWidget {
  final MedicationRecord record;

  const _TodayRecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: record.skipped
            ? Colors.orange.withValues(alpha: 0.15)
            : Colors.green.withValues(alpha: 0.15),
        child: Icon(
          record.skipped ? Icons.cancel_outlined : Icons.check_circle_outline,
          color: record.skipped ? Colors.orange : Colors.green,
          size: 20,
        ),
      ),
      title: Text(record.medicationName,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle:
          Text('${record.dose} · ${DateFormat('HH:mm').format(record.givenAt)}'
              ' · ${record.givenByName}'),
    );
  }
}

class _MedAdminCard extends ConsumerWidget {
  final Medication medication;
  final String patientId;

  const _MedAdminCard(
      {required this.medication, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              const Color(0xFF43A047).withValues(alpha: 0.1),
          child:
              const Icon(Icons.medication, color: Color(0xFF43A047)),
        ),
        title: Text(medication.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            '${medication.dose} · ${medication.route}'
            '${medication.scheduledTimes.isNotEmpty ? ' · ${medication.scheduledTimes.join(', ')}' : ''}'),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF43A047),
            foregroundColor: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          onPressed: () =>
              _showAdminSheet(context, ref, medication),
          child: const Text('Dar'),
        ),
      ),
    );
  }

  void _showAdminSheet(
      BuildContext context, WidgetRef ref, Medication med) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: _AdminSheet(medication: med, patientId: patientId),
      ),
    );
  }
}

class _AdminSheet extends ConsumerStatefulWidget {
  final Medication medication;
  final String patientId;

  const _AdminSheet(
      {required this.medication, required this.patientId});

  @override
  ConsumerState<_AdminSheet> createState() => _AdminSheetState();
}

class _AdminSheetState extends ConsumerState<_AdminSheet> {
  final _notesCtrl = TextEditingController();
  bool _skipped = false;
  bool _saving = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final record = MedicationRecord(
        id: '',
        medicationId: widget.medication.id,
        medicationName: widget.medication.name,
        dose: widget.medication.dose,
        route: widget.medication.route,
        skipped: _skipped,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        givenAt: DateTime.now(),
        givenBy: user.uid,
        givenByName: user.name,
      );
      await ref
          .read(medicationsRepositoryProvider)
          .addRecord(widget.patientId, record);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Text(widget.medication.name,
              style: Theme.of(context).textTheme.titleLarge),
          Text('${widget.medication.dose} · ${widget.medication.route}',
              style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Medicamento omitido'),
            value: _skipped,
            onChanged: (v) => setState(() => _skipped = v),
          ),
          TextField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              labelText: 'Notas (opcional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _skipped ? Colors.orange : const Color(0xFF43A047),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_skipped ? 'Registrar omisión' : 'Confirmar administración'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tab: Catálogo ─────────────────────────────────────────────────────────────

class _CatalogTab extends ConsumerWidget {
  final String patientId;

  const _CatalogTab({required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(medicationCatalogProvider(patientId));

    return Scaffold(
      body: catalogAsync.when(
        data: (catalog) => catalog.isEmpty
            ? const EmptyState(
                icon: Icons.medication_outlined,
                message: 'Catálogo vacío',
                subtitle: 'Toca + para agregar el primer medicamento',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: catalog.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _CatalogCard(
                  medication: catalog[i],
                  patientId: patientId,
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF43A047),
        foregroundColor: Colors.white,
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          parent: ProviderScope.containerOf(context),
          child: _MedicationFormScreen(patientId: patientId),
        ),
      ),
    );
  }
}

class _CatalogCard extends ConsumerWidget {
  final Medication medication;
  final String patientId;

  const _CatalogCard(
      {required this.medication, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE8F5E9),
          child: Icon(Icons.medication, color: Color(0xFF43A047)),
        ),
        title: Text(medication.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            '${medication.dose} · ${medication.route}'
            '${medication.scheduledTimes.isNotEmpty ? '\n${medication.scheduledTimes.join('  ')}' : ''}'),
        isThreeLine: medication.scheduledTimes.isNotEmpty,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => ref
              .read(medicationsRepositoryProvider)
              .deactivateMedication(patientId, medication.id),
        ),
      ),
    );
  }
}

// ── Formulario nuevo medicamento ──────────────────────────────────────────────

class _MedicationFormScreen extends ConsumerStatefulWidget {
  final String patientId;

  const _MedicationFormScreen({required this.patientId});

  @override
  ConsumerState<_MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState
    extends ConsumerState<_MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _doseCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  String _route = Medication.routes.first;
  final List<String> _times = [];
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doseCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  void _addTime() {
    final t = _timeCtrl.text.trim();
    if (t.isNotEmpty && !_times.contains(t)) {
      setState(() => _times.add(t));
      _timeCtrl.clear();
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final med = Medication(
        id: '',
        name: _nameCtrl.text.trim(),
        dose: _doseCtrl.text.trim(),
        route: _route,
        scheduledTimes: List.from(_times),
      );
      await ref
          .read(medicationsRepositoryProvider)
          .addMedication(widget.patientId, med);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo medicamento'),
        backgroundColor: const Color(0xFF43A047),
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
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre del medicamento *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medication),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo requerido'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _doseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dosis *',
                  hintText: 'ej. 500mg, 10ml',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo requerido'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _route,
                decoration: const InputDecoration(
                  labelText: 'Vía de administración',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.arrow_forward),
                ),
                items: Medication.routes
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setState(() => _route = v!),
              ),
              const SizedBox(height: 16),
              Text('Horarios',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _timeCtrl,
                      decoration: const InputDecoration(
                        hintText: 'ej. 08:00',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.schedule),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addTime,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (_times.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _times
                      .map(
                        (t) => Chip(
                          label: Text(t),
                          onDeleted: () =>
                              setState(() => _times.remove(t)),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
