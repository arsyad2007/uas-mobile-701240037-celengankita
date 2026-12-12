import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../widgets/goal_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('CelenganKu')),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton(
        // SEMENTARA: menambah data contoh. Diganti form asli di langkah berikutnya.
        onPressed: () {
          final now = DateTime.now();
          context.read<GoalProvider>().addGoal(Goal(
                name: 'Laptop Baru',
                targetAmount: 8000000,
                deadline: now.add(const Duration(days: 180)),
                createdAt: now,
              ));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(GoalProvider provider) {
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
          itemBuilder: (_, i) => GoalCard(goal: provider.goals[i]),
        );
    }
  }
}