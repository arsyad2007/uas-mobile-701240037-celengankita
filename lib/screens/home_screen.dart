import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../widgets/goal_card.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';
import 'summary_screen.dart';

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
      appBar: AppBar(
        title: const Text('CelenganKu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart_outline),
            tooltip: 'Ringkasan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (provider.goals.isNotEmpty) _SearchFilterBar(provider: provider),
          Expanded(child: _buildBody(context, provider)),
        ],
      ),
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
        final goals = provider.visibleGoals;
        if (goals.isEmpty) {
          return const Center(child: Text('Tidak ada target yang cocok.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: goals.length,
          itemBuilder: (_, i) {
            final goal = goals[i];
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

class _SearchFilterBar extends StatelessWidget {
  final GoalProvider provider;
  const _SearchFilterBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          TextField(
            onChanged: provider.setQuery,
            decoration: InputDecoration(
              hintText: 'Cari target...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<GoalFilter>(
              segments: const [
                ButtonSegment(value: GoalFilter.all, label: Text('Semua')),
                ButtonSegment(value: GoalFilter.ongoing, label: Text('Berjalan')),
                ButtonSegment(value: GoalFilter.achieved, label: Text('Tercapai')),
              ],
              selected: {provider.filter},
              onSelectionChanged: (s) => provider.setFilter(s.first),
            ),
          ),
        ],
      ),
    );
  }
}