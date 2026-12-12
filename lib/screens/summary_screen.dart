import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/goal_provider.dart';
import '../utils/formatters.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  static const _colors = [
    Colors.teal,
    Colors.orange,
    Colors.indigo,
    Colors.pink,
    Colors.amber,
    Colors.lightGreen,
    Colors.purple,
    Colors.cyan,
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();
    final theme = Theme.of(context);
    final saved = provider.goals.where((g) => g.savedAmount > 0).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total tabungan'),
                  Text(rupiah(provider.totalSaved),
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text('${provider.goals.length} target • '
                      '${provider.achievedCount} tercapai • '
                      '${provider.goals.length - provider.achievedCount} berjalan'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Distribusi tabungan per target',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          if (saved.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada tabungan untuk ditampilkan.')),
            )
          else ...[
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    for (var i = 0; i < saved.length; i++)
                      PieChartSectionData(
                        value: saved[i].savedAmount.toDouble(),
                        color: _colors[i % _colors.length],
                        radius: 60,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < saved.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _colors[i % _colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(saved[i].name),
                trailing: Text(rupiah(saved[i].savedAmount)),
              ),
          ],
        ],
      ),
    );
  }
}