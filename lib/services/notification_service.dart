import 'dart:convert';

import 'package:flutter/services.dart';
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

    await _notifications.initialize(settings: settings);

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // দৈনিক ওষুধ রিমাইন্ডার + মাইলস্টোন নোটিফিকেশন শিডিউল করা
  static Future<void> schedulePregnancyNotifications(DateTime lmpDate) async {
    await _notifications.cancelAll();

    // ১. প্রতিদিন রাত ৯টায় ওষুধ ও যত্নের রিমাইন্ডার
    final now = tz.TZDateTime.now(tz.local);
    var dailyTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      21,
      0,
    );
    if (dailyTime.isBefore(now)) {
      dailyTime = dailyTime.add(const Duration(days: 1));
    }

    const dailyAndroidDetails = AndroidNotificationDetails(
      'daily_med_channel',
      'দৈনিক যত্ন ও ওষুধ',
      channelDescription: 'প্রতিদিনের ভিটামিন ও পানি পানের রিমাইন্ডার',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _notifications.zonedSchedule(
      id: 1,
      title: 'আজকের ওষুধ ও যত্ন 💊',
      body: 'আজকের আয়রন, ক্যালসিয়াম এবং পর্যাপ্ত পানি পান করা হয়েছে তো?',
      scheduledDate: dailyTime,
      notificationDetails: const NotificationDetails(
        android: dailyAndroidDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // ২. JSON থেকে গুরুত্বপূর্ণ মেডিকেল মাইলস্টোনগুলো শিডিউল করা (সকাল ১০টায়)
    final jsonString = await rootBundle.loadString(
      'assets/data/milestone_notifications_bn.json',
    );
    final List<dynamic> milestones = jsonDecode(jsonString);

    const milestoneAndroidDetails = AndroidNotificationDetails(
      'milestone_channel',
      'গুরুত্বপূর্ণ স্বাস্থ্য বার্তা',
      channelDescription: 'আল্ট্রাসনোগ্রাম, টিকা ও সাপ্তাহিক মাইলস্টোন সতর্কতা',
      importance: Importance.max,
      priority: Priority.high,
    );

    for (var item in milestones) {
      final int id = item['id'];
      final int targetDay = item['day'];
      final DateTime targetDate = lmpDate.add(Duration(days: targetDay - 1));

      final scheduledMilestone = tz.TZDateTime(
        tz.local,
        targetDate.year,
        targetDate.month,
        targetDate.day,
        10, // সকাল ১০টায় নোটিফিকেশন যাবে
        0,
      );

      // শুধুমাত্র ভবিষ্যতের তারিখগুলো শিডিউল করা হবে
      if (scheduledMilestone.isAfter(now)) {
        await _notifications.zonedSchedule(
          id: id,
          title: 'মাতৃত্ব: ${item['title']}',
          body: item['body'],
          scheduledDate: scheduledMilestone,
          notificationDetails: const NotificationDetails(
            android: milestoneAndroidDetails,
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  // for testing purposes: cancel all notifications
  // for testing purposes: cancel all notifications
  // for testing purposes: cancel all notifications
  // ১. তাৎক্ষণিক টেস্ট নোটিফিকেশন
  static Future<void> showInstantTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'matritto_test_channel',
          'টেস্ট নোটিফিকেশন',
          channelDescription: 'নোটিফিকেশন পরীক্ষা করার জন্য',
          importance: Importance.max,
          priority: Priority.high,
        );

    await _notifications.show(
      id: 99901,
      title: 'মাতৃত্ব • টেস্ট বার্তা',
      body: 'অভিনন্দন! আপনার নোটিফিকেশন সিস্টেম সঠিকভাবে কাজ করছে।',
      notificationDetails: const NotificationDetails(android: androidDetails),
    );
  }

  // ২. ১০ সেকেন্ড পর শিডিউলড টেস্ট নোটিফিকেশন (ব্যাকগ্রাউন্ড ডেলিভারি যাচাই)
  static Future<void> schedule10SecondTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'matritto_test_channel',
          'টেস্ট নোটিফিকেশন',
          channelDescription: 'নোটিফিকেশন পরীক্ষা করার জন্য',
          importance: Importance.max,
          priority: Priority.high,
        );

    await _notifications.zonedSchedule(
      id: 99902,
      title: 'মাতৃত্ব • শিডিউলড টেস্ট',
      body: '১০ সেকেন্ড পরের ব্যাকগ্রাউন্ড রিমাইন্ডার সফলভাবে কাজ করেছে!',
      scheduledDate: tz.TZDateTime.now(tz.local)
          .add(const Duration(seconds: 10)),
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // ৩. OS-এ কয়টি ভবিষ্যৎ নোটিফিকেশন জমা আছে তা দেখা
  static Future<int> getPendingNotificationCount() async {
    final List<PendingNotificationRequest> pending = await _notifications
        .pendingNotificationRequests();
    return pending.length;
  }
  // for testing purposes: cancel all notifications
  // for testing purposes: cancel all notifications
  // for testing purposes: cancel all notifications
}
