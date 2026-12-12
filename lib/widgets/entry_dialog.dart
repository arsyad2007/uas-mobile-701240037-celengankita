import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../models/saving_entry.dart';
import '../providers/goal_provider.dart';
import '../utils/formatters.dart';

class EntryDialog extends StatefulWidget {
  final Goal goal;
  final EntryType type;
  const EntryDialog({super.key, required this.goal, required this.type});

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountC = TextEditingController();
  final _noteC = TextEditingController();

  bool get _isDeposit => widget.type == EntryType.deposit;

  @override
  void dispose() {
    _amountC.dispose();
    _noteC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<GoalProvider>();
    final note = _noteC.text.trim();

    await provider.addEntry(SavingEntry(
      goalId: widget.goal.id!,
      amount: int.parse(_amountC.text),
      type: widget.type,
      date: DateTime.now(),
      note: note.isEmpty ? null : note,
    ));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isDeposit ? 'Setor Tabungan' : 'Tarik Tabungan'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountC,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Jumlah wajib diisi';
                final n = int.tryParse(v);
                if (n == null || n <= 0) return 'Jumlah harus lebih dari 0';
                if (!_isDeposit && n > widget.goal.savedAmount) {
                  return 'Melebihi saldo (${rupiah(widget.goal.savedAmount)})';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteC,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}