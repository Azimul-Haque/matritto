import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  const StorageService._();

  static const String _lmpKey = 'lmp_date';
  static const String _kicksKey = 'kick_logs';
  static const String _healthLogsKey = 'health_logs';
  static const String _bagChecklistKey = 'smart_hospital_bag_v2';
  static const String _emergencyKey = 'emergency_contacts';
  static const String _notifPrefsKey = 'notification_prefs';
  static const String _lastSeenNoticeWeekKey = 'last_seen_notice_week';

  // LMP তারিখ সেভ ও লোড
  static Future<void> saveLmpDate(DateTime date) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lmpKey, date.toIso8601String());
  }

  static Future<DateTime?> getLmpDate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? str = prefs.getString(_lmpKey);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // কিক কাউন্টার লগ (যোগ ও ডিলিট)
  static Future<List<Map<String, dynamic>>> getKickLogs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_kicksKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];

    return decoded
        .whereType<Map>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> addKickLog(Map<String, dynamic> log) async {
    final List<Map<String, dynamic>> logs = await getKickLogs();
    logs.insert(0, log);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kicksKey, jsonEncode(logs));
  }

  static Future<void> deleteKickLog(int index) async {
    final List<Map<String, dynamic>> logs = await getKickLogs();
    if (index >= 0 && index < logs.length) {
      logs.removeAt(index);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kicksKey, jsonEncode(logs));
    }
  }

  // ওজন, রক্তচাপ ও চেকআপ লগ (যোগ, এডিট ও ডিলিট)
  static Future<List<Map<String, dynamic>>> getHealthLogs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_healthLogsKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];

    return decoded
        .whereType<Map>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> addHealthLog(Map<String, dynamic> log) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    logs.insert(0, log);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_healthLogsKey, jsonEncode(logs));
  }

  static Future<void> updateHealthLog(
    int index,
    Map<String, dynamic> updatedLog,
  ) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    if (index >= 0 && index < logs.length) {
      logs[index] = updatedLog;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_healthLogsKey, jsonEncode(logs));
    }
  }

  static Future<void> deleteHealthLog(int index) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    if (index >= 0 && index < logs.length) {
      logs.removeAt(index);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_healthLogsKey, jsonEncode(logs));
    }
  }

  // স্মার্ট হাসপাতালের ব্যাগ চেকলিস্ট
  static Future<List<Map<String, dynamic>>> getSmartHospitalBag() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_bagChecklistKey);
    if (raw == null || raw.isEmpty) {
      return <Map<String, dynamic>>[
        <String, dynamic>{
          'id': '1',
          'title': 'মায়ের জাতীয় পরিচয়পত্র ও প্রেসক্রিপশন ফাইল',
          'category': 'কাগজপত্র',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '2',
          'title': 'সর্বশেষ আল্ট্রাসনোগ্রাম ও রক্তের রিপোর্ট',
          'category': 'কাগজপত্র',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '3',
          'title': 'মায়ের জন্য আরামদায়ক সুতির কাপড় ও ওড়না',
          'category': 'মায়ের জন্য',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '4',
          'title': 'ম্যাটারনিটি প্যাড, তোয়ালে ও স্যান্ডেল',
          'category': 'মায়ের জন্য',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '5',
          'title': 'নবজাতকের জন্য নরম সুতির কাঁথা ও পোশাক',
          'category': 'নবজাতকের জন্য',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '6',
          'title': 'নবজাতকের ডায়াপার, ওয়াইপস ও নরম তোয়ালে',
          'category': 'নবজাতকের জন্য',
          'checked': false,
          'isCustom': false,
        },
        <String, dynamic>{
          'id': '7',
          'title': 'মোবাইল চার্জার ও প্রয়োজনীয় নগদ টাকা',
          'category': 'কাগজপত্র',
          'checked': false,
          'isCustom': false,
        },
      ];
    }
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded
        .whereType<Map>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> saveSmartHospitalBag(
    List<Map<String, dynamic>> items,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bagChecklistKey, jsonEncode(items));
  }

  // নোটিফিকেশন সেটিংস
  static Future<Map<String, bool>> getNotificationPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_notifPrefsKey);
    if (raw == null || raw.isEmpty) {
      return <String, bool>{
        'milestoneAlerts': true,
        'dailyAdviceReminder': true,
      };
    }
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return <String, bool>{
        'milestoneAlerts': true,
        'dailyAdviceReminder': true,
      };
    }
    return <String, bool>{
      'milestoneAlerts': decoded['milestoneAlerts'] != false,
      'dailyAdviceReminder': decoded['dailyAdviceReminder'] != false,
    };
  }

  static Future<void> saveNotificationPrefs(Map<String, bool> prefsMap) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notifPrefsKey, jsonEncode(prefsMap));
  }

  // জরুরি যোগাযোগ নম্বর
  static Future<Map<String, String>> getEmergencyContacts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_emergencyKey);
    if (raw == null || raw.isEmpty) {
      return <String, String>{
        'doctorName': 'ডা. গাইনি বিশেষজ্ঞ',
        'doctorPhone': '01700000000',
        'hospitalName': 'নিকটস্থ হাসপাতাল / ক্লিনিক',
        'hospitalPhone': '999',
      };
    }
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, String>{};
    return decoded.map(
      (dynamic k, dynamic v) =>
          MapEntry<String, String>(k.toString(), v?.toString() ?? ''),
    );
  }

  static Future<void> saveEmergencyContacts(
    Map<String, String> contacts,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emergencyKey, jsonEncode(contacts));
  }

  // সর্বশেষ দেখা নোটিফিকেশনের সপ্তাহ সংরক্ষণ ও লোড
  static Future<int> getLastSeenNoticeWeek() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lastSeenNoticeWeekKey) ?? 0;
  }

  static Future<void> setLastSeenNoticeWeek(int week) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSeenNoticeWeekKey, week);
  }
}
