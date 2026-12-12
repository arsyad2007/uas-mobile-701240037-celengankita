import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../utils/formatters.dart';

class GoalFormScreen extends StatefulWidget {
  /// null = mode tambah, berisi Goal = mode ubah (data dikirim dari halaman sebelumnya)
  final Goal? goal;
  const GoalFormScreen({super.key, this.goal});

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameC;
  late final TextEditingController _targetC;
  late final TextEditingController _noteC;
  DateTime? _deadline;
  String? _dateError;

  bool get _isEdit => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _nameC = TextEditingController(text: g?.name ?? '');
    _targetC = TextEditingController(text: g?.targetAmount.toString() ?? '');
    _noteC = TextEditingController(text: g?.note ?? '');
    _deadline = g?.deadline;
  }

  @override
  void dispose() {
    _nameC.dispose();
    _targetC.dispose();
    _noteC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _deadline ?? today.add(const Duration(days: 30));
    final first = initial.isBefore(today) ? initial : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(today.year + 10),
    );
    if (picked != null) {
      setState(() {
        _deadline = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _dateError = _deadline == null ? 'Tenggat wajib dipilih' : null);
    if (!valid || _deadline == null) return;

    final provider = context.read<GoalProvider>();
    final note = _noteC.text.trim();
    final goal = Goal(
      id: widget.goal?.id,
      name: _nameC.text.trim(),
      targetAmount: int.parse(_targetC.text),
      deadline: _deadline!,
      note: note.isEmpty ? null : note,
      createdAt: widget.goal?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      await provider.updateGoal(goal);
    } else {
      await provider.addGoal(goal);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Target' : 'Tambah Target')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameC,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama target',
                hintText: 'Contoh: Laptop baru',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Nama target wajib diisi';
                if (t.length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _targetC,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: const InputDecoration(
                labelText: 'Nominal target',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Nominal wajib diisi';
                final n = int.tryParse(v);
                if (n == null || n <= 0) return 'Nominal harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tenggat',
                  border: const OutlineInputBorder(),
                  errorText: _dateError,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _deadline == null ? 'Pilih tanggal' : tanggal(_deadline!),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}