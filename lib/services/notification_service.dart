import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);

    // v23+ অনুযায়ী settings এখন named parameter
    await _notifications.initialize(settings: settings);

    // অ্যান্ড্রয়েড ১৩+ নোটিফিকেশন পারমিশন চাওয়া
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // প্রতিদিন রাত ৯টায় ওষুধের রিমাইন্ডার সেট করা
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _notifications.cancelAll();

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'daily_med_channel',
      'ওষুধ ও যত্নের রিমাইন্ডার',
      channelDescription: 'প্রতিদিনের ভিটামিন ও যত্নের নোটিফিকেশন',
      importance: Importance.max,
      priority: Priority.high,
    );

    // v23+ অনুযায়ী সব প্যারামিটার named এবং uiLocalNotificationDateInterpretation বাদ দেওয়া হয়েছে
    await _notifications.zonedSchedule(
      id: 1,
      title: 'ওষুধ ও ভিটামিনের সময় হয়েছে 💊',
      body: 'আজকের আয়রন, ক্যালসিয়াম এবং পর্যাপ্ত পানি পান করা হয়েছে তো?',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
