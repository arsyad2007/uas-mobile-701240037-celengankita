import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../models/saving_entry.dart';
import '../providers/goal_provider.dart';
import '../utils/formatters.dart';
import '../widgets/entry_dialog.dart';
import 'goal_form_screen.dart';

class GoalDetailScreen extends StatefulWidget {
  final int goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GoalProvider>().loadEntries(widget.goalId);
    });
  }

  void _openEntryDialog(Goal goal, EntryType type) {
    showDialog(
      context: context,
      builder: (_) => EntryDialog(goal: goal, type: type),
    );
  }

  Future<void> _confirmDeleteEntry(SavingEntry entry) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan ${rupiah(entry.amount)} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<GoalProvider>().deleteEntry(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();
    final goal = provider.goals.where((g) => g.id == widget.goalId).firstOrNull;

    if (goal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Target tidak ditemukan')),
      );
    }

    final entries =
        provider.entries.where((e) => e.goalId == goal.id).toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Ubah target',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GoalFormScreen(goal: goal)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryCard(goal: goal),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openEntryDialog(goal, EntryType.deposit),
                  icon: const Icon(Icons.add),
                  label: const Text('Setor'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openEntryDialog(goal, EntryType.withdraw),
                  icon: const Icon(Icons.remove),
                  label: const Text('Tarik'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Riwayat', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Belum ada setoran.\nTekan Setor untuk mulai menabung.',
                    textAlign: TextAlign.center),
              ),
            )
          else
            ...entries.map((e) {
              final isDeposit = e.type == EntryType.deposit;
              final color =
                  isDeposit ? theme.colorScheme.primary : theme.colorScheme.error;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isDeposit ? Icons.add_circle_outline : Icons.remove_circle_outline,
                  color: color,
                ),
                title: Text(
                  '${isDeposit ? '+' : '-'} ${rupiah(e.amount)}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  e.note == null ? tanggal(e.date) : '${tanggal(e.date)} • ${e.note}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDeleteEntry(e),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Goal goal;
  const _SummaryCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rupiah(goal.savedAmount), style: theme.textTheme.headlineSmall),
            Text('dari ${rupiah(goal.targetAmount)}'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 4),
            Text('${(goal.progress * 100).toStringAsFixed(0)}%'),
            const Divider(height: 24),
            Text('Tenggat: ${tanggal(goal.deadline)}'),
            Text(goal.isAchieved
                ? 'Target tercapai!'
                : 'Sisa: ${rupiah(goal.remaining)}'),
            if (!goal.isAchieved)
              Text('Perlu menabung ${rupiah(goal.monthlyNeeded)}/bulan'),
            if (goal.note != null) ...[
              const SizedBox(height: 8),
              Text(goal.note!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}