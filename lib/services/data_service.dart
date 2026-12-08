import 'dart:convert';

import 'package:flutter/services.dart';

class DataService {
  static List<dynamic>? _weeksCache;
  static List<dynamic>? _dailyAdviceCache;
  static List<dynamic>? _milestonesCache;

  // ৩টি JSON ফাইল একসাথে লোড ও ক্যাশ করা
  static Future<void> preloadAll() async {
    if (_weeksCache != null &&
        _dailyAdviceCache != null &&
        _milestonesCache != null) {
      return;
    }

    final results = await Future.wait([
      rootBundle.loadString('assets/data/weeks_bn.json'),
      rootBundle.loadString('assets/data/daily_advice_bn.json'),
      rootBundle.loadString('assets/data/milestone_notifications_bn.json'),
    ]);

    _weeksCache = jsonDecode(results[0]) as List<dynamic>;
    _dailyAdviceCache = jsonDecode(results[1]) as List<dynamic>;
    _milestonesCache = jsonDecode(results[2]) as List<dynamic>;
  }

  static List<dynamic> get weeks => _weeksCache ?? [];
  static List<dynamic> get dailyAdvice => _dailyAdviceCache ?? [];
  static List<dynamic> get milestones => _milestonesCache ?? [];

  static Map<String, dynamic> getWeekData(int week) {
    if (weeks.isEmpty) {
      return {
        'week': week,
        'size_comparison': 'সুস্থভাবে বেড়ে উঠছে',
        'length': '-',
        'weight': '-',
        'baby_update': 'শিশুর স্বাভাবিক বিকাশ ঘটছে।',
        'mom_tip': 'পুষ্টিকর খাবার খান ও পর্যাপ্ত বিশ্রাম নিন।',
      };
    }
    return weeks.firstWhere(
      (item) => item['week'] == week,
      orElse: () => weeks.first,
    );
  }

  static Map<String, dynamic> getAdviceForDay(int day) {
    if (dailyAdvice.isEmpty) {
      return {
        'day': day,
        'caption': 'সুস্থ ও আনন্দময় দিন কাটান',
        'description': 'পর্যাপ্ত পানি পান করুন এবং নিয়মিত বিশ্রাম নিন।',
      };
    }
    return dailyAdvice.firstWhere(
      (item) => item['day'] == day,
      orElse: () => dailyAdvice.first,
    );
  }
}
