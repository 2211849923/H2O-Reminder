import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/theme_provider.dart';
import '../provider/water_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final waterProvider = Provider.of<WaterProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Mode Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Dark Mode'),
                Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (val) {
                    themeProvider.setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Daily Goal Input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily Goal (ml)'),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    initialValue: waterProvider.dailyGoal.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(isDense: true),
                    onFieldSubmitted: (val) {
                      final goal = int.tryParse(val) ?? 2000;
                      waterProvider.setDailyGoal(goal);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Reminder Enable Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Enable Reminder'),
                Switch(
                  value: waterProvider.reminderEnabled,
                  onChanged: (val) {
                    waterProvider.setReminderEnabled(val);
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Reminder Interval Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Reminder Interval (minutes)'),
                DropdownButton<int>(
                  value: waterProvider.reminderInterval,
                  items: [1, 60, 1440]
                      .map((interval) => DropdownMenuItem(
                    value: interval,
                    child: Text(interval.toString()),
                  ))
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    waterProvider.setReminderInterval(val);
                  },
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Card for Water Benefits Section
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Water Benefits',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '• Water helps maintain the balance of body fluids.\n'
                          '• It energizes muscles and helps your body perform physical activities.\n'
                          '• Drinking enough water supports kidney function and prevents stones.\n'
                          '• It improves skin health and complexion.\n'
                          '• Water helps regulate body temperature.\n'
                          '• It aids digestion and helps prevent constipation.\n'
                          '• Proper hydration boosts brain function and concentration.\n',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
