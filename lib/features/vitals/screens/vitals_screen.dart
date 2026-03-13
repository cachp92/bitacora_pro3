import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/models/vital_record.dart';
import '../../../shared/widgets/empty_state.dart';
import '../repository/vitals_repository.dart';

class VitalsScreen extends ConsumerWidget {
  final String patientId;

  const VitalsScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsStreamProvider(patientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Signos vitales'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
      ),
      body: vitalsAsync.when(
        data: (records) => records.isEmpty
            ? const EmptyState(
                icon: Icons.monitor_heart,
                message: 'Sin registros aún',
                subtitle: 'Toca + para agregar el primer registro',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _VitalCard(record: records[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          parent: ProviderScope.containerOf(context),
          child: _VitalsFormScreen(patientId: patientId),
        ),
      ),
    );
  }
}

class _VitalCard extends StatelessWidget {
  final VitalRecord record;

  const _VitalCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.monitor_heart,
                    color: Color(0xFFE53935), size: 18),
                const SizedBox(width: 8),
                Text(
                  fmt.format(record.recordedAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const Spacer(),
                Text(
                  record.recordedByName,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey[500]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (record.temperature != null)
                  _VitalChip(
                      label: 'Temp',
                      value: '${record.temperature}°C',
                      color: const Color(0xFFFF7043)),
                if (record.systolic != null && record.diastolic != null)
                  _VitalChip(
                      label: 'PA',
                      value: '${record.systolic}/${record.diastolic} mmHg',
                      color: const Color(0xFFE53935)),
                if (record.heartRate != null)
                  _VitalChip(
                      label: 'FC',
                      value: '${record.heartRate} bpm',
                      color: const Color(0xFFD81B60)),
                if (record.oxygenSat != null)
                  _VitalChip(
                      label: 'SpO₂',
                      value: '${record.oxygenSat}%',
                      color: const Color(0xFF039BE5)),
              ],
            ),
            if (record.notes != null && record.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                record.notes!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _VitalChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10, color: color, fontWeight: FontWeight.w600)),
          Text(value,
              style: TextStyle(
                  fontSize: 13, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ── Formulario ────────────────────────────────────────────────────────────────

class _VitalsFormScreen extends ConsumerStatefulWidget {
  final String patientId;

  const _VitalsFormScreen({required this.patientId});

  @override
  ConsumerState<_VitalsFormScreen> createState() => _VitalsFormScreenState();
}

class _VitalsFormScreenState extends ConsumerState<_VitalsFormScreen> {
  final _tempCtrl = TextEditingController();
  final _sysCtrl = TextEditingController();
  final _diaCtrl = TextEditingController();
  final _hrCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _recordedAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_tempCtrl, _sysCtrl, _diaCtrl, _hrCtrl, _spo2Ctrl, _notesCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) return;

    final temp = double.tryParse(_tempCtrl.text);
    final sys = int.tryParse(_sysCtrl.text);
    final dia = int.tryParse(_diaCtrl.text);
    final hr = int.tryParse(_hrCtrl.text);
    final spo2 = double.tryParse(_spo2Ctrl.text);

    if (temp == null && sys == null && hr == null && spo2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa al menos un valor')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final record = VitalRecord(
        id: '',
        temperature: temp,
        systolic: sys,
        diastolic: dia,
        heartRate: hr,
        oxygenSat: spo2,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        recordedAt: _recordedAt,
        recordedBy: user.uid,
        recordedByName: user.name,
      );
      await ref
          .read(vitalsRepositoryProvider)
          .add(widget.patientId, record);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _recordedAt,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_recordedAt),
    );
    if (time == null) return;
    setState(() {
      _recordedAt = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo registro'),
        backgroundColor: const Color(0xFFE53935),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fecha/hora
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(DateFormat('dd/MM/yyyy HH:mm').format(_recordedAt)),
              subtitle: const Text('Fecha y hora del registro'),
              onTap: _pickDateTime,
              trailing: const Icon(Icons.edit, size: 16),
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildField(
              controller: _tempCtrl,
              label: 'Temperatura (°C)',
              hint: 'ej. 36.5',
              icon: Icons.thermostat,
              decimal: true,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    controller: _sysCtrl,
                    label: 'Sistólica (mmHg)',
                    hint: 'ej. 120',
                    icon: Icons.favorite,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    controller: _diaCtrl,
                    label: 'Diastólica (mmHg)',
                    hint: 'ej. 80',
                    icon: Icons.favorite_border,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _hrCtrl,
              label: 'Frecuencia cardíaca (bpm)',
              hint: 'ej. 72',
              icon: Icons.monitor_heart,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _spo2Ctrl,
              label: 'Saturación O₂ (%)',
              hint: 'ej. 98',
              icon: Icons.air,
              decimal: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool decimal = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType:
          TextInputType.numberWithOptions(decimal: decimal, signed: false),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }
}
