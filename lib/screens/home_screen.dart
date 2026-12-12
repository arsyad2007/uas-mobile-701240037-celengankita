import 'goal_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../widgets/goal_card.dart';
import 'goal_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openForm(BuildContext context, [Goal? goal]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GoalFormScreen(goal: goal)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Goal goal) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus target?'),
        content: Text(
            'Target "${goal.name}" beserta seluruh riwayat setorannya akan dihapus permanen.'),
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
    if (ok == true && context.mounted) {
      await context.read<GoalProvider>().deleteGoal(goal.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('CelenganKu')),
      body: _buildBody(context, provider),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, GoalProvider provider) {
    switch (provider.state) {
      case LoadState.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadState.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Terjadi kesalahan:\n${provider.error}',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: provider.loadGoals,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadState.loaded:
        if (provider.goals.isEmpty) {
          return const Center(
            child: Text('Belum ada target tabungan.\nTekan + untuk menambah.',
                textAlign: TextAlign.center),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.goals.length,
          itemBuilder: (_, i) {
            final goal = provider.goals[i];
            return GoalCard(
              goal: goal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GoalDetailScreen(goalId: goal.id!),
                  ),
                  ),
              onDelete: () => _confirmDelete(context, goal),
            );
          },
        );
    }
  }
}