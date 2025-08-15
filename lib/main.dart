import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/theme_provider.dart';
import 'provider/water_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'services/notification_service.dart'; // استدعاء خدمة الإشعارات
import 'services/storage_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> requestNotificationPermission() async {
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  final androidImplementation = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();

  if (androidImplementation != null) {
    await androidImplementation.requestPermission();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ضروري لتشغيل async قبل runApp
  await StorageService.init();
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة timezones والnotification service
  await NotificationService.init();

  // طلب الإذن من المستخدم (Android 13+)
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestPermission();

  await requestNotificationPermission();


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => WaterProvider()),
      ],
      child: const WaterReminderApp(),
    ),
  );
}

class WaterReminderApp extends StatelessWidget {
  const WaterReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'H2O Reminder',
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainNavigationScreen(),

    );
  }
}