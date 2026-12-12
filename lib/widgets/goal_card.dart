import 'package:flutter/material.dart';

import '../models/goal.dart';
import '../utils/formatters.dart';

class GoalCard extends StatelessWidget {
  final Goal goal;
  const GoalCard({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(goal.name, style: theme.textTheme.titleMedium),
                ),
                if (goal.isAchieved)
                  Icon(Icons.check_circle, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Text('${rupiah(goal.savedAmount)} / ${rupiah(goal.targetAmount)}'),
            Text('Tenggat: ${tanggal(goal.deadline)}',
                style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}