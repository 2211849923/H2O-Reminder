import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import 'dart:convert';

class WaterLog {
  final int amount;
  final DateTime time;

  WaterLog({required this.amount, required this.time});

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'time': time.toIso8601String(),
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      amount: map['amount'],
      time: DateTime.parse(map['time']),
    );
  }
}

class WaterLogByDay {
  final DateTime date;
  final int totalMl;

  WaterLogByDay({required this.date, required this.totalMl});
}

class WaterProvider extends ChangeNotifier {
  static const String _dailyGoalKey = 'dailyGoal';
  static const String _logsKey = 'waterLogs';

  int _dailyGoal = 2000;
  List<WaterLog> _logs = [];

  bool _reminderEnabled = false;
  int _reminderInterval = 60;

  WaterProvider() {
    _loadData();
  }

  int get dailyGoal => _dailyGoal;
  List<WaterLog> get logs => _logs;
  int get totalMl => _logs.fold(0, (sum, log) => sum + log.amount);
  double get progress => (totalMl / dailyGoal).clamp(0.0, 1.0);
  bool get reminderEnabled => _reminderEnabled;
  int get reminderInterval => _reminderInterval;

  Future<void> _loadData() async {
    _dailyGoal = StorageService.getInt(_dailyGoalKey) ?? 2000;
    _reminderEnabled = StorageService.getBool('reminderEnabled') ?? false;
    _reminderInterval = StorageService.getInt('reminderInterval') ?? 60;

    final logsJson = StorageService.getStringList(_logsKey) ?? [];
    _logs = logsJson.map((item) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      return WaterLog.fromMap(map);
    }).toList();

    notifyListeners();
  }

  Future<void> _saveData() async {
    await StorageService.saveInt(_dailyGoalKey, _dailyGoal);
    final logsJson = _logs.map((log) => jsonEncode(log.toMap())).toList();
    await StorageService.saveStringList(_logsKey, logsJson);
  }

  void addWater(int amount) {
    final newLog = WaterLog(amount: amount, time: DateTime.now());
    _logs.add(newLog);
    _saveData();
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal;
    _saveData();
    notifyListeners();
  }

void resetLogs() {
  _logs.clear(); // حذف كل السجلات

  _saveData();   // حفظ التغيير في التخزين
  notifyListeners(); // تحديث الواجهة
}



  void setReminderEnabled(bool value) {
    _reminderEnabled = value;
    StorageService.saveBool('reminderEnabled', value);
    notifyListeners();

    if (value) {
      _startReminder();
    } else {
      NotificationService.cancelAll();
    }
  }

  void setReminderInterval(int interval) {
    _reminderInterval = interval;
    StorageService.saveInt('reminderInterval', interval);
    notifyListeners();

    if (_reminderEnabled) {
      _startReminder();
    }
  }

  void _startReminder() {
    NotificationService.cancelAll();
    NotificationService.scheduleReminderEvery(_reminderInterval);
  }

  void clearOldLogs({int days = 7}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    _logs.removeWhere((log) => log.time.isBefore(cutoff));
    _saveData();
    notifyListeners();
  }

  /// ✅ تجميع السجلات حسب اليوم
  List<WaterLogByDay> getLogsGroupedByDay() {
    final Map<String, int> grouped = {};

    for (var log in _logs) {
      final key = "${log.time.year}-${log.time.month}-${log.time.day}";
      grouped[key] = (grouped[key] ?? 0) + log.amount;
    }

    return grouped.entries.map((entry) {
      final parts = entry.key.split("-");
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      return WaterLogByDay(date: date, totalMl: entry.value);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date)); // الأقدم أولاً
  }

  /// ✅ مجموع كمية الماء خلال آخر ٧ أيام
  int getTotalWaterLast7Days() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _logs
        .where((log) => log.time.isAfter(cutoff))
        .fold(0, (sum, log) => sum + log.amount);
  }

  /// ✅ أقصى كمية ماء تم شربها في سجل واحد خلال آخر ٧ أيام
  int getMaxWaterLast7Days() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final last7DaysLogs = _logs.where((log) => log.time.isAfter(cutoff));

    if (last7DaysLogs.isEmpty) {
      return 0;
    }

    return last7DaysLogs.map((log) => log.amount).reduce((a, b) => a > b ? a : b);
  }
}
