import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(initSettings);
  }

  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }

  static Future<void> scheduleReminderEvery(int intervalInMinutes) async {
    await cancelAll();

    RepeatInterval repeatInterval;

    if (intervalInMinutes == 1) {
      repeatInterval = RepeatInterval.everyMinute;
    } else if (intervalInMinutes ==60) {
      repeatInterval = RepeatInterval.hourly;
     } else if (intervalInMinutes == 1440) {
    // 1440 دقيقة = يومياً
    repeatInterval = RepeatInterval.daily;
    } else {
      // القيم الأخرى غير مدعومة في periodicallyShow
      throw ArgumentError('Unsupported interval');
    }

    await _notificationsPlugin.periodicallyShow(
      0,
      'Time to drink water 💧',
      'Stay hydrated! Take a sip now.',
      repeatInterval,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'H2O_channel',
          'H2O_Notifications',
          channelDescription: 'Periodic reminders to drink water',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
