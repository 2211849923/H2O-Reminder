import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/water_provider.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<WaterProvider>(context);
    final logs = provider.getLogsGroupedByDay().take(7).toList().reversed.toList();
    final dateFormat = DateFormat.E(); // Sun, Mon, etc.

    final maxLogValue = logs.isEmpty
        ? 0.0
        : logs.map((e) => e.totalMl.toDouble()).reduce(max);

    final maxYValue = max(provider.dailyGoal.toDouble(), maxLogValue) + 500;

    final bars = logs.asMap().entries.map((entry) {
      final index = entry.key;
      final log = entry.value;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: log.totalMl.toDouble(),
            width: 16,
            borderRadius: BorderRadius.circular(4),
            color: log.totalMl >= provider.dailyGoal
                ? Colors.green
                : theme.colorScheme.primary,
          ),
        ],
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 Days Overview',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            //  Bar Chart
            SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxYValue,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, _) =>
                            Text('${value.toInt()}ml', style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          int index = value.toInt();
                          if (index >= 0 && index < logs.length) {
                            return Text(
                              dateFormat.format(logs[index].date),
                              style: const TextStyle(fontSize: 12),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: bars,
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 📈 Statistics cards
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _StatCard(
                  icon: Icons.water_drop, 
                  label: 'Total Water',
                  value: '${provider.getTotalWaterLast7Days()} ml',
                ),
                _StatCard(
                  icon: Icons.show_chart,
                  label: 'Max Intake',
                  value: '${provider.getMaxWaterLast7Days()} ml',
                ),
                _StatCard(
                  icon: Icons.local_fire_department,
                  label: 'Streak',
                  value: '${_calculateStreak(logs, provider.dailyGoal)} days',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static int _calculateStreak(List logs, int dailyGoal) {
    int streak = 0;
    for (final log in logs.reversed) {
      if (log.totalMl >= dailyGoal) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
