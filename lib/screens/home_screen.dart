import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/water_provider.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final waterProvider = Provider.of<WaterProvider>(context);
    //final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('H2O Reminder'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            tooltip: 'Reset',
            onPressed: () {
              Provider.of<WaterProvider>(context, listen: false).resetLogs();
              ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Reset completed')),
              );
            },
          ),

        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircularProgressWidget(
                progress: waterProvider.progress,
                consumed: waterProvider.totalMl,
                dailyGoal: waterProvider.dailyGoal,
              ),
              const SizedBox(height: 24),
              QuickAddButtons(),
              const SizedBox(height: 24),
              const TodayStats(),
              const SizedBox(height: 24),
              if (waterProvider.progress >= 1.0) const Achievement(),
              const SizedBox(height: 24),
              const WaterIntakeCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class CircularProgressWidget extends StatelessWidget {
  final double progress;
  final int consumed;
  final int dailyGoal;

  const CircularProgressWidget({
    super.key,
    required this.progress,
    required this.consumed,// كمية الماء التي شربها المستخدم
    required this.dailyGoal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (progress * 100).clamp(0, 100).toInt();

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: CircularProgressIndicator(
            value: progress.clamp(0, 1),// نسبة التقدم
            strokeWidth: 12,
            backgroundColor: theme.colorScheme.surface.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$percentage%',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '$consumed ml / $dailyGoal ml',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );
  }
}

class QuickAddButtons extends StatelessWidget {
  final List<int> amounts = [250, 500, 750];

  QuickAddButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final waterProvider = Provider.of<WaterProvider>(context);
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: amounts.map((amount) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ElevatedButton.icon(
              onPressed: () => waterProvider.addWater(amount),
              icon: const Icon(Icons.opacity),
              label: Text('${amount}ml'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class TodayStats extends StatelessWidget {
  const TodayStats({super.key});

  @override
  Widget build(BuildContext context) {
    final waterProvider = Provider.of<WaterProvider>(context);
    final theme = Theme.of(context);

    final glassesToday = waterProvider.logs.length;
    final remaining = (waterProvider.dailyGoal - waterProvider.totalMl).clamp(0, waterProvider.dailyGoal);
    final progressPercent = (waterProvider.progress * 100).clamp(0, 100).toInt();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StatCard(icon: Icons.local_drink, label: 'Glasses', value: glassesToday.toString(), color: theme.colorScheme.primary),
        _StatCard(icon: Icons.timer, label: 'Remaining', value: '${remaining}ml', color: Colors.green),
        _StatCard(icon: Icons.show_chart, label: 'Progress', value: '$progressPercent%', color: Colors.orange),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class Achievement extends StatelessWidget {
  const Achievement({super.key});

  @override
  Widget build(BuildContext context) {
    //final waterProvider = Provider.of<WaterProvider>(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: Colors.white, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Congratulations! 🎉',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  "You've achieved your daily goal",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class WaterIntakeCard extends StatelessWidget {
  const WaterIntakeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final waterProvider = Provider.of<WaterProvider>(context);
    final theme = Theme.of(context);

    if (waterProvider.logs.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          children: [
            Icon(Icons.opacity, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'No water intake today yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            Text(
              'Start by adding the amount of water you drink',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: waterProvider.logs.length,
        separatorBuilder: (_, __) => Divider(color: theme.dividerColor),
        itemBuilder: (context, index) {
          final log = waterProvider.logs[waterProvider.logs.length - 1 - index];
          final time = TimeOfDay.fromDateTime(log.time);
          final formattedTime = time.format(context);

          return ListTile(
            leading: Icon(Icons.opacity, color: theme.colorScheme.primary),
            title: Text(
              '${log.amount} ml',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              formattedTime,
              style: theme.textTheme.bodyMedium,
            ),
          );
        },
      ),
    );
  }
}
