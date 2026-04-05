import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/verse.dart';
import '../models/hadith.dart';
import '../data/verses_data.dart';
import '../data/hadith_data.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@drawable/logo');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  Future<void> requestPermissions() async {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  Future<void> scheduleDailyReminders(TimeOfDay time) async {
    await flutterLocalNotificationsPlugin.cancelAll();

    final now = DateTime.now();

    // Schedule specifically for the next 30 days to ensure the content changes
    // Alternatively, we limit it to 30 days to avoid hitting OS limits.
    for (int i = 0; i < 30; i++) {
      final scheduledDate = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      ).add(Duration(days: i));

      // If the time today has already passed, skip scheduling for today and add 1 more day at the end if desired,
      // but adding Days simply works since we only skip if it's in the past.
      if (scheduledDate.isBefore(now)) continue;

      final dayOfYear = int.parse(
          "${scheduledDate.year}${scheduledDate.month.toString().padLeft(2, '0')}${scheduledDate.day.toString().padLeft(2, '0')}") % 365;

      final Verse dailyVerse = allVerses[dayOfYear % allVerses.length];
      final Hadith dailyHadith = allHadiths[dayOfYear % allHadiths.length];

      // Schedule Verse Notification
      await _scheduleNotification(
        id: (i * 2), // Even IDs for Verses
        title: 'Verse of the Day',
        body: '${dailyVerse.translation}\n[${dailyVerse.surah} ${dailyVerse.ayahNumber}]',
        scheduledDate: scheduledDate,
      );

      // Schedule Hadith Notification 1 minute later, or at the exact same time
      await _scheduleNotification(
        id: (i * 2) + 1, // Odd IDs for Hadiths
        title: 'Hadith of the Day',
        body: '${dailyHadith.translation}\n[${dailyHadith.source}]',
        scheduledDate: scheduledDate,
      );
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'daily_reminders',
      'Daily Reminders',
      channelDescription: 'Daily Quran Verse and Hadith Reminders',
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }
}
